# DEVELOPMENT LOG

Times are UTC, 26 November 2026. This is a condensed build log from the actual session.

## 08:15 — Environment audit
- Ubuntu 24.04, 2 vCPU, 3.8 GiB RAM, 46 GB free.
- Android SDK 35 + NDK 27 + build-tools 35 preinstalled at `~/android-sdk`; **no Java, no Godot, no Blender, no adb device, no `/dev/kvm`**.
- Installed OpenJDK 17, Xvfb/Mesa, Blender 4.0.2, espeak-ng.

## 08:16 — Engine
- Downloaded **Godot 4.7.2 stable** (`ed1daf0bf`) and matching Android export templates (2.0 GB installed).

## 08:20–08:35 — Project skeleton
- Created modular project structure (`assets`, `scenes`, `scripts`, `resources`, `tests`, `documentation`).
- Autoloads: `GameState`, `SaveManager`, `AudioManager`, `Net`, `Dev` test harness.
- Save manager with atomic writes, `.bak` recovery, 3 slots + auto.
- UI kit: Cinzel + Noto Sans + Noto Sans Devanagari, gold/blood horror theme.
- Main menu diorama (banyan, haveli, temple, rain, mist, diyas, lightning).
- Retrieved CC0 PBR textures from ambientCG (10 asset sets; 2 IDs failed validation and were skipped).

## 08:35–08:50 — World & first playable
- Procedural terrain (FastNoiseLite + HeightMapShape3D).
- `EnvBuilder` modular kit: batched PBR geometry, collision, props, practical lights, anchors, generated NavigationMesh.
- Nine level layouts and all mission anchors.
- Headless level smoke test: all 9 build, 0 missing anchors; 27–126k triangles per level, 16–27 batched meshes.
- Player controller, third-person camera, torch, combat, stamina, interaction.
- HUD with touch stick/buttons, health/stamina/torch, objectives, subtitles.
- Fixed font fallback, autowrap, camera/spring-arm, gate rotation, enemy layers, mission step reset.
- Screenshot QA iterations on menu and village.

## 08:50–09:05 — Systems & content
- Enemy state machine + Chudail/Pishach/boss abilities.
- Data-driven missions with checkpoints, on-complete actions, boss spawns.
- 3 puzzles: haveli symbols, temple idols, school bells.
- Inventory, map, pause, settings, death/retry, cutscenes, ending choice/screen.
- Automated playtests: village, haveli, temple, school, combat — all passing.
- Fixed 10+ runtime bugs documented in `BUG_REPORT.md`.

## 09:05–09:15 — Android pipeline
- Debug keystore, release keystore, export presets for APK and AAB.
- Enabled ETC2/ASTC, built an initial **debug APK** (76 MB) and verified signing + arm64 native lib.
- Installed Android SDK 36 / Build Tools 36 / NDK 29 for Godot 4.7's Gradle template.

## 09:15–09:35 — Original audio
- Wrote `tools/audio_gen.py`: 9 original music loops (menu, explore, haunt, chase, boss, mystic, tension, emotional, ending), 74 SFX, procedural reverb/plucks/bells/drums.
- Generated 52 Hindi cutscene TTS lines and 3 NPC barks with espeak-ng.
- Integrated 5 audio buses, loop handling, 3D SFX, heartbeat, score crossfades.

## 09:35–09:45 — Visual polish & APK
- Improved character rig (kurta/dhoti/sash, hair, face, shoulder cloth, knife/trishul).
- Village detail: awnings, market stall, poles, laundry, drum, more trees, blood, extra lights.
- Haveli chandelier/furniture, temple ritual clutter, ghat bones, school playground, shrine stones, finale bones.
- Moon/stars, firefly sprites, character fill light.
- Built signed **release APK** (83 MB) with release keystore; verified with apksigner/aapt2.

## 09:45–10:00 — Docs, co-op, AAB
- LAN lobby (host/join/chat/ready) and synchronized avatar layer over ENet.
- Wrote README, TECH_STACK, ASSET_MANIFEST, GDD, FEATURE_STATUS, BUG_REPORT, this log.
- Rebuilding the AAB with constrained Gradle settings; final verification recorded in `TEST_REPORT.md`.

## 11:10–13:10 — Haveli redesign: real 3D characters, one giant haveli
- Downloaded legal CC0 assets: Quaternius KayKit characters/enemies/UAL1 animations via the Dallolz/moorfall-assets GitHub mirror (Quaternius Drive was quota-blocked); Kenney furniture-kit + castle-kit (CC0); merged body+outfit+hair per hero in Blender 4.0.2 (`tools/merge_character.py`) into `assets/models/characters/*.glb`.
- `CharacterRig` now instantiates GLBs, retargets the shared 43-clip UAL library on the 65-bone skeleton, attaches the trishul to the `hand_r` bone, runs a locomotion/attack/hit/death clip state machine, and tints/scales the CC0 monsters (ghost→shadow/spirit, orc→pishach, skeleton→guardian); procedural fallback kept. Rig preview: 9/9 rigs OK.
- Rebuilt the whole game as ONE 66×46 m single-floor mahal (`levels.gd::_mahal`): foyer, aangan, grand hall, north gallery, hidden shrine, east/west wings, kitchen, library, nursery, mirror room, schoolroom, Kali temple, glass conservatory, dark undercroft (the old "tunnels"/"basement"); 103 anchors, ~152k tris, 1,452 nav polys. Interior environment profile: no sun/sky/rain, warm fog, dust motes, ~20 omni lights.
- Rewrote all 9 chapters in `chapter_defs.gd` to `level="mahal"` with unique indoor spawn anchors and haveli-only story text.
- Camera is now a centered full-body third-person view (offset z 4.6, pivot 1.20, FOV 58) so the whole character is visible.
- Visual QA loops under Xvfb: sealed the temple/conservatory ceiling seam, fixed tinted-texture materials, removed the blocking gate mesh, retuned enemy scale/tint/aura, moved late-wave enemies into the undercroft, lit the temple.
- Re-ran the full suite on the redesign: mahal smoke PASS (all anchors resolved), 6/6 playtest suites PASS (52 checks), 9/9 chapter boots zero script errors, rig preview 9/9, LAN co-op PASS (earlier run).
- Rebuilt signed APK + AAB and re-verified with aapt2/apksigner/bundletool/jarsigner; refreshed the public download link (see README).

## Open engineering work
- Physical-device verification (blocked by environment: no device, no `/dev/kvm`).
- Human Hindi VO; Nakama/PostgreSQL backend for accounts/cloud/matchmaking.
- Baked lightmaps, occluders, LOD meshes; on-device profiling and adaptive tuning.

## 10:25–11:05 — Final QA, UI fix and signed artifacts
- Re-ran the full headless suite on the final source: 9/9 levels, 6/6 playthrough suites (52 checks), 9/9 chapter boots with zero script errors, two-peer LAN test.
- Captured 13 final screenshots under Xvfb/Mesa at 1280×720; reviewed menu, new game, chapters, settings, pause, inventory, map, village, haveli, temple, combat and finale.
- Fixed settings-note clipping found in visual QA: panel height 600→640 px, notes reserve height per wrapped line; verified in menu and in-game.
- Rebuilt signed release APK (SHA-256 `a23b64de…47147c`, target SDK 36) and AAB (SHA-256 `43ddefc0…5ce7b7`), validated with `aapt2`, `apksigner`, `bundletool` and `jarsigner`.
- Served the APK through a temporary Cloudflare quick tunnel for download testing.
