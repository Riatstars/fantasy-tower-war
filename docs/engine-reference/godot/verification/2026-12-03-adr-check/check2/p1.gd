extends SceneTree
func _initialize() -> void:
	print(Engine.get_version_info().string)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	print("seed12345 randi0=", rng.randi())
	rng.state = 6792046047914391429
	var f := rng.randf()
	print("constructed-state randf=%.17f ==1.0:%s" % [f, f == 1.0])
	rng.state = 6792046047914391429
	print("same state randi pair=", rng.randi(), " ", rng.randi())
	# rounding
	for v in [0.5, 1.5, 2.5, -0.5, -2.5, 66.5]:
		print("round(%s)=%s roundi=%s type=%s" % [v, round(v), roundi(v), type_string(typeof(round(v)))])
	var a: float = 1.1 * 60.0
	print("1.1*60=%.17f ceil=%s ceili=%s round=%s floori=%s" % [a, ceil(a), ceili(a), round(a), floori(a)])
	print("1.1*60 == 66.0:", a == 66.0)
	var q: float = 1.1 * 60000.0
	print("1.1*60000=%.17f round=%s roundi=%s" % [q, round(q), roundi(q)])
	print("2.5*60=%.17f round=%s; 1.5*60=%.17f ceil=%s; 45*60=%s" % [2.5*60.0, round(2.5*60.0), 1.5*60.0, ceil(1.5*60.0), 45.0*60.0])
	var i: int = roundi(q)
	print("(q+500)/1000=", (i + 500) / 1000, " (q+999)/1000=", (i + 999) / 1000)
	print("int(round(2.5))=", int(round(2.5)), " int(-2.7)=", int(-2.7))
	# packed arrays
	var p64 := PackedFloat64Array([0.1])
	var p32 := PackedFloat32Array([0.1])
	var pv := PackedVector2Array([Vector2(0.1, 0.1)])
	print("F64 0.1 exact:", p64[0] == 0.1, " F32:", p32[0] == 0.1, " V2.x:", pv[0].x == 0.1)
	print("Vector2(1,1).length()=%.17f sqrt(2.0)=%.17f equal:%s" % [Vector2(1,1).length(), sqrt(2.0), Vector2(1,1).length() == sqrt(2.0)])
	var big := PackedVector2Array([Vector2(16777217, 0)])
	print("V2 holds 16777217 exactly:", big[0].x == 16777217.0)
	print("is_finite(INF)=", is_finite(INF), " is_finite(NAN)=", is_finite(NAN), " is_finite(1.0)=", is_finite(1.0))
	print("warn integer_division=", ProjectSettings.get_setting("debug/gdscript/warnings/integer_division"))
	print("float is 64-bit: ", 1.0 + 1e-15 != 1.0)
	quit()
