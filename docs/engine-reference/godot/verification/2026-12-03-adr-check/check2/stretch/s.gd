extends SceneTree
var n := 0
func _initialize() -> void:
	root.size_changed.connect(func() -> void: print("size_changed -> ", root.get_visible_rect()))
func _process(_d: float) -> bool:
	n += 1
	if n == 3:
		print("window=", root.size, " visible_rect=", root.get_visible_rect(), " final_transform=", root.get_final_transform())
		root.size = Vector2i(root.size.x + 100, root.size.y)
	return n > 6
