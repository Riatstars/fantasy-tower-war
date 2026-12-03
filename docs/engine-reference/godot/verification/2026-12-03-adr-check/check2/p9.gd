extends SceneTree
func _initialize() -> void:
	print("vsync_mode=", ProjectSettings.get_setting("display/window/vsync/vsync_mode"), " max_fps=", Engine.max_fps)
	print("has_feature perf_probe=", OS.has_feature("perf_probe"), " template=", OS.has_feature("template"), " release=", OS.has_feature("release"), " debug=", OS.has_feature("debug"), " editor=", OS.has_feature("editor"), " is_debug_build=", OS.is_debug_build())
	print("get_monitor(TIME_PROCESS)=", Performance.get_monitor(Performance.TIME_PROCESS), " MEMORY_STATIC=", Performance.get_monitor(Performance.MEMORY_STATIC), " type=", type_string(typeof(Performance.get_monitor(Performance.OBJECT_COUNT))))
	print("OS.get_name()=", OS.get_name(), " version=", ProjectSettings.get_setting("application/config/version"))
	quit()
