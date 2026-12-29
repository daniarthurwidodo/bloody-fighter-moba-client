extends GutTest

const REQUIRED_MAJOR: int = 4
const REQUIRED_MINOR: int = 8


func test_engine_version_is_required_version() -> void:
	var info: Dictionary = Engine.get_version_info()
	assert_eq(info.major, REQUIRED_MAJOR, "major version")
	assert_gte(info.minor, REQUIRED_MINOR, "minor version")
