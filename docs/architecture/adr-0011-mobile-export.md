# ADR-0011: Mobile Export Pipeline (Android first, iOS outlined)

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
> Not Accepted until acceptance conditions **U-1 … U-7** (user actions) are done (U-1 … U-4
> done on this PC 2026-12-03; U-5 and U-6 done 2026-12-04, release keystore linked and a signed release export verified; U-7 open) and checks
> **A1 … A9** (§ Validation Criteria) pass on the installed 4.7.2 and, for A5–A9, on an Android 10+
> phone. This ADR is technical-setup prerequisite **P3** (architecture.md § Technical Setup gate
> prerequisites) and must pass before the P2 phone spike can run.

## Date

2026-12-03

## Last Verified

2026-12-03 — ProjectSettings defaults probed on the installed 4.7.2 (headless, a throwaway
project outside the repo); toolchain state read from this machine's editor settings; everything
else marked per row in Engine Compatibility.

## Decision Makers

User (platform order "Android first", decided in the systems index and architecture.md;
sub-decisions 1–9, package name and keystore custody decided 2026-12-03 — § Decisions taken),
technical-director (draft). Owners when implemented:
devops-engineer (preset, command, CI), release-manager (version scheme, keystore custody).

## Summary

The UAT build must run on a phone, but nothing needed for an export exists yet: no export
templates, no JDK, no Android SDK, no keystore, no `export_presets.cfg`, and `commands.build` is
unset. This ADR fixes one **Android** preset (non-Gradle APK, arm64-v8a, Compatibility renderer
forced for mobile, portrait, no permissions, all resources plus a JSON include filter, test and
tooling folders excluded), debug and release keystores kept outside the repo, a version scheme,
the headless CLI `commands.build`, `build/` as the gitignored output, and an optional CI export
job; plus a `perf` preset for ADR-0009's measurements and a debug-only `Android-x86_64-debug`
preset for the PC emulator (functional checks only). iOS is outlined and deferred. Critical (★)
ADR (decided 2026-12-03).

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7 (installed 4.7.2.stable.official.ed1daf0bf) |
| **Domain** | Core / Platform (export, build, project settings) |
| **Layer** | Foundation (Platform seam: "Mobile Platform Integration" in architecture.md § System Layer Map). **Critical (★)** — decided 2026-12-03, user (Gap 3) |
| **Knowledge Risk** | HIGH — 4.7 is post-cutoff; export options and Android toolchain versions moved between 4.3 and 4.7 |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; `breaking-changes.md` (4.6→4.7 table, Platform rows); `current-best-practices.md` § Command Line, § Platform (4.5+); `modules/core-platform.md` (§ Feature tags, § Display, § Lifecycle); `modules/rendering.md` § Rendering Backend Selection; `verification/2026-12-03-p4/report.md` (U1, U5, U11, U13); Godot docs "Exporting for Android" (4.7 branch, checked 2026-12-03, not in the reference) |
| **Post-Cutoff APIs Used** | Android 16 KB page support (4.7, listed in `breaking-changes.md`; store build only); everything in the export dialog is post-cutoff by version and unverified unless the table below says otherwise |
| **Verification Required** | A1–A9 in § Validation Criteria: export runs headless and writes the APK; the APK installs and starts on Android 10+; renderer is Compatibility; JSON data listed and read; `.tres` loads by its path after binary conversion; `.translation` loads; feature tags in debug and release APKs (U13 / ADR-0007 V5); `quit_on_go_back=false` survives; no secret in `export_presets.cfg` |

**Engine APIs, settings and tools this decision relies on**

