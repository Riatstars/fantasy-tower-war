extends SceneTree
const H = preload("res://h.gd")
func _init() -> void:
	for m in ["open", "get_open_error", "close", "store_string", "store_buffer", "store_line", "get_as_text", "flush", "file_exists", "get_error"]:
		print(H.sig(&"FileAccess", m))
	for m in ["rename_absolute", "remove_absolute", "rename", "remove", "file_exists", "dir_exists_absolute", "make_dir_recursive_absolute", "copy_absolute"]:
		print(H.sig(&"DirAccess", m))
	print("user:// globalized = ", ProjectSettings.globalize_path("user://"))
	print("OS.get_user_data_dir = ", OS.get_user_data_dir())
	# behaviour: rename over existing
	var a := "user://u1_a.txt"; var b := "user://u1_b.txt"
	var f := FileAccess.open(a, FileAccess.WRITE); var ok: bool = f.store_string("AAA"); f.close()
	print("store_string returned ", ok, " type ", type_string(typeof(ok)))
	f = FileAccess.open(b, FileAccess.WRITE); f.store_string("BBB"); f.close()
	var err := DirAccess.rename_absolute(a, b)
	print("rename over existing (Windows) err=", err, " ", error_string(err), " b now=", FileAccess.get_file_as_string(b), " a exists=", FileAccess.file_exists(a))
	var e2 := DirAccess.remove_absolute("user://does_not_exist.bak")
	print("remove missing err=", e2, " ", error_string(e2))
	var g := FileAccess.open("user://nope/x.txt", FileAccess.READ)
	print("open missing -> ", g, " get_open_error=", FileAccess.get_open_error(), " ", error_string(FileAccess.get_open_error()))
	DirAccess.remove_absolute(b)
	quit()
