@abstract
class_name SimSystem
extends RefCounted
## One step of a tick. `Sim` runs its systems in order.
## To add a step, add a subclass and put it in `SimPipeline`. Do not edit `Sim.tick()`.

@abstract func run(sim: Sim) -> void
