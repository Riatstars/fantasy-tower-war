# Godot UI — Quick Reference

Last verified: 2026-12-03 (CSV translations, headless probes on 4.7.2); 2026-10-17 (4.7 changes); 2026-02-12 (rest) | Engine: Godot 4.7

## What Changed Since ~4.3 (LLM Cutoff)

### 4.7 Changes
- **`RichTextLabel` images**: `ImageUpdateMask.UPDATE_WIDTH_IN_PERCENT` renamed
  `UPDATE_WIDTH_UNIT`; `add_image()` / `update_image()` take `width_unit` /
  `height_unit` (`RichTextLabel.ImageUnit`) instead of `*_in_percent` booleans,
  and `width` / `height` are `float`
- **`Control.accessibility_live`** is typed `AccessibilityServer.AccessibilityLiveMode`
- **Stretch defaults for new projects**: `display/window/stretch/mode`
  `canvas_items`, `aspect` `expand` (existing projects keep theirs) (4.7 migration guide: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html)
- **`Control.offset_transform_*`**: visual offset transforms that containers
  do not reset; **`PopupMenu`** can show a search bar (4.7 release notes: https://godotengine.org/releases/4.7/)

### 4.6 Changes
- **Dual-focus system**: Mouse/touch focus is now SEPARATE from keyboard/gamepad focus
  - Visual feedback differs by input method
  - Custom focus implementations may need updating
- **TabContainer**: Tab properties editable directly in Inspector
- **TileMapLayer scene tile rotation**: Scene tiles can be rotated like atlas tiles

### 4.5 Changes
- **FoldableContainer**: New accordion-style UI node for collapsible sections
- **Recursive Control behavior**: Disable mouse/focus for entire node hierarchies
  with a single property
- **Screen reader support**: Control nodes work with AccessKit
- **Live translation preview**: Test different locales in-editor
- **`RichTextLabel.push_meta`**: Added optional `tooltip` parameter (from 4.4)

### 4.4 Changes
- **`GraphEdit.connect_node`**: Added optional `keep_alive` parameter

## Current API Patterns

### Theme and Style (4.6)
```gdscript
# Editor uses new "Modern" theme by default
# For game UI, use custom themes as before:
var theme := Theme.new()
theme.set_color(&"font_color", &"Label", Color.WHITE)
theme.set_font_size(&"font_size", &"Label", 24)
```

### Focus Management (4.6 — CHANGED)
```gdscript
# Keyboard/gamepad focus (grab_focus still works)
func _ready() -> void:
    %StartButton.grab_focus()

# IMPORTANT: In 4.6, mouse hover is separate from keyboard focus
# Both can be active simultaneously on different controls
# Test your UI with BOTH mouse and keyboard/gamepad

# Focus neighbors (unchanged)
%Button1.focus_neighbor_bottom = %Button2.get_path()
%Button1.focus_neighbor_right = %Button3.get_path()
```

### FoldableContainer (4.5 — NEW)
```gdscript
# Accordion-style collapsible container
# Add as parent of content you want to make collapsible
# Children show/hide when header is clicked
# Configure via editor properties or code
```

### Recursive Disable (4.5 — NEW)
```gdscript
# Disable mouse/focus for a whole hierarchy (verified on 4.7.2)
%SettingsPanel.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
%SettingsPanel.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
# Values: *_INHERITED = 0, *_DISABLED = 1, *_ENABLED = 2
# Effective result: get_mouse_filter_with_override(), get_focus_mode_with_override()
```

### Localization-Ready UI (best practice)
```gdscript
# Use tr() for all visible strings
label.text = tr("MENU_START_GAME")

# Use auto-wrap for labels (text length varies by language)
label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

# Test with live translation preview in editor (4.5+)
```

### CSV translations (verified on 4.7.2, headless import)
- The first CSV column is the key column whatever its header says; each other column is a locale
- A column whose header starts with `_` (e.g. `_notes`) is ignored; any other extra column becomes a bogus locale (`notes` → `x.notes.translation`)
- The importer writes `<name>.<locale>.translation` NEXT TO the CSV (not under `.godot/`)
- Importer options: `compress` is an int, default 1 → `OptimizedTranslation` (2 also); `compress=0` → plain `Translation`. `delimiter=0` (comma), `unescape_keys=false`, `unescape_translations=true`
- `OptimizedTranslation` stores key hashes: `get_message_list()` → `[]` and `get_message_count()` → 0, each with a WARNING. Use `compress=0` when tools need the key list
- Missing key: `tr()` returns the key itself; `Translation.get_message()` returns `&""` (both translation types)
- `String.format(dict)` fills `{name}` placeholders (int values stringified, `StringName` keys work) and leaves unknown ones as they are
- `Font.has_char(char: int) -> bool` also answers for the font's `fallbacks` but not for OS system fonts: check glyph coverage on the `FontFile` itself
- `Node.AUTO_TRANSLATE_MODE_INHERIT` = 0, `_ALWAYS` = 1, `_DISABLED` = 2 (root Window defaults to ALWAYS); Disabled stops automatic property translation only, `tr()` still translates

## Common Mistakes
- Assuming `grab_focus()` affects mouse focus (keyboard/gamepad only in 4.6)
- Not testing UI with both mouse and gamepad after upgrading to 4.6
- Hardcoding strings instead of using `tr()` for localization
- Not using `FoldableContainer` for collapsible UI (new in 4.5, cleaner than custom)
