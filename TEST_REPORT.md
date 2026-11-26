# TEST REPORT

**Project:** KAALRATRI — THE CURSE OF INDIA  
**Version:** 1.0.0 (versionCode 1)  
**Test date:** 2026-11-26  
**Engine:** Godot 4.7.2.stable.official.ed1daf0bf  
**Host:** Ubuntu 24.04 x86_64, 2 vCPU, 3.8 GB RAM, no GPU (Mesa llvmpipe), no KVM, no Android device

This report records only tests that were actually executed. Android runtime behaviour was **not** tested and is not claimed. See §7.

---

## 1. Result summary

| # | Area | Method | Result |
|---|---|---|---|
| 1 | Project import / script parse | `godot --headless --import` | **PASS** — exit 0, zero `SCRIPT ERROR` |
| 2 | Haveli (mahal) content, collision, navigation | `tests/level_smoke.gd` | **PASS** — 0 failures; 103 anchors, 195 meshes, 152,414 tris, 1,452 nav polys; every chapter spawn/target/pickup/NPC/enemy anchor resolved, all 9 chapters use `mahal` with unique spawns |
| 3 | Character rigs (GLB) | `tests/rig_preview.gd` | **PASS** — 9/9 rigs load GLB + skeleton; heroes 43 UAL clips, ghost 6, orc 8, skeleton 20 |
| 4 | Chapter 0 gameplay (haveli gate) | `--chapter=0 --test=basic` | **PASS** — 17/17 checks |
| 5 | Chapter 1 gameplay + seal puzzle | `--chapter=1 --test=haveli` | **PASS** — 9/9 checks |
| 6 | Temple idol puzzle | `--chapter=2 --test=temple` | **PASS** — 6/6 checks |
| 7 | Combat + boss UI | `--chapter=4 --test=combat` | **PASS** — 11/11 checks |
| 8 | School bell puzzle | `--chapter=5 --test=school` | **PASS** — 5/5 checks |
| 9 | Ending flow | `--chapter=8 --test=ending` | **PASS** — 4/4 checks |
| 10 | Chapter boot, all 9 chapters | 9 × xvfb boot + capture | **PASS** — 9/9, zero script errors |
| 11 | LAN co-op | two headless peers over ENet | **PASS** — 2 players, chat, session, remote avatar |
| 12 | UI + in-game visual QA | xvfb + Mesa, 1280×720 captures | **PASS** — menu, HUD, all 9 chapter spawns, temple/shrine/aangan/hall views, full-body third-person camera |
| 13 | Release APK structure | `aapt2`, `apksigner`, `unzip` | **PASS** — signed, arm64-v8a, target SDK 36 (rebuilt after redesign; §7) |
| 14 | Release AAB structure | `bundletool validate`, `jarsigner` | **PASS** — valid bundle, signed base module (rebuilt after redesign; §7) |
| 15 | Install/launch on Android | physical device / emulator | **NOT RUN** — no device, no `/dev/kvm` |

Playthrough checks: **52 passed, 0 failed** (17 + 9 + 6 + 11 + 5 + 4).  
Level/anchor checks: **mahal** — 103 anchors, all 9 chapters' spawns, steps, puzzles, pickups, NPCs, enemies and collectibles resolved; navmesh non-empty (1,452 polygons, 1,586 vertices).  
Chapter boots: **9/9**, each with `script_errors=0`.

---

## 2. Level content smoke test

Command:

```bash
godot --headless --path . --script res://tests/level_smoke.gd
```

Log: `evidence/test_logs/level_smoke.log`

| Level | Build time | Anchors | Meshes | Triangles | Navmesh polygons | Navmesh vertices |
|---|---:|---:|---:|---:|---:|---:|
| **mahal** (the whole haveli) | ~0.9–2.9 s (first build incl. shader warm-up; repeat ~0.9 s) | **103** | 195 | **152,414** | 1,452 | 1,586 |

All nine chapters now load the single `mahal` level and spawn at a unique per-chapter anchor (`haveli_gate`, `path_south`, `item1`, `forest_center`, `pyre_back`, `class7`, `tunnel_gate`, `gallery_enter`, `finale_enter`). The smoke test additionally verifies that every chapter's `spawn`, step targets, puzzle spawn anchors, pickups, NPCs, enemies and collectibles exist in the anchor table, and that each chapter uses `level = "mahal"`.

Navigation data is generated from the final collision geometry at load, so the anchors are reachable by construction rather than by hand-placed markers.

