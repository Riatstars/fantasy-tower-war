# Godot Input — Quick Reference

Last verified: 2026-12-03 (Controls and world input, headless probes on 4.7.2); 2026-10-17 (4.7 changes); 2026-02-12 (rest) | Engine: Godot 4.7

## What Changed Since ~4.3 (LLM Cutoff)

### 4.7 Changes
- **Mouse and keyboard device IDs**: `InputEvent.device` is
  `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` (was `0`, which some
  joypads also use). Identify events by type, not `device == 0` (4.7 migration guide: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html)
- **`VirtualJoystick` node**: on-screen joystick with Fixed, Dynamic and
  Following modes
- **Gamepad gyro and accelerometer** readings are available (4.7 release notes: https://godotengine.org/releases/4.7/)

### 4.6 Changes
- **Dual-focus system**: Mouse/touch focus is now separate from keyboard/gamepad focus
  - Visual feedback differs by input method
  - Custom focus implementations may need updating
- **Select Mode keybind changed**: "Select Mode" is now `v` key; old mode renamed "Transform Mode" (`q` key)

### 4.5 Changes
- **SDL3 gamepad driver**: Gamepad handling delegated to SDL library for better cross-platform support
- **Recursive Control disable**: Single property disables mouse/focus for entire node hierarchies

### 4.3 Changes (in training data)
- **InputEventShortcut**: Dedicated event type for menu shortcuts (optional)

## Current API Patterns

### Input Actions (unchanged)
```gdscript
func _physics_process(delta: float) -> void:
    var input_dir: Vector2 = Input.get_vector(
        &"move_left", &"move_right", &"move_forward", &"move_back"
    )
    if Input.is_action_just_pressed(&"jump"):
        jump()
```

### Input Events (unchanged)
```gdscript
func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            handle_click(event.position)
    elif event is InputEventKey:
        if event.keycode == KEY_ESCAPE and event.pressed:
            toggle_pause()
```

### Focus Management (4.6 — CHANGED)
```gdscript
# Mouse/touch and keyboard/gamepad focus are now SEPARATE
# Visual styles may differ depending on which input method is active
# If you have custom focus drawing, test with both input methods

# Standard approach still works:
func _ready() -> void:
    %StartButton.grab_focus()  # Keyboard/gamepad focus

# But be aware: mouse hover focus != keyboard focus in 4.6
```

### Gamepad (4.5+ — SDL3 backend)
```gdscript
# API unchanged, but SDL3 provides:
# - Better device detection across platforms
# - Improved rumble support
# - More consistent button mapping

func _input(event: InputEvent) -> void:
    if event is InputEventJoypadButton:
        if event.button_index == JOY_BUTTON_A and event.pressed:
            confirm_selection()
```

### Touch (verified on 4.7.2 source)
- `InputEventScreenTouch`: `index`, `position`, `pressed`, `canceled`, `double_tap`
- Android ACTION_CANCEL → ScreenTouch `pressed=false, canceled=true`; iOS touchesCancelled → `pressed=false, canceled=false, position=(-1,-1)`
- `input_devices/pointing/emulate_mouse_from_touch` default true; `emulate_touch_from_mouse` default false
- `Input.use_accumulated_input` default true merges consecutive same-index ScreenDrag events
- `input_devices/pointing/android/enable_long_press_as_right_click` default false; `.../android/enable_pan_and_scale_gestures` default false

### Controls and world input (verified headless on 4.7.2 via `Viewport.push_input`)
- A Control with mouse filter STOP consumes a ScreenTouch press over it, and that finger's later drags and release (touch focus stays with the Control); a mouse press likewise
- A drag that started in the world and passes over a STOP Control: the drag/motion events over it are consumed, the release over it still reaches `_unhandled_input`. Gestures must act on the release position, not on continuous moves
- A Control subtree with `mouse_behavior_recursive = MOUSE_BEHAVIOR_DISABLED`, or a `MOUSE_FILTER_PASS` Control, lets presses, drags and releases through
- `MOUSE_BUTTON_LEFT` = 1, `MOUSE_BUTTON_RIGHT` = 2; `InputEventMouseMotion.relative`, `.button_mask`; `InputEventKey.echo` (bool)
- Not verified headless: touch-to-mouse emulation through the Input singleton (the headless display server does not dispatch `Input.parse_input_event`); device check in the phone spike

## Common Mistakes
- Not testing both mouse and keyboard focus paths (dual-focus in 4.6)
- Assuming `grab_focus()` affects mouse focus (it only affects keyboard/gamepad in 4.6)
- Using string literals instead of `StringName` (`&"action"`) for action names in hot paths
