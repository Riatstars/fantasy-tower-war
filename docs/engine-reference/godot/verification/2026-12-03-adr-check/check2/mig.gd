class_name MigStep
extends RefCounted
static func step(profile: Dictionary, ctx: String, data: Array) -> Dictionary:
	var out := profile.duplicate(true)
	out["ctx"] = ctx
	out["data"] = data
	return out
