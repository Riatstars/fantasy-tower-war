extends Control
## Throwaway hello-world for the emulator check (not game code).

func _ready() -> void:
	var info := "Hello Tower War\n%s\nrenderer: %s / %s\nvisible: %s\ndebug: %s" % [
		OS.get_name(),
		ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile"),
		RenderingServer.get_current_rendering_driver_name(),
		get_viewport().get_visible_rect().size,
		OS.is_debug_build()]
	$Label.text = info
	print("HELLO_TOWER_WAR ", info.replace("\n", " | "))

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_WM_GO_BACK_REQUEST]:
		print("HELLO_TOWER_WAR notification ", what)
