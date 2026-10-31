extends GdUnitTestSuite
# Checks that an exported game holds what it reads at run time; only a real export proves it, and this
# keeps the setting from being lost

const PRESETS: String = "res://export_presets.cfg"


func test_content_data_is_included_in_exports() -> void:
	var presets: ConfigFile = ConfigFile.new()
	assert_int(presets.load(PRESETS)).is_equal(OK)
	assert_str(presets.get_value("preset.0", "include_filter")).contains("data/content/*.json")
