@tool
extends EditorPlugin

var _android_export := RooflineExport.new()

func _enter_tree() -> void:
	add_export_plugin(_android_export)

func _exit_tree() -> void:
	remove_export_plugin(_android_export)

class RooflineExport extends EditorExportPlugin:
	const ADS_MODE := "roofline_ads/mode"
	const LIVE_PACKAGE := "com.xcloak.rooflinerelay"
	const LIVE_ADS_PATH := "res://local/admob.cfg"
	const AD_FORMATS := ["REWARDED", "BANNER", "INTERSTITIAL", "APP_OPEN"]
	const TEST_ADS := {
		"publisher": "ca-app-pub-3940256099942544",
		"app": "3347511713",
		"REWARDED": "5224354917",
		"BANNER": "6300978111",
		"INTERSTITIAL": "1033173712",
		"APP_OPEN": "9257395921",
	}

	func _get_name() -> String:
		return "RooflineAndroid"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_export_options(platform: EditorExportPlatform) -> Array[Dictionary]:
		if not _supports_platform(platform):
			return []
		return [{
			"option": {"name": ADS_MODE, "type": TYPE_INT, "hint": PROPERTY_HINT_ENUM,
				"hint_string": "Google test ads,Production ads"},
			"default_value": 0,
		}]

	func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(["roofline_android/roofline-android.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray([
			"com.google.android.gms:play-services-ads:25.5.0",
			"com.google.android.ump:user-messaging-platform:4.0.0",
			"com.android.billingclient:billing:9.1.0"
		])

	func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, debug: bool) -> String:
		var live: bool = not debug and get_option(ADS_MODE) == 1 \
			and get_option("package/unique_name") == LIVE_PACKAGE and get_option("gradle_build/export_format") == 1
		var ids := _read_live_ads() if live else TEST_ADS
		var mode := "live" if live else "test"
		if ids.is_empty():
			push_warning("Production ads are disabled. Configure local/admob.cfg to enable them.")
			ids = TEST_ADS
			mode = "disabled"
		var publisher: String = ids["publisher"]
		var metadata := PackedStringArray([
			_meta("com.google.android.gms.ads.APPLICATION_ID", publisher + "~" + ids["app"]),
			_meta("com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT", "true"),
			_meta("com.rooflinerelay.ads.MODE", mode),
		])
		for format in AD_FORMATS:
			metadata.append(_meta("com.rooflinerelay.ads.%s_UNIT" % format, publisher + "/" + ids[format]))
		return "\n".join(metadata)

	func _read_live_ads() -> Dictionary:
		var config := ConfigFile.new()
		if config.load(LIVE_ADS_PATH) != OK:
			return {}
		var publisher := str(config.get_value("production", "publisher", ""))
		if RegEx.create_from_string("^ca-app-pub-[0-9]{16}$").search(publisher) == null:
			return {}
		var ids := {"publisher": publisher}
		var pattern := RegEx.create_from_string("^[0-9]{10}$")
		for key in ["app"] + AD_FORMATS:
			var id := str(config.get_value("production", key, ""))
			if pattern.search(id) == null:
				return {}
			ids[key] = id
		return ids

	func _meta(key: String, value: String) -> String:
		return '<meta-data android:name="%s" android:value="%s" />' % [key, value]
