#!/usr/bin/env python3
"""Copy animations from one GLB into another GLB with the same bone names.

Usage: merge_glb_anims.py TARGET.glb ANIM_SOURCE.glb OUT.glb

Rotation tracks are retargeted: the motion relative to the source rest pose is applied to the target rest pose.
Translation tracks are kept only for ROOT_BONES, scaled by the skeleton height ratio.
Scale tracks are dropped. Stdlib only.
"""
import json
import struct
import sys

GLB_MAGIC = 0x46546C67
CHUNK_JSON = 0x4E4F534A
CHUNK_BIN = 0x004E4942
HEADER_BYTES = 12
CHUNK_HEADER_BYTES = 8
ALIGN_BYTES = 4
GL_FLOAT = 5126
COMPONENT_COUNTS = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}
ROOT_BONES = ("root", "pelvis")
HEIGHT_BONE = "pelvis"
HEIGHT_AXIS = 2  # pelvis rest translation z is the hip height (root bone is rotated -90 deg X)
IDENTITY_QUAT = [0, 0, 0, 1]
ZERO_VEC3 = [0, 0, 0]


def read_glb(path):
    data = open(path, "rb").read()
    magic, _version, _length = struct.unpack("<III", data[:HEADER_BYTES])
    if magic != GLB_MAGIC:
        raise ValueError(f"{path}: not a GLB file")
    json_len, json_type = struct.unpack("<II", data[HEADER_BYTES:HEADER_BYTES + CHUNK_HEADER_BYTES])
    if json_type != CHUNK_JSON:
        raise ValueError(f"{path}: first chunk is not JSON")
    json_start = HEADER_BYTES + CHUNK_HEADER_BYTES
    doc = json.loads(data[json_start:json_start + json_len])
    bin_start = json_start + json_len + CHUNK_HEADER_BYTES
    bin_len, bin_type = struct.unpack("<II", data[json_start + json_len:bin_start])
    if bin_type != CHUNK_BIN:
        raise ValueError(f"{path}: second chunk is not BIN")
    return doc, data[bin_start:bin_start + bin_len]


def write_glb(path, doc, blob):
    body = json.dumps(doc, separators=(",", ":")).encode()
    body += b" " * (-len(body) % ALIGN_BYTES)
    blob += b"\0" * (-len(blob) % ALIGN_BYTES)
    total = HEADER_BYTES + 2 * CHUNK_HEADER_BYTES + len(body) + len(blob)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", GLB_MAGIC, 2, total))
        f.write(struct.pack("<II", len(body), CHUNK_JSON) + body)
        f.write(struct.pack("<II", len(blob), CHUNK_BIN) + blob)


def read_accessor(doc, blob, index):
    acc = doc["accessors"][index]
    if acc["componentType"] != GL_FLOAT:
        raise ValueError(f"accessor {index}: only float animation data is supported")
    view = doc["bufferViews"][acc["bufferView"]]
    width = COMPONENT_COUNTS[acc["type"]]
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    flat = struct.unpack_from(f"<{acc['count'] * width}f", blob, start)
    return [list(flat[i * width:(i + 1) * width]) for i in range(acc["count"])]


def quat_mul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return [aw * bx + ax * bw + ay * bz - az * by,
            aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw,
            aw * bw - ax * bx - ay * by - az * bz]


def quat_inv(q):
    return [-q[0], -q[1], -q[2], q[3]]  # unit quaternion


def retarget_rotation(anim_q, rest_src, rest_dst):
    delta = quat_mul(quat_inv(rest_src), anim_q)  # motion relative to the source rest pose
    return quat_mul(rest_dst, delta)


def retarget_translation(anim_t, rest_src, rest_dst, ratio):
    return [d + (a - s) * ratio for a, s, d in zip(anim_t, rest_src, rest_dst)]


class Appender:
    """Appends float accessors to the target document."""

    def __init__(self, doc, blob):
        self.doc, self.blob = doc, bytearray(blob)

    def add(self, rows, acc_type, with_bounds=False):
        self.blob += b"\0" * (-len(self.blob) % ALIGN_BYTES)
        offset = len(self.blob)
        flat = [v for row in rows for v in row]
        self.blob += struct.pack(f"<{len(flat)}f", *flat)
        views = self.doc.setdefault("bufferViews", [])
        views.append({"buffer": 0, "byteOffset": offset, "byteLength": len(flat) * 4})
        acc = {"bufferView": len(views) - 1, "componentType": GL_FLOAT,
               "count": len(rows), "type": acc_type}
        if with_bounds:
            acc["min"], acc["max"] = [min(flat)], [max(flat)]
        accessors = self.doc.setdefault("accessors", [])
        accessors.append(acc)
        return len(accessors) - 1


def node_index_by_name(doc):
    return {n["name"]: i for i, n in enumerate(doc["nodes"]) if "name" in n}


def retarget_values(channel_ctx, path):
    src_node, dst_node, values, ratio = channel_ctx
    if path == "rotation":
        rest_s, rest_d = src_node.get("rotation", IDENTITY_QUAT), dst_node.get("rotation", IDENTITY_QUAT)
        return [retarget_rotation(v, rest_s, rest_d) for v in values], "VEC4"
    rest_s, rest_d = src_node.get("translation", ZERO_VEC3), dst_node.get("translation", ZERO_VEC3)
    return [retarget_translation(v, rest_s, rest_d, ratio) for v in values], "VEC3"


def is_copied(name, path, dst_nodes):
    if name not in dst_nodes:
        return False
    return path == "rotation" or (path == "translation" and name in ROOT_BONES)


def merge(target_path, source_path, out_path):
    dst, dst_blob = read_glb(target_path)
    src, src_blob = read_glb(source_path)
    dst_nodes, src_nodes = node_index_by_name(dst), node_index_by_name(src)
    ratio = (dst["nodes"][dst_nodes[HEIGHT_BONE]]["translation"][HEIGHT_AXIS]
             / src["nodes"][src_nodes[HEIGHT_BONE]]["translation"][HEIGHT_AXIS])
    out = Appender(dst, dst_blob)
    times_cache = {}
    dst["animations"] = []
    for anim in src["animations"]:
        channels, samplers = [], []
        for ch in anim["channels"]:
            name = src["nodes"][ch["target"]["node"]].get("name")
            path = ch["target"]["path"]
            if not is_copied(name, path, dst_nodes):
                continue
            sampler = anim["samplers"][ch["sampler"]]
            if sampler.get("interpolation", "LINEAR") != "LINEAR":
                raise ValueError(f"{anim['name']}/{name}: only LINEAR interpolation is supported")
            ctx = (src["nodes"][src_nodes[name]], dst["nodes"][dst_nodes[name]],
                   read_accessor(src, src_blob, sampler["output"]), ratio)
            values, kind = retarget_values(ctx, path)
            time_key = sampler["input"]
            if time_key not in times_cache:
                times_cache[time_key] = out.add(read_accessor(src, src_blob, time_key), "SCALAR", True)
            samplers.append({"input": times_cache[time_key], "output": out.add(values, kind),
                             "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1,
                             "target": {"node": dst_nodes[name], "path": path}})
        dst["animations"].append({"name": anim["name"], "channels": channels, "samplers": samplers})
    dst["buffers"][0]["byteLength"] = len(out.blob)
    write_glb(out_path, dst, bytes(out.blob))
    return len(dst["animations"]), ratio


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    count, ratio = merge(*sys.argv[1:])
    print(f"wrote {sys.argv[3]}: {count} animations, height ratio {ratio:.4f}")
