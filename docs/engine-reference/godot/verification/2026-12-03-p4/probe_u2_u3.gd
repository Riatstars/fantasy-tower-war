extends SceneTree
const H = preload("res://h.gd")
func _init() -> void:
	print("--U2")
	print(H.sig(&"JSON", &"parse_string")); print(H.sig(&"JSON", &"parse")); print(H.sig(&"JSON", &"stringify"))
	print(H.sig(&"JSON", &"get_error_line")); print(H.sig(&"JSON", &"get_error_message")); print(H.sig(&"JSON", &"get_data")); print(H.sig(&"JSON", &"get_parsed_text"))
	var v = JSON.parse_string('{"a": 3, "b": 3.0, "c": -0, "d": 9007199254740993, "e": 1e3, "f": [1,2], "g": 12345678901234567890}')
	for k in v: print("  ", k, " -> ", var_to_str(v[k]), " type=", type_string(typeof(v[k])))
	print("  stringify ints-as-float: ", JSON.stringify({"x": 3.0, "y": 3, "z": 0.1, "w": 1e20, "big": 9007199254740993, "neg": -2.5}))
	print("  stringify sort_keys=true default: ", JSON.stringify({"b": 1, "a": 2}))
	print("  stringify indent: ", JSON.stringify([1.0, 2.5], "\t"))
	print("  stringify full_precision 0.1: ", JSON.stringify(0.1, "", true, true))
	print("  roundtrip 0.1+0.2: ", JSON.stringify(0.1 + 0.2), " full=", JSON.stringify(0.1 + 0.2, "", true, true))
	var j := JSON.new()
	var err := j.parse('{"a": 1,\n "b": }')
	print("  bad parse err=", err, " ", error_string(err), " line=", j.get_error_line(), " msg=", j.get_error_message())
	print("  parse_string bad -> ", JSON.parse_string("{bad"))
	print("--U3")
	print(H.prop(&"RandomNumberGenerator", &"seed")); print(H.prop(&"RandomNumberGenerator", &"state"))
	for m in ["randf", "randi", "randi_range", "randf_range", "randfn", "randomize", "rand_weighted"]: print(H.sig(&"RandomNumberGenerator", m))
	var r := RandomNumberGenerator.new(); r.seed = 12345
	print("  state after seed=12345: ", r.state)
	var fs: PackedStringArray = []
	for i in 16: fs.append("%.17g" % r.randf())
	print("  randf x16: ", ", ".join(fs))
	r.seed = 12345
	var is_: PackedStringArray = []
	for i in 16: is_.append(str(r.randi()))
	print("  randi x16: ", ", ".join(is_))
	r.seed = 12345
	var rr: PackedStringArray = []
	for i in 8: rr.append(str(r.randi_range(0, 99)))
	print("  randi_range(0,99) x8: ", ", ".join(rr))
	r.seed = 12345; r.randf(); var st: int = r.state; var a1 := r.randf(); r.state = st; var a2 := r.randf()
	print("  state save/restore equal: ", a1 == a2, " ", a1)
	var r2 := RandomNumberGenerator.new(); r2.seed = 12345; var s0 := r2.state; r2.state = s0
	print("  default new RNG seed/state: ", RandomNumberGenerator.new().state != 0)
	quit()
