extends SceneTree

var lg: Array = []
var frames: int = 0
var st: Dictionary = {"ran": false, "lam_noself": 0, "lam_self": 0}

class Prio extends Node:
	var tag: String
	var l: Array
	func _init(t: String, p: int, a: Array) -> void:
		tag = t; process_priority = p; l = a; name = t
	func _process(_d: float) -> void:
		if l.size() < 8:
			l.append("%s(%d)" % [tag, process_priority])

class RN extends Node:
	var l: Array
	func _init(n: String, a: Array) -> void:
		name = n; l = a
	func _ready() -> void:
		l.append("ready " + name)

class Svc extends RefCounted:
	signal changed(v: int)

class View extends Node:
	var hits: int = 0
	var st: Dictionary
	func on_changed(_v: int) -> void:
		hits += 1
	func connect_lambdas(s: Svc, d: Dictionary) -> void:
		st = d
		s.changed.connect(func(_v): d.lam_noself += 1)          # does not use self
		s.changed.connect(func(_v): hits += 1; st.lam_self += 1)  # uses self

func _initialize() -> void:
	# V1: tree order deliberately opposite to priority order
	root.add_child(Prio.new("EndOfFrame", 1000, lg))
	var ba := Node.new(); ba.name = "BranchA"; root.add_child(ba)
	ba.add_child(Prio.new("LevelView", 100, lg))
	root.add_child(Prio.new("MatchRunner", 0, lg))
	var bb := Node.new(); bb.name = "BranchB"; root.add_child(bb)
	var deep := Node.new(); deep.name = "Deep"; bb.add_child(deep)
	deep.add_child(Prio.new("AppRoot", -100, lg))
	# V4: ready order
	var rl: Array = []
	var p := RN.new("Parent", rl); var c := RN.new("Child", rl); var g := RN.new("GrandChild", rl)
	c.add_child(g); p.add_child(c); root.add_child(p)
	set_meta("rl", rl)
	# V2: synchronous emit
	var s := Svc.new()
	s.changed.connect(func(_v): st.ran = true)
	s.changed.emit(1)
	print("V2 handler ran before emit() returned: ", st.ran)
	# V3a: method connection, free()
	var v := View.new(); root.add_child(v)
	s.changed.connect(v.on_changed)
	print("V3a connections before free: ", s.changed.get_connections().size())
	v.free()
	print("V3a connections after free(): ", s.changed.get_connections().size())
	s.changed.emit(2)
	print("V3a emit after free done (no error above = OK)")
	# V3b: queue_free -> still connected and still called this frame
	var v2 := View.new(); root.add_child(v2)
	s.changed.connect(v2.on_changed)
	v2.queue_free()
	s.changed.emit(3)
	print("V3b queued view hits in same frame after queue_free: ", v2.hits, " connected: ", s.changed.is_connected(v2.on_changed))
	set_meta("svc", s)
	# V3c: lambdas created by a view
	var v3 := View.new(); root.add_child(v3)
	var before: int = s.changed.get_connections().size()
	v3.connect_lambdas(s, st)
	print("V3c connections after 2 lambdas: ", s.changed.get_connections().size(), " (before ", before, ")")
	v3.free()
	print("V3c connections after view free(): ", s.changed.get_connections().size())
	s.changed.emit(4)
	print("V3c lambda(no self) calls after view freed: ", st.lam_noself, "  lambda(self) calls: ", st.lam_self)

func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		print("V4 ready order: ", get_meta("rl"))
	if frames == 2:
		var s: Svc = get_meta("svc")
		print("V3b connections next frame: ", s.changed.get_connections().size())
		s.changed.emit(5)
		print("V3b emit next frame done")
	if frames == 3:
		print("V1 process order (2 frames): ", lg)
		return true
	return false