| API / setting / tool | Version risk | Verified where |
|---|---|---|
| CLI `--headless --path <dir> --export-debug <preset> <path>` (implies `--import`); `--export-release` | MEDIUM | `--export-debug` and `--headless`/`--path`: `current-best-practices.md` § Command Line. `--export-release`: listed by `--help` on 4.7.2 (engine check 2026-12-03). **Observed 2026-12-03**: a headless `--export-debug` of the `Android-x86_64-debug` preset exited 0 and wrote an APK that installed and ran on the emulator. Exit code on a failed export: **unverified** — A1 checks the file, not only the exit code |
| `rendering/renderer/rendering_method.mobile` — engine default `"mobile"` when unset | HIGH | **Probed 2026-12-03** on 4.7.2 (headless `ProjectSettings.get_setting`): `rendering_method="forward_plus"`, `rendering_method.mobile="mobile"`, `.web="gl_compatibility"` when unset. The repo's `project.godot` set only `rendering_method` until 2026-12-04 (Gap 1); the `.mobile` override is now set (commit fe65f08). **Observed on the Android 14 emulator (2026-12-03)** (`docs/engine-reference/godot/verification/2026-12-03-adr-check/emulator/out_logcat.txt`): with `rendering_method.mobile="gl_compatibility"` set, the APK runs `gl_compatibility` / `opengl3`. Runtime effect on a phone: confirm A5 |
| `rendering/textures/vram_compression/import_etc2_astc` — default `false` | MEDIUM | Default **probed 2026-12-03**. Whether the Android export refuses to run with it off: **unverified** (A1) |
| `editor/export/convert_text_resources_to_binary` — default `true` | MEDIUM | Default **probed 2026-12-03**. That `ResourceLoader.load("res://….tres")` still loads the converted resource by its `.tres` path: **unverified** (A7) |
| `application/config/version` (string, default `""`) | LOW | Key and default **probed 2026-12-03**; that the Android export uses it as `versionName` when the preset's own field is empty: **observed 2026-12-04** (preset field left empty; `aapt2 dump badging` shows versionName 0.1.0 on the `Android` and `Android-x86_64-debug` debug APKs) |
| `application/config/quit_on_go_back` default `true` → set `false` | HIGH | `core-platform.md` § Lifecycle; survival in the APK: A8 (ADR-0003 owns the setting) |
| `display/window/handheld/orientation` = 1 (Portrait) | HIGH | `core-platform.md` § Display; P4 U11 (ADR-0006 owns the setting); on-device: A5 |
| `OS.is_debug_build()`, `OS.has_feature(tag)` | HIGH | `core-platform.md` § Feature tags, P4 U13 — editor run; debug/release APK values **observed on the emulator 2026-12-04** (`core-platform.md` § Feature tags, `verification/2026-12-04-p2-rehearsal/`): as § 5 lists, and `template` is true in debug too; A6 on the phone still open |
| `OS.get_name()` | LOW | verified 4.7.2: `-> String` (`Windows` in the editor; `Android` on the emulator, 2026-12-03) |
| `ProjectSettings.get_setting(name, default)` | LOW | Used by the 2026-12-03 probe on 4.7.2 |
| Editor settings `export/android/java_sdk_path`, `android_sdk_path`, `debug_keystore`, `debug_keystore_pass` | MEDIUM | **Observed** in this machine's `%APPDATA%/Godot/editor_settings-4.7.tres` (2026-12-03, after U-1 … U-3): `java_sdk_path` now **set** to the Temurin 17 folder (U-2 done); SDK path `%LOCALAPPDATA%/Android/Sdk` (exists); debug keystore `%APPDATA%/Godot/keystores/debug.keystore` **exists** (U-4 done) |
| JDK 17 for Android export | MEDIUM | Godot docs "Exporting for Android" (4.7, checked 2026-12-03); not in the reference. Installed on this PC: Temurin 17 at `C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot` |
| Android SDK CLI: this SDK release replaces the old SDK Manager command-line tool with `android sdk` (`android --no-metrics sdk install <pkg>`; package names use `/`, e.g. `build-tools/35.0.0`; no separate license prompt; usage metrics are sent unless `--no-metrics`) | MEDIUM | Observed on this PC 2026-12-03 (the old tool prints a deprecation notice and "--licenses option is no longer needed"); not in the engine reference |
| An AAB export requires a Gradle ("custom") build | MEDIUM | Godot docs "Exporting for Android" (4.7, checked 2026-12-03); not in the reference |
| Non-Gradle template min SDK 24 / target SDK 36 | MEDIUM | **Observed 2026-12-04** on 4.7.2 (`aapt2 dump badging` on the `Android` and `Android-x86_64-debug` debug APKs): minSdk 24, targetSdk 36; A4 records the release APK |
| Sensitive preset fields (release keystore path, user, password) are written to `.godot/export_credentials.cfg`, not `export_presets.cfg` | HIGH | **unverified** (4.x behaviour from before the cutoff) — A9 greps the file |
| Env vars `GODOT_ANDROID_KEYSTORE_{DEBUG,RELEASE}_{PATH,USER,PASSWORD}` override the keystore fields for CLI/CI | MEDIUM | **unverified** (Godot docs, pre-cutoff) — needed only for CI (sub-decision 6) |
| Export include/exclude filters match `res://`-relative globs where `*` crosses `/` | MEDIUM | **unverified** — A7 lists every data file on the device |
| Android 16 KB page support | MEDIUM | `breaking-changes.md` 4.6→4.7 Platform row (store build only; not needed for sideloaded UAT) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (composition root: `BuildInfo` is built and injected by `AppRoot`, no autoload; `BuildInfo.from_engine()` runs first in ADR-0002 init step 1, before `Strings` (its `strict` flag, ADR-0008) and before `DataLoader` (step 2, ADR-0004's STRICT/LENIENT policy) — ADR-0002's init list carries this ▲ entry). Soft: the project settings owned by ADR-0003 (`quit_on_go_back`) and ADR-0006 (orientation, viewport, stretch, renderer) must be in `project.godot` before checks A5 and A8 mean anything |
| **Enables** | P2 phone spike → acceptance of ADR-0001 (RNG golden values on device), ADR-0006 (600-pawn MultiMesh spike), ADR-0009 (device numbers). Device verification items of ADR-0004 (JSON in package, `.tres` by path, `OS.is_debug_build()` in APKs), ADR-0007 (V5 `mobile` tag; V1/V3 need an installable build), ADR-0003 (`quit_on_go_back` in the APK, lifecycle on device), ADR-0005 (`user://` write on device; iOS file-sharing flags), ADR-0008 (`.translation` in the export) |
| **Blocks** | P2 spike; every story whose acceptance needs "on the minimum phone"; the first UAT-1 tester build |
| **Ordering Note** | User actions U-1 … U-5 first (toolchain and keys), then the `project.godot` edits (§ Implementation Guidelines 2), then the preset (U-6), then A1–A9. A1–A4 need no phone; A5–A9 need any Android 10+ phone (performance numbers additionally need the reference-class phone, ADR-0009) |

## Context

### Problem Statement

Every device acceptance criterion, the P2 spike and five sibling ADRs' verification items need an
installable Android build, and the systems index lists "Mobile Platform Integration" as a
High-Risk technical item because the export path is unproven. The machine state on 2026-12-03 is
further from an export than task-list section B suggests: besides the missing 4.7.2 export
templates (the `export_templates` folder exists and is empty), **no JDK, no Android SDK and no
keystore folder exist**, and the editor's Android SDK path points at a folder that is not there
(state before U-1 … U-4; all four were done later on 2026-12-03, § Migration Plan).
Separately, `project.godot` sets only `renderer/rendering_method`, and the probed 4.7.2 default for
the `.mobile` override is the Mobile (Vulkan) renderer — so a first export would silently not run
the Compatibility renderer the architecture assumes.

### Constraints

- Godot 4.7.2 only; templates must match the editor build exactly (4.7.2.stable).
- Minimum phone reference class: Android 10 (API 29), Helio G85 (arm64), OpenGL ES 3.0+, 720×1,600
  (architecture.md § Minimum phone). iOS: not yet scheduled.
- UAT-1 is offline, sideloaded to testers; no store, no network, no ads or IAP (game brief).
- Secrets never enter git; trunk-based development; CI is GitHub Actions (`.github/workflows/tests.yml`,
  ubuntu, gdUnit4-action, Godot 4.7.2).
- No gameplay autoloads (AD-2); data-driven values (AD-3); `res://` is read-only in exports.
- Windows development machine; commands run from Git Bash (as `commands.test` does).

### Requirements

- One command produces an installable, signed Android APK headlessly (`commands.build`).
- The APK runs the Compatibility renderer in portrait and contains every runtime data file:
  `assets/data/**/*.json`, `ui/*.tres` (loadable by path), the imported strings `Translation`.
- Debug and release builds are distinguishable at runtime by the tags ADR-0004 and ADR-0007 read.
- Testers can install a newer build over an older one (same signing key, increasing versionCode).
- Build outputs and signing material stay out of git; losing a laptop does not lose the release key.

## Decision

**Android first, one shipping preset named `Android`, a non-Gradle APK export for UAT** (decided
2026-12-03, user; sub-decision 1). Gradle ("custom build") is deferred to the store build, where Google Play
requires an AAB and AAB requires Gradle. iOS gets an outline only (§ iOS outline).

**1. Preset settings** (U-6: `export_presets.cfg` was written by the main session at the user's request on 2026-12-04;
the Release keystore fields were filled after U-5; the file is tracked since 2026-12-04, commit 370c2cf, see A9):

| Option | Value | Why |
|---|---|---|
| Name / Platform | `Android` / Android | `commands.build` names it |
| Runnable | on | one-click deploy from the editor |
| Gradle build | **off** (sub-decision 1) | APK is enough to sideload; no Gradle/Android build template to maintain in UAT |
| Export format | APK | AAB needs Gradle |
| Architectures | **arm64-v8a only** (sub-decision 2) | reference class is arm64; Play requires 64-bit; half the native size of a fat APK |
| Min / target SDK | template defaults: **24 / 36, observed 2026-12-04** (`aapt2` on the debug APKs) | non-Gradle export cannot change them; 24 ≤ 29 so every Android 10+ phone installs. A4 records the real values |
| Package unique name | `com.riatstars.towerwar` (decided 2026-12-03, user; sub-decision 3) | becomes permanent once on a store |
| App name | "Tower War" (from `application/config/name`) | |
| Version code / name | § 4 | |
| Permissions | **all off** | offline game; save is `user://` (app-internal, no storage permission; `core-platform.md` § Files) |
| Immersive / edge-to-edge screen | engine defaults (unverified); safe area handled by the HUD (U10 device follow-up, ADR-0006) | |
| User data backup (Android Auto Backup) | off — engine default (unverified option name) | ADR-0005 accepts a restore but does not need it; off is the conservative UAT choice |
| Export mode | **Export all resources** | `.tres` and JSON are loaded by path at runtime (ADR-0004); "selected scenes" would miss them |
| Include filter (non-resource files) | `assets/data/*.json` | ADR-0004 P3 question; harmless if 4.7 already exports JSON |
| Exclude filter | `tests/*, addons/gdUnit4/*, prototypes/*, reports/*, studio-tests/*, production/*, docs/*, design/*, build/*` | keeps test scripts and the test framework out of the shipped package |
| Release keystore | path / alias / password from § 3 | stored in `.godot/` or env vars, never in `export_presets.cfg` |

**1b. Two further presets** (same dialog, U-6; same filters and settings as `Android` unless listed):

| Preset | Differences from `Android` | Use |
|---|---|---|
| `perf` (ADR-0009) | Release template (`--export-release`); custom feature tag `perf_probe`; exclude filter with `tests/unit/*, tests/integration/*, tests/smoke/*` in place of `tests/*` (so `tests/performance/` ships) and still excluding `addons/gdUnit4/*`, and include filter adding `tests/performance/*`; main scene = the harness via the project-setting override `application/run/main_scene.perf_probe` (unverified: checked on its first export); package `com.riatstars.towerwar.perf` so it installs beside the UAT build and uses no tester versionCode; signed with the release key on this PC | Gating performance numbers only (ADR-0009 § Build and run rules); never handed to testers |
| `Android-x86_64-debug` | Architectures **x86_64 only**; exported with `--export-debug` only (debug keystore); output `build/android/tower-war-x86_64-debug.apk` | Functional checks on the PC emulator (AVD `towerwar_api34`, `system-images/android-34/google_apis/x86_64`) before a phone is connected. **Never performance, never testers**; A5–A9 evidence still comes from a phone. Does not change sub-decision 2 (the `Android` preset stays arm64-v8a only) |

**2. Project settings the export depends on** (set in `project.godot` 2026-12-04, commit fe65f08, except the
CSV translation key, which waits for `strings.csv` (the first strings story); owners named): `rendering/renderer/rendering_method.mobile = "gl_compatibility"`
(**this ADR**, Gap 1 — without it Android runs the Mobile renderer); `rendering/textures/vram_compression/import_etc2_astc = true`
(this ADR; mobile texture format, A1); `application/config/version = "0.1.0"` (this ADR, § 4);
orientation `1`, viewport 720×1,280, stretch `canvas_items` + aspect (ADR-0006, P4 U11);
`application/config/quit_on_go_back = false` (ADR-0003); touch/mouse emulation keys (ADR-0007);
CSV translation listed under internationalization (ADR-0008).

**3. Signing and secrets.**
- *Debug keystore*: the per-machine Godot debug keystore at the editor-setting path
  `%APPDATA%/Godot/keystores/debug.keystore` (password `android`, Godot's convention). Not
  secret, not committed, not shared. Debug APKs from two machines cannot replace each other
  without an uninstall — acceptable for developers, never handed to testers.
- *Release (upload) keystore*: created once by the user (U-5) with `keytool`, stored **outside the
  repo** (e.g. `%USERPROFILE%/.keys/towerwar-release.jks`), with the keystore file and its
  passwords backed up in a password manager plus one offline copy (decided 2026-12-03, user;
  sub-decision 4). It is never placed in CI during UAT. Every build handed to a tester is a **release** export signed with this key, so
  testers upgrade in place. At the store build it becomes the Play **upload** key (Play App
  Signing holds the app-signing key, which makes a lost upload key recoverable).
- *Where secrets live*: locally in the editor's Release keystore fields, which 4.x writes to
  `.godot/export_credentials.cfg` (already ignored by `**/.godot/*`; unverified, A9); for the CLI
  or CI, the `GODOT_ANDROID_KEYSTORE_RELEASE_*` environment variables (unverified); in CI, GitHub
  Actions encrypted secrets only (the keystore as base64). Never in `export_presets.cfg`,
  `project.yaml`, `project.godot`, a script or a commit message.
- *`.gitignore`*: add `*.apk`, `*.aab`, `*.idsig`, `*.jks`, `*.keystore`; keep `build/` and
  `**/.godot/*`. **Un-ignore `export_presets.cfg`** (decided 2026-12-03, user; sub-decision 5)
  once A9 shows it holds no secret, so the preset is reviewed, shared and usable by CI.

**4. Version scheme** (decided 2026-12-03, user; sub-decision 7). `versionName` =
`application/config/version`, semantic `MAJOR.MINOR.PATCH` per release-manager conventions,
starting `0.1.0` for UAT-1 and `0.2.0` for UAT-2. `versionCode` = an integer in the preset,
**incremented by one for every build that leaves the developer's machine** and never reused
(Android refuses to install a lower code over a higher one). The hand-off is logged in
`production/releases/uat-builds.md` (versionName, versionCode, commit, date, testers) — the
release-manager's `MAJOR.MINOR.PATCH.BUILD` maps to `versionName` + `versionCode`.

**5. Feature tags.** No custom feature tags in the `Android` and `Android-x86_64-debug` presets;
the `perf` preset adds `perf_probe` (§ 1b, ADR-0009). Runtime decisions read the engine's tags once,
in `AppRoot`, through `BuildInfo` (§ Key Interfaces): `is_debug = OS.is_debug_build()` (ADR-0004's
STRICT/LENIENT data policy) and `is_mobile = OS.has_feature("mobile")` (ADR-0007's pointer family).
`AppRoot` logs `BuildInfo.describe()` once at startup; that line in `adb logcat` is the evidence for
U13 and ADR-0007 V5 (A6). Observed on emulator APKs 2026-12-04 (`verification/2026-12-04-p2-rehearsal/`;
A6 still runs on the phone): debug APK → `debug`, `template`, `mobile`, `android`, `is_debug=true`;
release APK → `release`, `template`, `mobile`, `android`, `is_debug=false`, plus the preset's custom
tag (`perf_probe` in its export). `template` is true in both, so it never tells debug from release.

**6. Build commands and output.** Output goes to `build/android/` (already gitignored; `build/.gdignore`, added 2026-12-04, keeps the editor from scanning or importing it).
`commands.build` in `project.yaml` (the debug export — the everyday build; decided 2026-12-03,
user; sub-decision 8):

```
mkdir -p build/android && "C:/Users/APC/AppData/Local/Programs/Godot/Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-debug "Android" build/android/tower-war-debug.apk
```

Release (tester hand-off; documented in the build log, not a `commands.*` key):

```
mkdir -p build/android && "<same console exe>" --headless --path . --export-release "Android" build/android/tower-war-release.apk
```

Emulator (functional checks only) and performance builds, same form:

```
mkdir -p build/android && "<same console exe>" --headless --path . --export-debug "Android-x86_64-debug" build/android/tower-war-x86_64-debug.apk
mkdir -p build/android && "<same console exe>" --headless --path . --export-release "perf" build/android/tower-war-perf.apk
```

The console executable is used because it keeps stdout and the exit code in Git Bash, as
`commands.test` does. Because the exit code of a failed export is unverified, any wrapper or CI step
must also check that the APK exists and is newer than the start of the command.

**7. Which build measures what.** Testers and performance numbers use **release** exports (no
debugger overhead, LENIENT data policy). Debug exports are for development, remote debugging and the
U13/V5 tag check. ADR-0009 owns the measurement method and may override this for profiling.

**8. CI** (decided 2026-12-03, user, sub-decision 6; not part of P3). After A1–A9 pass locally, add an
`export-android` job to `.github/workflows/tests.yml` (or a sibling workflow), `needs: test`, on push
to `main` and `workflow_dispatch`: ubuntu runner, JDK 17 (`actions/setup-java`), Android SDK packages installed with
`android --no-metrics sdk install platform-tools build-tools/35.0.0 platforms/android-35`, Godot
4.7.2 Linux editor plus the 4.7.2 `.tpz` templates installed to the user templates folder, a
throwaway debug keystore generated in the job with `keytool`, `--export-debug "Android"`, upload the
APK as an artifact with short retention. **Release signing never runs in CI during UAT** — the
release key stays on the user's machine. Value: an include-filter or preset regression fails on the
push that caused it rather than at the next tester hand-off.

### iOS outline (deferred — written as an amendment when iOS is scheduled)

Needs a Mac with Xcode and an Apple Developer account (TestFlight for testers). Godot exports an
Xcode project; a preset `iOS` with bundle id matching the Android package, portrait, Compatibility,
the same include/exclude filters, `application/config/version` as the marketing version. **Must not
enable `UIFileSharingEnabled` / `LSSupportsOpeningDocumentsInPlace`** (ADR-0005: `user://` is the
app's `Documents` folder, `core-platform.md`). No Back event exists on iOS (`core-platform.md`
§ Lifecycle; ADR-0003/0007 handle it). The touch-cancel sentinel (P4 U6) and safe-area units (U10)
are checked on the first iOS device build. The minimum iOS device class is set then (architecture.md
§ Minimum phone). Everything iOS-specific here is unverified.

### Architecture Diagram

```
 repo (git)                                   user machine only (never git)
 ─────────────────────────────                ─────────────────────────────────────────
 project.godot  (renderer.mobile, version,     %APPDATA%/Godot/export_templates/4.7.2.stable/
                 orientation, quit_on_go_back)  JDK 17, Android SDK (paths in Editor Settings)
 export_presets.cfg  (preset "Android",        %APPDATA%/Godot/keystores/debug.keystore
      filters, versionCode; NO secrets)        release .jks + passwords (password manager + backup)
 assets/data/**  src/**                        .godot/export_credentials.cfg (release fields)
            │                                              │
            └──────────► godot --headless --export-{debug|release} "Android" ◄──┘
                                       │
                         build/android/tower-war-{debug|release}.apk   (gitignored)
                                       │ adb install -r
                         phone: AppRoot logs BuildInfo.describe() → logcat (A5–A9)
```

### Key Interfaces

```gdscript
# ---------- Foundation: src/foundation/platform/build_info.gd ----------
## Facts about the running build. Read from the engine once by AppRoot and injected
## (ADR-0002); no other code calls OS.is_debug_build() or OS.has_feature() for policy.
class_name BuildInfo
extends RefCounted

## Tags logged at startup as export evidence (U13, ADR-0007 V5).
const LOGGED_TAGS: PackedStringArray = ["debug", "release", "template", "editor", "mobile", "android", "ios", "pc", "perf_probe"]

## True in editor runs and debug exports (OS.is_debug_build()); ADR-0004 STRICT policy.
var is_debug: bool = false
## True when the "mobile" feature tag is present; ADR-0007 pointer family.
var is_mobile: bool = false
## OS.get_name(), for the log line only.
var platform: String = ""
## application/config/version (versionName), "" if unset.
var version_name: String = ""
## tag -> present, for LOGGED_TAGS.
var tags: Dictionary = {}

## Reads the engine once. Called only by AppRoot.
static func from_engine() -> BuildInfo:
	return null  # body at implementation

## Builds a value without the engine, for tests.
static func make(debug: bool, mobile: bool, platform_name: String, version: String, tag_map: Dictionary = {}) -> BuildInfo:
	return null  # body at implementation

## One log line: "build version=0.1.0 platform=Android debug=false mobile=true tags=[...]".
func describe() -> String:
	return ""
```

`BuildInfo` is added by this ADR (decided 2026-12-03, user; sub-decision 9): ADR-0004 and ADR-0007 already say the
choice is made "once by `AppRoot`"; this gives that one read a type, a test seam and a log line.

### Implementation Guidelines

1. The presets must be named exactly `Android`, `perf` and `Android-x86_64-debug`; `commands.build` must reference `Android`. Only `Android` release exports go to testers; `Android-x86_64-debug` is exported with `--export-debug` only and never measured; only `perf` builds produce performance numbers (ADR-0009).
2. `project.godot` must set `rendering/renderer/rendering_method.mobile="gl_compatibility"` before
   the first export; a build that logs a Vulkan/Mobile renderer on the phone fails P3.
3. The export must use "Export all resources" with the include filter `assets/data/*.json` and the
   exclude filter of § 1 (the `perf` preset additionally includes `tests/performance/*`, § 1b); a new runtime data folder or non-resource extension must be added to the
   include filter in the same change that adds it.
4. Runtime code must load `.tres` only by its `res://….tres` path through `ResourceLoader`; it must
   never list `ui/` for `.tres` files or read them as text (exported they are binary with a remap).
5. Code must never call `OS.is_debug_build()` / `OS.has_feature()` for behaviour outside
   `BuildInfo.from_engine()`; consumers receive `BuildInfo` or a value derived from it.
6. A keystore, keystore password or signing secret must never be committed, pasted into
   `project.yaml`, `project.godot`, `export_presets.cfg`, a script or a log; CI may use only
   GitHub encrypted secrets.
7. Every build given to a tester must be a release export with a versionCode higher than the last
   one handed out, recorded in `production/releases/uat-builds.md`.
8. Build outputs must go under `build/` (gitignored); never into `res://` folders that are exported.
9. Templates, JDK and SDK upgrades go with an engine upgrade only: templates always equal the
   editor's exact version.

## Alternatives Considered

### Alternative 1: Gradle ("custom") build from the start
- **Description**: Install the Android build template into `res://android/`, export via Gradle; APK or AAB.
- **Pros**: Settable min/target SDK, AAB for Play, Android plugins, manifest control.
- **Cons**: Gradle/AGP/build-tools version coupling (the 4.7 template pins AGP; community reports
  of breakage when bumped), a large `android/` tree to ignore or track, slower exports, more to
  install before the first phone build.
- **Rejection Reason**: Not needed until the store build; UAT needs a sideloadable APK as soon as
  possible. Recorded as the planned switch at the store build (Mobile Platform Integration, VS).

### Alternative 2: Fat APK (arm64-v8a + armeabi-v7a)
- **Description**: Ship both ARM ABIs.
- **Pros**: Installs on 32-bit-only low-end phones.
- **Cons**: Larger APK; such phones are below the reference class, so they would install a game
  that cannot meet its budgets.
- **Rejection Reason**: The reference class is arm64; add v7a only if a named UAT tester needs it.

### Alternative 3: Keep `export_presets.cfg` gitignored (current `.gitignore`)
- **Description**: Every machine recreates the preset by hand.
- **Pros**: No risk of committing a secret if 4.7.2 still writes one there.
- **Cons**: Preset drift between machines; CI cannot export; filter changes are unreviewed.
- **Rejection Reason**: Godot 4.x moved credentials out of the file; A9 proves it before un-ignoring.

### Alternative 4: Build only in CI
- **Description**: No local `commands.build`; GitHub Actions makes every APK.
- **Pros**: Reproducible builds, one toolchain.
- **Cons**: The release key would have to live in CI; slow iteration; P3 would wait on CI work.
- **Rejection Reason**: Local first for P3; CI debug exports added after (sub-decision 6).

## Consequences

### Positive
- P3 has a concrete checklist; the P2 spike and five ADRs' device checks become runnable.
- The renderer mismatch is caught before any performance number is taken on the wrong renderer.
- Secrets have exactly one home per context (editor credentials file, env vars, CI secrets).
- Testers get upgrade-in-place release builds with a traceable version.

### Negative
- A JDK and an Android SDK (several GB) must be installed and kept matching the engine.
- Non-Gradle export fixes min/target SDK to the template's values; a store build needs the Gradle switch.
- Hand-incremented versionCode relies on discipline (the build log is the guard).
- Debug APKs signed with per-machine keys cannot replace each other without an uninstall.

## Risks

- **Export silently produces no or a stale APK** (exit code unverified). Mitigation: A1 checks the
  file and its timestamp; any wrapper does the same.
- **4.7.2 Java path validation bug** (a 4.7.2 forum report: "Invalid Java SDK path … Missing bin
  directory"). Mitigation: point the setting at the JDK root that contains `bin/`; if it still fails,
  set `JAVA_HOME` and retry; record the fix in the build log.
- **JSON not in the package or listing differs** (ADR-0004). Mitigation: include filter + A7;
  ADR-0004's fallback is a generated `assets/data/manifest.json`.
- **`.tres` binary conversion breaks a load** (unverified). Mitigation: load by path only (guideline
  4); fallback: set `editor/export/convert_text_resources_to_binary=false`.
- **Release keystore lost.** Mitigation: password-manager + offline copy (U-5); Play App Signing at
  the store build so the upload key can be reset.
- **Secret written into `export_presets.cfg`** by 4.7.2. Mitigation: A9 before un-ignoring; if it
  fails, keep the file ignored and commit a secret-free `export_presets.example.cfg` instead.
- **Phone not in hand** (architecture.md § Minimum phone). Mitigation: A1–A4 need no phone; A5–A9
  run on any Android 10+ phone; performance waits for the reference-class device.

## GDD Requirements Addressed

The ADR Audit (architecture.md § Traceability coverage) assigns **no TR id** to ADR-0011, and the
TR registry is still empty (`requirements: []`). The rows below are the GDD/design rules this
pipeline makes testable on a device; none is "covered" by this ADR alone.

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| systems-index.md | High-Risk "Mobile Platform Integration": export templates and preset unproven; "the UAT build must still run on a phone" | The whole decision; P3 acceptance A1–A9 |
| game-brief.md | Portrait phone game; mobile app for App Store and Google Play (store build after UAT) | Android preset now, Gradle/AAB and iOS deferred with their triggers named |
| touch-mouse-input.md | TR-input-001/002 (touch vs mouse rules) — ADR-0007 picks the family from the `mobile` tag | `BuildInfo.is_mobile`; A6 confirms the tag in APKs |
| campaign-level-data.md | TR-campaign-001/004 — data files; dev builds stop, shipped builds drop and log | JSON include filter (A7); `BuildInfo.is_debug` separates debug and release exports (A6) |
| screen-flow-scene-manager.md | TR-screenflow-004 — Back mapping; background opens Pause | `quit_on_go_back=false` survives export (A8) |
| save-progress.md | TR-save-001/003 — files in `user://`, atomic replace | No storage permission needed; on-device write checked in P2 via this build |
| level-hud.md / menus-screens.md | TR-hud-005, TR-menus-003 — sizes in `ui/*.tres`, strings file | `.tres` load by path after conversion; `.translation` in export (A7) |

## Performance Implications
- **CPU**: None at runtime; `BuildInfo.from_engine()` runs once at startup.
- **Memory**: None at runtime. Excluding tests and the test addon keeps them out of the package.
- **Load Time**: Binary `.tres` conversion is expected to load slightly faster (unmeasured).
- **Network**: None; no permissions requested.
- **Package size**: arm64-only APK; size recorded in the build log from the first export (no budget yet; ADR-0009 may set one).

## Migration Plan

Nothing exists to migrate. Order: U-1 … U-5 (U-1 … U-4 done 2026-12-03, U-5 done 2026-12-04) → `project.godot` (done 2026-12-04, commit fe65f08, except the translations key) and `.gitignore` edits (main session,
after approval) → U-6 preset (written 2026-12-04; Release keystore fields filled 2026-12-04) → set `commands.build` in `project.yaml` (main session) → A1–A9 → record
results in `production/qa/evidence/` (screenshots of the running APK) and the build log → mark task-list
section B rows done → this ADR to Accepted on the user's confirmation.

**User actions — acceptance conditions (do these in order):**

- **U-1 Export templates — done 2026-12-03 on this PC.** Godot 4.7.2 export templates installed in
  `%APPDATA%\Godot\export_templates.7.2.stable\` (Android debug/release templates and
  `android_source.zip` present; the `.tpz` SHA-512 verified against the official release's sums).
  Reinstall: Editor → *Manage Export Templates…* → *Download and Install*, or *Install from File*
  with `Godot_v4.7.2-stable_export_templates.tpz` from the official GitHub release.
- **U-2 JDK 17 — installed 2026-12-03 on this PC** (Eclipse Temurin 17,
  `C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot`). *Editor → Editor Settings →
  Export → Android → Java SDK Path* (`export/android/java_sdk_path`) is now set to that folder
  (2026-12-03). **Done.**
- **U-3 Android SDK — done 2026-12-03 on this PC** at `%LOCALAPPDATA%\Android\Sdk` (the path
  Editor Settings already names): command-line tools, `platform-tools`, `build-tools/35.0.0`,
  `platforms/android-35`, `emulator` and `system-images/android-34/google_apis/x86_64`. This SDK
  release installs packages with the `android` CLI (in `cmdline-tools\latestin\`), not the old
  SDK Manager: `android --no-metrics sdk install <package>`, package names with `/` (e.g.
  `android --no-metrics sdk install build-tools/35.0.0`); there is no separate license step; always
  pass `--no-metrics`. An x86_64 AVD (`towerwar_api34`) exists for the emulator preset (§ 1b).
- **U-4 Debug keystore — done 2026-12-03 on this PC**: it exists at
  `%APPDATA%\Godot\keystores\debug.keystore` (the path in Editor Settings). On another machine,
  if the export reports it missing, create it:
  `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12`
  in that folder.
- **U-5 Release keystore.** *Done 2026-12-04*: created by the user at `%USERPROFILE%\.keys\towerwar-release.jks` (PKCS12, alias `towerwar`, RSA 2048, 10,000 days, DN `CN=RiatStars, O=RiatStars`; certificate SHA-256 `38d9cd4ad2b2c175c50db68124ac88ea2f192596b9c97c8b118d9616c01c356d`); the password manager entry and the offline copy are the user's to keep. Command used: `keytool -genkeypair -v -keystore towerwar-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias towerwar`
  run in a folder **outside the repo**; store the file and both passwords in your password manager
  and one offline copy. Do not paste the passwords into any chat or file in the repo.
- **U-6 Preset.** *Done 2026-12-04*: at the user's request the main
  session wrote `export_presets.cfg` with the three presets of § 1 and § 1b (`Android` arm64-v8a APK,
  `perf`, `Android-x86_64-debug`; filters as § 1 plus `build/*` excluded; versionName left empty so it
  comes from `application/config/version`). The Release keystore fields of `Android` and `perf`
  were filled 2026-12-04 into `.godot/export_credentials.cfg` (a local script; the user typed the password). After
  any later save from *Project → Export…*, re-run A9 before the file is next committed (it is tracked since commit 370c2cf).
- **U-7 Phone.** On an Android 10+ phone enable *Developer options → USB debugging*, connect it,
  and accept the prompt; `adb devices` (from `<SDK>\platform-tools\`) lists it. Needed for A5–A9.

## Validation Criteria

P3 passes when all of these hold (evidence in `production/qa/evidence/`, log excerpts in the build log):

- **A1** `commands.build` exits 0 headless and writes `build/android/tower-war-debug.apk` newer than
  the command start; the release command does the same. No ETC2/ASTC or template error in the output.
  *Partly done 2026-12-03*: a headless debug export of the `Android-x86_64-debug` preset exited 0 and
  its APK installed and ran on the emulator. *2026-12-04*: headless `--export-debug` of `Android` (arm64)
  and `Android-x86_64-debug` both exit 0; `aapt2 dump badging` shows package `com.riatstars.towerwar`,
  versionCode 1, versionName 0.1.0, minSdk 24, targetSdk 36, native-code arm64-v8a / x86_64
  respectively, no uses-permission, allowBackup=false, screenOrientation 1. A headless `--export-release` of
  `Android` (2026-12-04) exits 0 and `apksigner verify` passes (v2 + v3, one signer, the U-5 certificate). The exit code
  of a **failed** export is still to check.
- *Emulator observations (2026-12-03, Android 14 AVD `towerwar_api34`; functional only, not A5–A9
  evidence)*: renderer `gl_compatibility` / `opengl3` with `rendering_method.mobile="gl_compatibility"`;
  visible rect 720×1,600 under `canvas_items` / `expand`; lifecycle order Home → `FOCUS_OUT` (2017)
  then `PAUSED` (2015), return → `FOCUS_IN` (2016) then `RESUMED` (2014); Back →
  `WM_GO_BACK_REQUEST` (1007) (ADR-0003 Decision 6). A real phone still confirms timing (P2).
- **A2** `git status` after both exports shows no new tracked or untracked file outside `build/`
  except the intended `export_presets.cfg`.
- **A3** The `Android` APK contains no `tests/`, `addons/gdUnit4/` or `prototypes/` path (`unzip -l` on the APK
  or its embedded pack listing).
- **A4** The APK manifest's minSdk ≤ 29, its targetSdk, ABI (`lib/arm64-v8a/` only), versionCode and
  versionName are recorded (`aapt2 dump badging` / `apkanalyzer` from the SDK).
- **A5** `adb install -r` succeeds on an Android 10+ phone; the app starts in portrait; logcat shows the
  OpenGL ES (Compatibility) renderer, not Vulkan; a screenshot is retained.
- **A6** logcat shows `BuildInfo.describe()`: debug APK `debug=true mobile=true`, release APK
  `debug=false release=true mobile=true`, `version=0.1.0` (closes P4 U13 export item and ADR-0007 V5).
- **A7** The debug build loads the campaign (all five level files and the region files listed and
  parsed, ADR-0004), every `ui/*.tres` by path, and the strings Translation shows a known key's text.
- **A8** Pressing Back on the Title does not quit (ADR-0003 `quit_on_go_back=false`).
- **A9** `export_presets.cfg` contains no keystore password or release keystore path (grep), and
  `.godot/export_credentials.cfg` is untracked — done 2026-12-04: the Release keystore fields of `Android` and `perf` were filled, without the dialog, into `.godot/export_credentials.cfg` by a local script (the user typed the password); a `--export-release` of `Android` then signed and verified (apksigner v2+v3), the grep found no keystore path, user or password in `export_presets.cfg`, and the file was committed (370c2cf). Not yet observed: what the editor itself writes when the Export dialog saves the presets, so A9 is re-run after any Export-dialog save and before the file is next committed; if it fails, re-ignore the file and commit `export_presets.example.cfg` (§ Risks).

We'll know this was right if the P2 spike and every later tester build come from `commands.build` /
the release command with no manual step beyond the versionCode bump.

## Related

- architecture.md § Technical Setup gate prerequisites (P3), § Minimum phone, § Unverified claims (U11, U13).
- ADR-0002 (BuildInfo injection), ADR-0003 (`quit_on_go_back`), ADR-0004 (JSON inclusion, `.tres`,
  debug policy), ADR-0005 (`user://`, iOS file sharing), ADR-0006 (renderer, orientation, stretch),
  ADR-0007 (pointer family tag), ADR-0008 (`.translation`), ADR-0009 (release builds for measurement).
- `design/gdd/systems-index.md` (High-Risk table), `design/game-brief.md`, `production/task-list.md` § B.
- Godot docs, Exporting for Android (4.7): https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html

## Gaps found (reported, not papered over)

1. **Renderer on Android.** architecture.md:8, :171, :291 and :726 assume the Compatibility renderer
   on phones; `project.godot:18` sets only `renderer/rendering_method="gl_compatibility"`, and the
   4.7.2 default of `rendering_method.mobile` is `"mobile"` (probed 2026-12-03). An Android export
   today would run the Mobile (Vulkan) renderer on a Vulkan-capable phone such as the Mali-G52
   reference class. Fix: set the `.mobile` override (Implementation Guideline 2) — **done 2026-12-04** (commit fe65f08). ADR-0006 should
   cite it too.
2. **P3 under-scoped.** architecture.md:742 and `production/task-list.md:18,20` list only templates,
   preset and `commands.build`; this machine also has no JDK, no Android SDK and no keystore folder
   (U-2 … U-5).
3. **Criticality vs layer — resolved 2026-12-03 (user): ADR-0011 is critical (★).** architecture.md:670 lists ADR-0011 as "should have" (not ★), but its
   layer is Foundation and P3 is a Technical Setup gate prerequisite that blocks P2; at
   `workflow: standard` a Foundation-layer ADR is read as critical. Suggest marking it ★ or recording
   the exception.
4. **No TR assigned.** The ADR Audit (architecture.md:630–648) maps no TR id to ADR-0011; `/architecture-review`
   may want a platform TR (e.g. "the UAT build installs and runs on an Android 10+ phone") from the
   systems-index High-Risk row.
5. **`.gitignore`** no longer ignores `export_presets.cfg` (done 2026-12-04, commit 370c2cf, after A9; sub-decision 5).
6. **`architecture.md:670`** must move ADR-0011 into the critical (★) list (D6, 2026-12-03).

## Decisions taken (2026-12-03, user)

1. **Gradle or not for UAT** — (a) non-Gradle APK now; Gradle/AAB at the store build.
2. **ABIs** — (a) arm64-v8a only for `Android` (and `perf`); the x86_64 emulator preset is debug-only and never shipped.
3. **Package unique name** — `com.riatstars.towerwar` (the `perf` preset uses `com.riatstars.towerwar.perf`).
4. **Release keystore custody** — (a) on this PC outside the repo + password manager + one offline copy; never in CI during UAT.
5. **Commit `export_presets.cfg`** — (a) un-ignore after A9 proves it secret-free (done 2026-12-04, 370c2cf; A9 re-run after any Export-dialog save).
6. **CI export job** — (a) debug-APK job (push to main + manual) after P3 passes locally; release signing stays local.
7. **Version scheme** — (a) semver `versionName` from `application/config/version`, hand-incremented `versionCode` per tester build, logged.
8. **What `commands.build` builds** — (a) the debug APK of `Android`.
9. **`BuildInfo` value object** — (a) added: one engine read, injected, logged.
10. **Criticality** — ADR-0011 is critical (★) (D6).
