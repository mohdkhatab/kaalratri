# TEST PLAN & ACCEPTANCE CRITERIA

## A. Automated (executed)

| ID | Test | Method | Pass criterion |
|---|---|---|---|
| A1 | All levels build | `tests/level_smoke.gd` | 9/9 levels, no missing mission anchors, non-empty navmesh |
| A2 | Boot & menu | headless boot + xvfb screenshot | no script errors; menu visible |
| A3 | Movement | `--test=basic` | player moves >0.8 m from WASD action; grounded |
| A4 | Dialogue/objective | `--test=basic` | talking to Meera advances to lamp step |
| A5 | Pickups | `--test=basic` | 3 lamps collected; mission advances |
| A6 | Interaction & spawns | `--test=basic` | shrine interaction advances; 2 enemies spawn |
| A7 | Chapter completion | `--test=basic` | gate completes chapter, completion recorded |
| A8 | Save integrity | `--test=basic` | autosave exists and is parseable |
| A9 | Haveli symbol puzzle | `--test=basic` (chapter 1) | overlay accepts order; Chudail spawns; chapter completes |
| A10 | Temple idol puzzle | `--test=temple` | altar → idols → trishul → chapter complete |
| A11 | School bell puzzle | `--test=school` | evidence → bells → basement → chapter complete |
| A12 | Combat | `--test=combat` | melee damages, enemy damages player, kill signal, boss bar updates |
| A13 | Save/load | `--test=combat` | slot data readable, mission step persisted |
| A14 | All chapters load | 9 × `--chapter` runs | no script/runtime errors |
| A15 | LAN lobby | two headless peers | host/join, 2 players, chat, session start, remote avatar |
| A16 | APK structure | `aapt2`, `apksigner` | package/ABI/signature/asset checks pass |
| A17 | AAB structure | zip/bundletool checks | bundle config + arm64 lib + signature |

## B. Visual QA (executed with software rendering)

| ID | Screen | Evidence |
|---|---|---|
| B1 | Main menu | `/tmp/menu5.png` (session artifact) |
| B2 | Chapter intro | `/tmp/game0.png` |
| B3 | Village gameplay | `/tmp/game7.png` |
| B4 | Settings modal | captured during QA |
| B5 | Pause/inventory/map | captured during QA |
| B6 | Haveli puzzle | automated + capture |
| B7 | Ending choice | automated reach |

## C. Not executable in this environment

| ID | Test | Blocker |
|---|---|---|
| C1 | Install/launch on physical Android | no device attached |
| C2 | Emulator test | `/dev/kvm` absent; software Android emulation not viable on 2 vCPU/3.8 GB |
| C3 | Touch latency/haptics on hardware | no device |
| C4 | Suspend/resume on Android | no device; code saves on `NOTIFICATION_APPLICATION_PAUSED/FOCUS_OUT` |
| C5 | Device FPS/battery/thermal | no device; presets/adaptive implemented but unmeasured |
| C6 | Human voice audition | no audio output device on host (dummy ALSA); structural checks only |

## D. Acceptance decision
- Offline gameplay, content, save, puzzles, bosses and UI are **accepted on desktop runtime**.
- Android packaging is **structurally accepted** (signed APK/AAB, correct ABI).
- Android runtime acceptance is **not met** because no device/emulator exists. This must be tested by the recipient with `adb install` and a short play session before store release.
