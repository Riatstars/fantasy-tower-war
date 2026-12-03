extends SceneTree
const H = preload("res://h.gd")
class TrNode extends Node:
	pass
func _initialize() -> void:
	var paths: Array = ["res://assets/data/strings/strings.en.translation", "res://csv2/other.en.translation", "res://csv2/other.notes.translation"]
	for p in paths:
		if not ResourceLoader.exists(p):
			print("P8 missing ", p); continue
		var t: Translation = load(p)
		print("P8 ", p, " class=", t.get_class(), " locale=", t.locale, " count=", t.get_message_count())
	var tr_en: Translation = load(paths[0])
	print("P8 get_message(existing) = ", tr_en.get_message(&"msg_progress_updated_gold"))
	var miss = tr_en.get_message(&"no_such_key")
	print("P8 get_message(missing) = '", miss, "' type=", type_string(typeof(miss)), " == &\"\": ", miss == &"")
	print("P8 get_message_list = ", tr_en.get_message_list())
	var o: Translation = load(paths[1])
	print("P8 other(id header) get_message(hello) = ", o.get_message(&"hello"))
	# plain Translation for comparison
	var plain := Translation.new(); plain.locale = "en"; plain.add_message(&"a", "A")
	print("P8 plain Translation get_message(missing) = '", plain.get_message(&"zz"), "' type=", type_string(typeof(plain.get_message(&"zz"))))
	# tr() through TranslationServer
	TranslationServer.add_translation(tr_en)
	TranslationServer.set_locale("en")
	print("P8 locale=", TranslationServer.get_locale(), " loaded=", TranslationServer.get_loaded_locales())
	var rc := RefCounted.new()
	print("P8 RefCounted.tr(existing) = ", rc.tr(&"menu_title"))
	var r = rc.tr(&"no_such_key")
	print("P8 RefCounted.tr(missing) = '", r, "' type=", type_string(typeof(r)))
	print("P8 get_translation_object(en) = ", TranslationServer.get_translation_object("en"), " same as loaded: ", TranslationServer.get_translation_object("en") == tr_en)
	# auto_translate_mode
	print(H.const_(&"Node", &"AUTO_TRANSLATE_MODE_INHERIT"), " | ", H.const_(&"Node", &"AUTO_TRANSLATE_MODE_ALWAYS"), " | ", H.const_(&"Node", &"AUTO_TRANSLATE_MODE_DISABLED"))
	print(H.prop(&"Node", &"auto_translate_mode"))
	var scr := Control.new(); scr.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var lab := Label.new(); scr.add_child(lab); root.add_child(scr)
	lab.text = "menu_title"
	print("P8 child Label under Disabled root: can_auto_translate=", lab.can_auto_translate(), " node.tr(existing)=", lab.tr(&"menu_title"), " root default mode=", root.auto_translate_mode)
	# String.format
	print("P8 format dict: ", "+{gold} gold".format({"gold": "300"}))
	print("P8 format dict int value: ", "+{gold} gold".format({"gold": 300}))
	print("P8 format unknown placeholder: ", "Hi {name}, {missing}!".format({"name": "Bob"}))
	print("P8 format StringName key: ", "Hi {name}".format({&"name": "Bob"}))
	print(H.sig(&"String", &"format"))
	# Font.has_char
	print(H.sig(&"Font", &"has_char"))
	var ff := FontFile.new()
	var e := ff.load_dynamic_font("C:/Windows/Fonts/arial.ttf")
	print("P8 arial load err=", e, " has_char(A)=", ff.has_char("A".unicode_at(0)), " has_char(U+4E2D)=", ff.has_char(0x4E2D), " has_char(U+00B7 middot)=", ff.has_char(0xB7))
	var fb: Font = ThemeDB.fallback_font
	print("P8 ThemeDB.fallback_font class=", fb.get_class(), " has_char(U+4E2D)=", fb.has_char(0x4E2D), " fallbacks=", fb.fallbacks.size())
	var fv := FontVariation.new(); fv.base_font = ff
	var ff2 := FontFile.new(); ff2.load_dynamic_font("C:/Windows/Fonts/msyh.ttc")
	fv.fallbacks = [ff2]
	print("P8 FontVariation(arial)+fallback(msyh) has_char(U+4E2D)=", fv.has_char(0x4E2D), "  arial alone=", ff.has_char(0x4E2D))
	print(H.sig(&"OptimizedTranslation", &"generate"))
	print(H.sig(&"TranslationServer", &"get_translation_object"))
	quit()
