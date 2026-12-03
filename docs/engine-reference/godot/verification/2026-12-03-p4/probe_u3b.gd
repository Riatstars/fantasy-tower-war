extends SceneTree
func _init() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 12345
	for i in 16:
		var f: float = r.randf()
		var hex: String = PackedFloat64Array([f]).to_byte_array().hex_encode()
		print("  randf[%d] = %.17f  var_to_str=%s  f64_le_hex=%s  f*2^32=%.1f" % [i, f, var_to_str(f), hex, f * 4294967296.0])
	quit()
