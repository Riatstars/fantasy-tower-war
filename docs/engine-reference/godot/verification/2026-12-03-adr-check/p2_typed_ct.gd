extends SceneTree
signal changed(v: int)
func _initialize() -> void:
	changed.emit("literal string")
	print("TYPED-CT parsed and ran: literal String emitted on signal(v: int)")
	quit()
