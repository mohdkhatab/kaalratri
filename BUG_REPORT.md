# BUG REPORT

## Fixed during development

| # | Severity | Bug | Root cause | Fix | Verification |
|---|---|---|---|---|---|
| 1 | Blocker | Project failed to start: autoload scripts would not compile | `var p := _slot_path(slot) + suffix` where `suffix` was Variant; similar inference errors | Explicit types on Variant-derived values | headless boot clean |
| 2 | Blocker | Main menu failed: `accept_event()` not found | Called Control API from Node3D | Use `get_viewport().set_input_as_handled()` | menu boot + screenshot |
| 3 | Blocker | Fonts crashed with "Cyclic font fallback" | Noto Sans ↔ Devanagari set each other as fallbacks | Only Latin fonts receive the Devanagari fallback | menu boot clean |
| 4 | High | HUD labels rendered vertically and pushed the menu off-screen | `UIKit.label` defaulted to word-wrap, so HBox labels had near-zero min width | Default autowrap off; opt-in wrapping for notes/subtitles | menu/game screenshots |
| 5 | High | Player character invisible; camera inside player's head | SpringArm3D hit length became 0 inside the player capsule and its axis orientation put the camera in front | Replaced SpringArm with direct camera placement + custom raycast against world geometry excluding the player RID | screenshots game6/game7 |
| 6 | High | Gate/haveli arch columns blocked the spawn lane | Arch width was laid out along the path (rot 0) instead of across it | Rotated village/haveli/tunnel arches 90° | screenshots game4+ |
| 7 | High | Melee attacks never hit enemies | `collision_layer = 3` sets world+player layers, not enemy layer 3 (bit 4) | Set enemy collision layer to 4 | automated combat test PASS |
| 8 | High | Mission collect steps never advanced | `_step_completed` remained true after a prior step; `_enter_step` did not reset it | Reset `_step_completed` at the start of every step | automated village test PASS |
| 9 | High | Runtime error on first reach step | `MissionManager` called missing `GameWorld.anchor_position` | Added method | headless error-free |
| 10 | Medium | Collection before objective activation could soft-lock a chapter | Pickups could be grabbed before the collect step | Mission counts existing inventory on step entry; NPC talk flags checked | village test |
| 11 | Medium | Story interactables could be consumed out of order | Free interactions at any time | Added `usable_when` gating to mission state; door physically blocked until solved | haveli test |
| 12 | Medium | Haveli door puzzle UI could not be used | World paused but overlay/panel process mode not always | Puzzle overlay/Pause/Settings/Inventory/Map set to `PROCESS_MODE_ALWAYS`; overlay closes/unpauses cleanly | haveli test PASS |
| 13 | Medium | Chudail teleport tween targeted nonexistent Node3D `modulate` | Node3D has no modulate | Animate rig scale and position instead | headless chapter 1 run clean |
| 14 | Medium | Footstep SFX generator crashed (broadcast shape mismatch) | thump shorter than noise bed | Length-safe mix | audio generation |
| 15 | Medium | Character script parse failure: `math.sin`/`math.cos` | GDScript has global `sin`/`cos`, no `math` namespace | Replaced | screenshot game6 |
| 16 | Medium | AAB Gradle build OOM / missing SDK 36, NDK 29 | Default `-Xmx4536m` on a 3.8 GB host; only SDK 35/NDK 27 installed | Installed SDK 36/Build-Tools 36/NDK 29; lowered Gradle heap to 1400 MB, disabled daemon/parallel, in-process Kotlin, 1 worker | see TEST_REPORT |
| 17 | Low | Objective panel touched stats panel | Fixed offsets | offset 158 px | screenshot |
| 18 | Low | Moon rendered as a grey disc | Unshaded material still fogged at 118 m | `disable_fog` + brighter emission; moved closer | screenshot pass |
| 19 | Low | Fireflies appeared as square tokens | Untextured billboard quads | Procedural radial alpha dot texture | screenshot pass |
| 20 | Low | Main-menu QUIT overlapped footer | Button theme content margins expanded rows | Compact menu-button stylebox overrides | screenshot menu5 |
| 21 | Low | Duplicate map button and cluster overlap on left-handed layout | Redundant bottom MAP + right-anchored placement | Removed duplicate; mirrored anchor math | code review |
| 22 | Medium | HUD objective text wrapped into a narrow vertical column and covered the vitals panel | `Label` had word-wrap enabled for a width-constrained HUD slot | Added `UIKit.wrapped()` (`RichTextLabel`, word-smart wrap); objective label converted and width pinned | screenshot QA |
| 23 | Medium | Settings notes overflowed the modal; scrollbars were invisible | Long notes used plain labels; no scrollbar styles | Notes use wrapped `RichTextLabel` with 660 px width; V/H scrollbar and LineEdit styles added; tab highlight fixed | settings screenshot |
| 24 | Low | Pause/inventory objective and item descriptions could clip | Same label wrapping problem | Converted to wrapped text with explicit widths | pause/inventory screenshots |
| 25 | Low | Save-slot text was truncated in the new-game modal | Format string had more fields than intended | Rebuilt the format string with subtitle, chapter, difficulty, date, minutes and secrets | new-game screenshot |
| 26 | Medium | Changing language from the pause screen could lose the current run | Settings reloaded the scene without saving | Save checkpoint before language change, then unpause and reload | code path reviewed; settings modal boot test |
| 27 | Low | Screen could sleep during a chapter | No keep-awake call | `DisplayServer.screen_set_keep_on(true)` in the world, off in the menu | not device-verified |
| 28 | Medium | Android back/pause could interrupt without a checkpoint | No notification handling for app pause/back | `NOTIFICATION_APPLICATION_PAUSED/FOCUS_OUT` autosaves; back opens pause | not device-verified |
| 29 | Medium | 3D SFX players could be added outside the scene tree or exhaust the pool | Reparenting was attempted inside `play_3d`; no global cap | 3D SFX are created under the current scene, grouped, capped at 24 voices, freed on `finished` | playtests + LAN run clean |
| 30 | Low | Terrain looked faceted with inverted lighting in some shots | Triangle normal used the wrong winding | Normal computed from `(v00, v11, v10)` | haveli screenshot before/after |
| 31 | Low | AAB and APK declared different target SDKs | AAB preset still had `target_sdk=35` | AAB preset set to 36; rebuilt and validated | bundletool manifest dump |
| 32 | Low | Ending cutscene could run its finish path twice | No completion guard | Added `_done` guard in `CutsceneOverlay._finish()` | ending test |
| 33 | Medium | Chapter select could resume at a stale position or mission step | Chapter selection reused the current profile's position/step | Clear position, chapter position, mission step/counts, health and battery when starting a selected chapter | chapter-select screenshot |
| 34 | Medium | Long settings notes were clipped at the bottom of the modal | Notes sat at the bottom of a 600 px panel inside a ScrollContainer, so the second line fell outside the visible viewport and the scrollbar was not obvious | Panel height increased to 640 px and notes reserve height per estimated wrapped line; verified on the Graphics tab in menu and in-game | `settings_menu_fix3.png`, `13_settings_ingame.png` |

