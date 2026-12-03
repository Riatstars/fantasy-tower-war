static func sig(cls: StringName, m: StringName) -> String:
	for d in ClassDB.class_get_method_list(cls, false):
		if d.name == m:
			var args: Array = []
			var defs: Array = d.default_args
			var nd: int = defs.size()
			var na: int = d.args.size()
			for i in na:
				var a: Dictionary = d.args[i]
				var t: String = type_string(a.type) if a.type != TYPE_OBJECT or a.class_name == "" else a.class_name
				if a.type == TYPE_INT and a.class_name != "": t = a.class_name
				if a.type == TYPE_NIL: t = "Variant"
				var s: String = "%s: %s" % [a.name, t]
				var di: int = i - (na - nd)
				if di >= 0: s += " = " + var_to_str(defs[di])
				args.append(s)
			var r: Dictionary = d.return
			var rt: String = "void" if r.type == TYPE_NIL and not (r.usage & PROPERTY_USAGE_NIL_IS_VARIANT) else type_string(r.type)
			if r.class_name != "": rt = r.class_name
			var fl: String = ""
			if d.flags & METHOD_FLAG_STATIC: fl = "static "
			if d.flags & METHOD_FLAG_VARARG: fl += "vararg "
			return "%s%s.%s(%s) -> %s" % [fl, cls, m, ", ".join(args), rt]
	return "MISSING %s.%s" % [cls, m]
static func prop(cls: StringName, p: StringName) -> String:
	for d in ClassDB.class_get_property_list(cls, false):
		if d.name == p:
			return "%s.%s : %s (class=%s hint=%d hint_string=%s)" % [cls, p, type_string(d.type), d.class_name, d.hint, d.hint_string]
	return "MISSING prop %s.%s" % [cls, p]
static func const_(cls: StringName, c: StringName) -> String:
	if ClassDB.class_has_integer_constant(cls, c):
		return "%s.%s = %d" % [cls, c, ClassDB.class_get_integer_constant(cls, c)]
	return "MISSING const %s.%s" % [cls, c]
static func setting(n: String) -> String:
	if ProjectSettings.has_setting(n):
		return "%s = %s" % [n, var_to_str(ProjectSettings.get_setting(n))]
	return "MISSING setting %s" % n
