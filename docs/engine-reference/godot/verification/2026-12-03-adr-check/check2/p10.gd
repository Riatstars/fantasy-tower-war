extends SceneTree
func _initialize() -> void:
	var c1: Callable = MigStep.step.bind([1, 2])
	print("form MigStep.step.bind: valid=", c1.is_valid(), " static? method=", c1.get_method(), " -> ", c1.call({"a": 1}, "CTX"))
	var c2 := Callable(MigStep, "step").bind([3])
	print("form Callable(MigStep,'step').bind: ", c2.call({}, "X"))
	var arr: Array[Callable] = [c1, c2]
	print("typed Array[Callable] ok size=", arr.size(), " bound args=", c1.get_bound_arguments())
	print("floori(2.9)=", floori(2.9), " floori(-0.5)=", floori(-0.5), " roundi(12.3*10)=", roundi(12.3 * 10.0), " 12.3*10=%.17f" % (12.3 * 10.0))
	print("floori(1e300)=", floori(1e300), " floori(INF)=", floori(INF), " floori(NAN)=", floori(NAN), " int(1e19)=", int(1e19))
	print("is_finite: 1e300 ", is_finite(1e300), " INF ", is_finite(INF), " NAN ", is_finite(NAN))
	for txt in ["[1e400]", "[-1e400]", "[NaN]", "[Infinity]", "[1e300]"]:
		var j := JSON.new()
		var e := j.parse(txt)
		print(txt, " -> err=", e, " data=", j.data if e == OK else j.get_error_message())
	quit()