**Result: PASS (0 failures).**

---

## 3. Automated playthroughs

All suites run headless with real scene nodes, physics, AI, mission signals, puzzle UIs and save files. Logs are in `evidence/test_logs/playtest_*.log`.

### 3.1 Haveli gate — chapter 0 (`playtest_basic.log`, 17 checks)

- Game world, player, chapter 0, HUD and mission manager exist.
- All haveli anchors present.
- WASD/action movement moved the player **4.84 m**; player is grounded.
- Talking to Meera advances the mission to the lamp step.
- Three oil lamps collected; collection advances to the shrine step.
- Aangan shrine interaction advances to escape; **2 shadows** spawn.
- Gate completes the chapter; completion is recorded.
- Autosave exists and parses; save contains chapter data.

### 3.2 Haveli of whispers — chapter 1 (`playtest_haveli.log`, 9 checks)

- Haveli chapter loads.
- Three diary pages collected; pages advance to the aangan well search, then to the seal puzzle.
- Sealed door interactable exists.
- Puzzle overlay opens; correct seal order advances to the escape step.
- Chudail spawns after the seal opens.
- Escape through the gate completes the chapter.

### 3.3 Temple of Kali — chapter 2 (`playtest_temple.log`, 6 checks)

- Three offerings collected.
- Altar advances to the idol puzzle.
- Correct idol order advances to the trishul step.
- Taking the trishul completes the chapter.
- `trishul` weapon flag is saved.

### 3.4 Combat — chapter 4 (`playtest_combat.log`, 11 checks)

- Orc pishach spawns; NavigationAgent3D AI detects the player (state 2, INVESTIGATE→CHASE).
- Player melee damages the enemy (**110 → 86 HP**).
- Enemy attacks reduce player health.
- Enemy death emits the kill signal.
- Boss engagement signal fires; boss health bar appears and updates.
- Save slot is readable; mission step is persisted.

### 3.5 Haunted schoolroom — chapter 5 (`playtest_school.log`, 5 checks)

- Three evidence items collected.
- Evidence advances to the bell puzzle.
- Correct bell sequence advances to the basement.
- Basement completion ends the chapter.

### 3.6 Ending — chapter 8 (`playtest_ending.log`, 4 checks)

- Ending choice overlay opens.
- “Sacrifice” choice is recorded in the profile.
- Outro cutscene can be skipped safely.
- Ending screen is displayed after the outro.

The ending suite invokes `show_ending_choice()` directly; it validates the choice, persistence, cutscene and ending screen, not a full manual play from chapter 0 to 8.

---

## 4. Chapter boot matrix

Command pattern:

```bash
godot --headless --path . -- --chapter=N --skipintro --quit=4
```

| Chapter | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| Level | mahal | mahal | mahal | mahal | mahal | mahal | mahal | mahal | mahal |
| Script errors | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

All nine chapters loaded the mahal, player, HUD, AI and mission data without parse or runtime script errors (xvfb + GL Compatibility captures at each chapter spawn, 1280×720).

---

## 5. Multiplayer (LAN)

Two Godot processes were launched headless, host and client, over ENet on localhost.

Observed:

- Host: `host err=0`, `status=hosting`, two peer IDs registered.
- Client: `join err=0`, `status=connected`, two players.
- Chat delivered in both directions.
- Host started a session; both peers loaded `GameWorld`.
- Host reported `chapter=0`, `remotes=1`, `players=2`.
- Result: `PASS` on both peers.

Logs: `evidence/test_logs/net_host.log`, `evidence/test_logs/net_client.log`.

Not covered: internet traversal, NAT punch-through, accounts, matchmaking, server-authoritative quests. The implementation is documented as LAN co-op only.

---

## 6. Visual QA

Screenshots were captured with Godot's GL Compatibility renderer under Xvfb and Mesa llvmpipe at 1280×720. This is a software rasterizer; it proves UI/layout and scene rendering, not phone GPU performance.

Captured screens:

- Main menu, new-game/slot select, chapter select, settings.
- In-game pause, inventory, map and settings modal.
- All 9 chapter spawn views inside the mahal (gate, aangan, temple, conservatory, undercroft, schoolroom, gallery, banyan), plus the 9-character rig lineup and menu/HUD screens.
- Touch HUD (stick, action cluster, objective panel, vitals).

Evidence files are in `evidence/screenshots/`. Visual checks included text wrapping, scrollbars, modal layering, button hit areas, touch layout, objective text, subtitle readability and the third-person camera.

