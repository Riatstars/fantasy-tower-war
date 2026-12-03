# Godot Rendering — Quick Reference

Last verified: 2026-12-03 (project-setting defaults, headless probe on 4.7.2; ADR engine check 2: GLES3 on PC, Intel Iris Xe; Android 14 x86_64 emulator; 2026-12-04 P2 rehearsal on the emulator); 2026-10-21 (Windows driver default, Compositor); 2026-10-17 (4.7 changes); 2026-02-12 (rest) | Engine: Godot 4.7

## What Changed Since ~4.3 (LLM Cutoff)

### 4.7 Changes
- **`AreaLight3D`**: real-time rectangular area lights
- **HDR output** on Windows, macOS, iOS, visionOS and Linux (Wayland)
- **`DrawableTexture2D`**: simple API for drawing on textures (4.7 release notes: https://godotengine.org/releases/4.7/)
- **`CanvasItem` lines**: no antialiasing feather, so lines look thinner
- **`LinearToSRGB` visual shader** no longer clamps to `[0.0, 1.0]` (Forward+, Mobile)
- **`get_format()`** moved from `ImageTexture` / `PortableCompressedTexture2D` to `Texture2D`
- **`rendering/reflections/sky_reflections/roughness_layers`** default `7` → `8` (4.7 migration guide: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html)

### 4.6 Changes
- **Windows driver default is still Vulkan.** D3D12 is opt-in: set `rendering/rendering_device/driver.windows` to `d3d12`, or pass `--rendering-driver d3d12` (Godot source, main/main.cpp at 4.6, 4.7 and 4.7.2)
- **Glow processes before tonemapping** (was after) — uses screen blending mode
- **AgX tonemapper**: new white point and contrast controls
- **SSR overhauled**: better realism, visual stability, and performance

### 4.5 Changes
- **Shader Baker**: Pre-compiles shaders to reduce startup time
- **SMAA 1x**: New anti-aliasing option (sharper than FXAA, cheaper than TAA)
- **Stencil buffer support**: Enables selective geometry masking/portal effects
- **Bent normal maps**: Directional occlusion encoded in normal map textures
- **Specular occlusion**: Ambient occlusion now correctly affects reflections

### 4.4 Changes
- **`RenderingDevice.draw_list_begin`**: Many parameters removed; optional `breadcrumb` added
- **`Shader` default-texture methods**: `set_default_texture_parameter()` takes and
  `get_default_texture_parameter()` returns `Texture`, not `Texture2D` (the shading
  language's `sampler2D` / `texture()` did not change)
- **Particles `.restart()`**: Added optional `keep_seed` parameter

### 4.3 Changes (in training data)
- **`Compositor` resource**: `Compositor` + `CompositorEffect` for post-processing chains. Both are `Resource`s, not nodes
  (Godot source, `class Compositor : public Resource` in scene/resources/compositor.h at 4.6 and 4.7.2)

## Current API Patterns

### Post-Processing (4.3+)
```gdscript
# Use a Compositor resource — NOT manual viewport shader chains.
# Compositor is a Resource, not a node: assign it to the `compositor`
# property of a WorldEnvironment or Camera3D; it never enters the scene tree.
# (Godot source at 4.6 and 4.7.2: `class Compositor : public Resource` in
# scene/resources/compositor.h; `set_compositor` in scene/3d/world_environment.h
# and scene/3d/camera_3d.h)
var compositor := Compositor.new()
compositor.compositor_effects = [MyEffect.new()]  # MyEffect extends CompositorEffect
$WorldEnvironment.compositor = compositor
```

### Anti-Aliasing Options (4.6)
```
Project Settings → Rendering → Anti Aliasing:
- MSAA 2D/3D: Hardware MSAA (quality but expensive)
- Screen Space AA: FXAA (fast, blurry) or SMAA (sharp, moderate cost)  # SMAA new in 4.5
- TAA: Temporal (best quality, ghosting on fast motion)
```

### Rendering Backend Selection (4.6)
```
Project Settings → Rendering → Renderer:
- Forward+ (default): Full featured, desktop-focused
- Mobile: Optimized for mobile/low-end, limited features
- Compatibility: OpenGL 3.3 / WebGL 2, broadest hardware support

Windows default driver: Vulkan; D3D12 only when `rendering/rendering_device/driver.windows`
is set to `d3d12` (Godot source, main/main.cpp at 4.6, 4.7 and 4.7.2)
```

### Compatibility 2D (verified, drivers/gles3 at 4.7.2)
- Consecutive rect/ninepatch/primitive commands batch into one instanced draw while texture, material, clip, blend, filter, repeat and lighting match; every polygon command is its own draw call
- MultiMesh color and custom data are stored as half floats (FP16); 2D+color+custom `buffer` = 16 floats per instance
- `RENDER_TOTAL_DRAW_CALLS_IN_FRAME` is populated for canvas rendering

### Compatibility 2D probes (4.7.2, GLES3 on PC — ADR engine check 2, `verification/2026-12-03-adr-check/check2/`)
- Draw calls for 20 calls of one kind in one CanvasItem (`out_p8_gl.txt`). **Batch into 1:** `draw_line` (thin, width 4, and width 4 antialiased), `draw_multiline` at width > 0, filled `draw_rect`. **One draw per call:** `draw_polyline` (any width), thin (width −1) `draw_multiline`, unfilled `draw_rect`
- `antialiased = true` on a line still adds geometry in 4.7.2 (18 primitives per line vs 2); still one batch
- MultiMesh 2D `buffer` per instance: transform `[x.x, y.x, 0, origin.x, x.y, y.y, 0, origin.y]`, then colour (4), then custom data (4) = 16 floats; checked both ways with `set_instance_transform_2d` / `get_instance_transform_2d` (`out_p6_gl.txt`). Packing is engine code (`drivers/gles3`); on-screen device check pending
- On Android GLES3 (emulator, debug and release, `verification/2026-12-04-p2-rehearsal/`, screenshot `screen_debug_20s.png`): 600 instances of a 4-vertex `ArrayMesh` quad (v = 0 at the top) in a `MultiMeshInstance2D` draw **upright**; per-instance colour and custom data (FP16) reach a `canvas_item` shader (`INSTANCE_CUSTOM` selects the atlas cell and offsets `VERTEX`); a full `buffer` write per frame works. Emulator GPU, so a phone repeat is still part of P2
- Same run: background `ColorRect` + one rope `Node2D` (`draw_multiline` width 4 and width 2) + the MultiMesh + 15 `Sprite2D` keeps from the same atlas = **4 draw calls** per frame; children added later draw on top (ropes, then pawns, then keeps)
- The dummy renderer (`--headless`) stores no MultiMesh data: `buffer` reads back `[]` (`out_p6_headless.txt`)
- Default `QuadMesh` (orientation FACE_Z, size 1 × 1, centred) puts v = 1 at the vertex with y = −0.5, the screen TOP in 2D: in a `MultiMeshInstance2D` it draws textures upside down, and 1 px wide unless `size` is set. Use a 4-vertex `ArrayMesh` with 2D UVs (v = 0 at the top) sized to the cell
- A `canvas_item` shader whose `vertex()` uses `INSTANCE_CUSTOM`, `VERTEX`, `UV` and `COLOR` compiles on GLES3 and the dummy renderer; an unknown identifier fails with `SHADER ERROR` on both, so compilation really runs headless
- `CanvasItem.TEXTURE_FILTER_NEAREST` = 1; the member default is `TEXTURE_FILTER_PARENT_NODE` (0), so children inherit the root's filter
- Android 14 x86_64 emulator, debug APK with `rendering_method.mobile = "gl_compatibility"`: `RenderingServer.get_current_rendering_driver_name()` = `opengl3` (`verification/2026-12-03-adr-check/emulator/out_logcat.txt`). Emulator GPU, not a real phone

### Renderer and import defaults (probed on 4.7.2, new project)
- `rendering/renderer/rendering_method` = `forward_plus`; `rendering_method.mobile` = `mobile` (Vulkan); `rendering_method.web` = `gl_compatibility`
- Setting only `rendering_method` does NOT change the `.mobile` override: for Compatibility on Android also set `rendering/renderer/rendering_method.mobile = "gl_compatibility"`
- `rendering/gl_compatibility/driver.android` = `opengl3`; `rendering/rendering_device/fallback_to_opengl3` = true
- `rendering/textures/vram_compression/import_etc2_astc` = false, `import_s3tc_bptc` = false
- `editor/export/convert_text_resources_to_binary` = true (exported `.tres` become binary)

## Common Mistakes
- Setting `rendering_method = "gl_compatibility"` and expecting Android to use it (the `.mobile` override still defaults to `mobile`)
- Assuming D3D12 is the default driver on Windows (it is Vulkan through 4.7.2; D3D12 is opt-in)
- Adding `Compositor` to the scene tree as a node (it is a `Resource`; assign it to the `compositor` property;
  Godot source, scene/resources/compositor.h, scene/3d/world_environment.h and scene/3d/camera_3d.h at 4.6 and 4.7.2)
- Using manual viewport chains instead of Compositor for post-processing
- Passing or expecting `Texture2D` in `Shader.set_default_texture_parameter()` /
  `get_default_texture_parameter()` (the type is `Texture` since 4.4 — the shading
  language's `sampler2D` / `texture()` did not change)
- Not using Shader Baker for projects with many shader variants
- Drawing a texture with the default `QuadMesh` in a `MultiMeshInstance2D` (upside down, 1 px)
- `draw_polyline`, thin `draw_multiline` or unfilled `draw_rect` inside a loop over many items (one draw call each); use `draw_line` or `draw_multiline` at width > 0
- Reading MultiMesh `buffer` in a `--headless` test (the dummy renderer returns `[]`)