## Open issues / known limitations

| # | Severity | Issue | Impact | Reason / mitigation |
|---|---|---|---|---|
| O1 | High | No physical Android device/emulator test | Runtime performance, touch feel, suspend/resume unverified | No `/dev/kvm`, no attached device in this environment. APK is verified structurally only. |
| O2 | High | Art is stylized procedural geometry, not photoreal AAA | Visual fidelity below the brief | No artist/sculpt pipeline available; procedural content kept stable and optimized |
| O3 | Medium | Hindi voice is espeak-ng TTS | Robotic delivery; no emotional acting | No voice actors/TTS API; setting can disable voice |
| O4 | Medium | LAN co-op only; no Nakama/PostgreSQL accounts/cloud/matchmaking | Online feature set partial | No Docker/Nakama/PostgreSQL available; no fake backend claimed |
| O5 | Medium | No baked lightmaps/occluders/LOD meshes | Higher GPU cost than a fully baked AAA mobile scene | Real-time lights + fog + visibility ranges used instead |
| O6 | Medium | Enemies/missions are not synchronized between LAN players | Co-op players share level/avatars, not quest state | Would require host-authoritative gameplay RPC layer |
| O7 | Low | AAB signing/config state depends on local keystore paths | Rebuild portability | Preset paths absolute; documented |
| O8 | Low | Some sfx voices may be loud/quiet on device | Mix needs device tuning | Could not audition on hardware; buses expose settings |
| O9 | Low | Adaptive resolution disabled in editor builds | Can't validate algorithm visually here | Explicitly skipped to keep QA screenshots deterministic |
| O10 | Low | Save data has no encryption/signature | Local tampering possible | Corruption protection (atomic + backup) implemented; anti-cheat out of scope |
| O11 | Low | `aapt2` warns that adaptive `themed_icon` points to a missing `mipmap-anydpi-v26` file | May affect themed launcher icons on some launchers | Launcher uses the supplied 192 px icon and adaptive foreground/background PNGs; manifest and signing are unaffected. Fix by adding a themed-icon XML in a future asset pass. |

## Test environment limitation statement
No Android phone was connected and the host lacks KVM, so **no claim is made that the APK was installed or launched on Android**. All gameplay claims refer to Godot 4.7.2 desktop runtime (headless and xvfb software rendering). See `TEST_REPORT.md` for exactly what was and was not executed.
