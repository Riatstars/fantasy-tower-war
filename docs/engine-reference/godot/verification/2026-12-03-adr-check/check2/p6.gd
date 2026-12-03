extends SceneTree
var frames := 0
var mmi: MultiMeshInstance2D
func _initialize() -> void:
	print("driver=", RenderingServer.get_current_rendering_driver_name(), " method=", RenderingServer.get_current_rendering_method())
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.instance_count = 2
	var t := Transform2D(Vector2(1, 2), Vector2(3, 4), Vector2(5, 6))
	mm.set_instance_transform_2d(0, t)
	mm.set_instance_color(0, Color(0.25, 0.5, 0.75, 1))
	mm.set_instance_custom_data(0, Color(7, -1, 0.5, 0))
	print("buffer after setters: ", mm.buffer.slice(0, 16))
	var b := PackedFloat32Array()
	b.resize(32)
	var row := [11, 12, 13, 14, 15, 16, 17, 18, 1, 1, 1, 1, 0, 0, 0, 0]
	for i in 16: b[16 + i] = row[i]
	mm.buffer = b
	var r := mm.get_instance_transform_2d(1)
	print("buffer [11..18] -> x=", r.x, " y=", r.y, " origin=", r.origin)
	var q := QuadMesh.new()
	var arr := q.get_mesh_arrays()
	print("QuadMesh orientation=", q.orientation, " verts=", arr[Mesh.ARRAY_VERTEX], " uvs=", arr[Mesh.ARRAY_TEX_UV], " idx=", arr[Mesh.ARRAY_INDEX])
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float anim_step;\nvarying vec4 cd;\nvoid vertex() {\n\tcd = INSTANCE_CUSTOM;\n\tVERTEX += vec2(0.0, cd.b * 2.0);\n\tUV.x = mix(UV.x, 1.0 - UV.x, step(cd.g, 0.0));\n\tCOLOR *= vec4(1.0);\n}\nvoid fragment() {\n\tCOLOR = texture(TEXTURE, UV) * COLOR;\n}\n"
	print("good shader uniforms: ", sh.get_shader_uniform_list())
	var bad := Shader.new()
	bad.code = "shader_type canvas_item;\nvoid vertex() {\n\tVERTEX += NO_SUCH_BUILTIN;\n}\n"
	print("bad shader set (expect error above if compiled)")
	var mat := ShaderMaterial.new(); mat.shader = sh
	mmi = MultiMeshInstance2D.new(); mm.mesh = q; mmi.multimesh = mm; mmi.material = mat
	root.add_child(mmi)
	var bm := ShaderMaterial.new(); bm.shader = bad
	var n2 := MultiMeshInstance2D.new(); var mm2 := MultiMesh.new(); mm2.transform_format = MultiMesh.TRANSFORM_2D; mm2.instance_count = 1; mm2.mesh = q; n2.multimesh = mm2; n2.material = bm
	root.add_child(n2)
	print("visible_rect=", root.get_visible_rect(), " stretch=", ProjectSettings.get_setting("display/window/stretch/mode"), "/", ProjectSettings.get_setting("display/window/stretch/aspect"))
func _process(_d: float) -> bool:
	frames += 1
	return frames > 3
