extends SceneTree
func _initialize() -> void:
	var v := Vector2(4097, 0)
	print("Vector2(4097,0).dot(self)=%.1f (exact 16785409)" % v.dot(v))
	print("Vector2(4097,1).cross(Vector2(-1,4097))=%.1f (exact 16785410)" % Vector2(4097,1).cross(Vector2(-1,4097)))
	var a: int = 4097
	print("int math=", a * a)
	var f: float = 4.15 * 60.0
	print("4.15*60=%.17f ceil=%s ceili=%s" % [f, ceil(f), ceili(f)])
	var g: float = 2.05 * 60.0
	print("2.05*60=%.17f int()=%s floori=%s" % [g, int(g), floori(g)])
	var p := JSON.new(); p.parse("[1.1, 4.15]")
	print("json 1.1*60 ceil=", ceili(p.data[0] * 60.0), " json 4.15*60 ceil=", ceili(p.data[1] * 60.0))
	quit()