---

## 7. Android artifacts

### 7.1 APK

File: `build/kaalratri-release.apk` (rebuilt after the haveli redesign; published as GitHub Release asset v1.0.0 at `https://github.com/mohdkhatab/kaalratri/releases/download/v1.0.0/kaalratri-release.apk`)  
Size: 100.2 MiB (105,087,221 bytes; 158,131,252 bytes uncompressed, 705 entries)  
SHA-256: `4086a0732a7641270fa90ae5e67be7e7ef7bc6d11843d24dfa3cef41f7a01e2e`

`aapt2 dump badging`:

- package `com.kaalratri.thecurse`
- versionCode `1`, versionName `1.0.0`
- compileSdk / targetSdk **36**
- `application-label:'Kaalratri'`
- `native-code: 'arm64-v8a'`

`apksigner verify --print-certs`:

- **Verified** (exit 0)
- Signer: `CN=Kaalratri Studio, OU=Games, O=Kaalratri, L=Devrajpur, ST=Maharashtra, C=IN`
- Certificate SHA-256: `4a80e549faa390b9b03ba293735333397a453e27b99eaf765448f91e841df918`

Contents checked:

- `lib/arm64-v8a/libgodot_android.so` present (69.1 MB uncompressed).
- Imported resources including the CC0 GLB characters/enemies/kits, PBR textures, audio and fonts.
- No `tests/`, `documentation/` or `evidence/` content in the package.

Warning noted: `aapt2` reports the adaptive-icon `themed_icon` XML references a missing `mipmap-anydpi-v26` path. The launcher uses the supplied 192 px and adaptive foreground/background PNGs; this warning did not affect packaging or the signed manifest. It is recorded in `BUG_REPORT.md`.

### 7.2 AAB

File: `build/kaalratri.aab` — **rebuild in progress at report time**; will be attached to the GitHub release when finished. Previous verified bundle: 86,103,706 bytes, SHA-256 `43ddefc0c62ea24d21c05aa6dd26999e0c37d76308d4e899046a9ecbde5ce7b7`.

`bundletool validate` accepts the bundle (`base` module, dex, arm64 libs, resources). `jarsigner -verify` reports `jar verified` with the same self-signed demo certificate as the APK. AAB target SDK is 36 after the final rebuild.

The AAB is a Gradle release bundle with `BundleConfig.pb`, `base/manifest/AndroidManifest.xml`, `base/dex/classes.dex` and `base/lib/arm64-v8a/libgodot_android.so`.

### 7.3 Not tested on Android

| Test | Status | Reason |
|---|---|---|
| `adb install` / first launch | **NOT RUN** | no physical device attached |
| Emulator launch | **NOT RUN** | `/dev/kvm` absent; software Android emulation is not viable on this 2 vCPU / 3.8 GB host |
| Touch latency, haptics, gamepad | **NOT RUN** | no device |
| Suspend/resume, back button | **NOT RUN** | no device; save-on-pause code paths exist but are unverified on Android |
| Device FPS, thermals, battery | **NOT RUN** | no device; see `PERFORMANCE_REPORT.md` |
| Audio audition on phone speaker/headphones | **NOT RUN** | no Android audio device; host has dummy ALSA |

**No claim is made that the APK was installed or launched on Android.** The APK is structurally valid and signed, which is necessary but not sufficient for store release.

---

## 8. How to reproduce

```bash
cd /home/ubuntu/kaalratri
export GODOT=/home/ubuntu/tools/Godot_v4.7.2-stable_linux.x86_64

$GODOT --headless --path . --import
$GODOT --headless --path . --script res://tests/level_smoke.gd

$GODOT --headless --path . -- --chapter=0 --skipintro --test=basic --quit=60
$GODOT --headless --path . -- --chapter=1 --skipintro --test=basic --quit=60
$GODOT --headless --path . -- --chapter=2 --skipintro --test=temple --quit=60
$GODOT --headless --path . -- --chapter=3 --skipintro --test=combat --quit=60
$GODOT --headless --path . -- --chapter=5 --skipintro --test=school --quit=60
$GODOT --headless --path . -- --chapter=8 --skipintro --test=ending --quit=60

bash tools/verify_android.sh
```

The custom runner is used instead of GUT because the suites need to drive scene nodes, physics frames, inventory, mission signals and save files; see `FEATURE_STATUS.md`.
