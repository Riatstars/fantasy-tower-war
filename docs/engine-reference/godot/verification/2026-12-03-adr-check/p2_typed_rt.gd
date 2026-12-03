extends SceneTree
class Svc extends RefCounted:
	signal changed(v: int)
class L extends RefCounted:
	func typed(v: int) -> void:
		print("  typed handler got ", v, " type ", type_string(typeof(v)))
func _initialize() -> void:
	var s := Svc.new()
	var got: Array = []
	s.changed.connect(func(...a): got.append(a))
	var x: Variant = "not an int"
	s.changed.emit(x)
	print("TYPED-RT untyped lambda received: ", got, " type ", type_string(typeof(got[0][0])))
	var l := L.new()
	s.changed.connect(l.typed)
	print("TYPED-RT emitting String to a typed int handler:")
	s.changed.emit(x)
	print("TYPED-RT emit returned")
	s.changed.emit(1, 2)
	print("TYPED-RT emit with 2 args returned")
	quit()
