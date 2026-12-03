extends SceneTree
func _init() -> void:
	for k in ["rendering/renderer/rendering_method", "rendering/renderer/rendering_method.mobile", "rendering/renderer/rendering_method.web", "rendering/textures/vram_compression/import_etc2_astc", "rendering/textures/vram_compression/import_s3tc_bptc", "editor/export/convert_text_resources_to_binary", "application/config/version", "application/config/quit_on_go_back", "rendering/gl_compatibility/driver.android", "rendering/rendering_device/fallback_to_opengl3"]:
		print(k, " = ", ProjectSettings.get_setting(k, "<absent>"), "  has=", ProjectSettings.has_setting(k))
	print("version ", Engine.get_version_info().string)
	quit()
