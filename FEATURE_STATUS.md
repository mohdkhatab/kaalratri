# FEATURE STATUS

Status legend: **DONE** = implemented and verified by automated test and/or visual QA; **PARTIAL** = works but with a documented limitation; **NOT DONE** = absent, with reason.

| Area | Requirement | Status | Notes |
|---|---|---|---|
| Engine | Godot 4.7.2 stable | DONE | 4.7.2.stable.official.ed1daf0bf |
| Rendering | Mobile renderer primary | DONE | project.godot; GL Compatibility fallback configured |
| Rendering | Forward+ never primary on Android | DONE | rendering_method=mobile |
| Programming | GDScript, scenes, resources, signals | DONE | typed GDScript, .tscn scenes, data dictionaries |
| Programming | AnimationTree | PARTIAL | Real skeletal AnimationPlayer clips driven by a scripted state machine (locomotion/attack/hit/death); no AnimationTreeStateMachine node |
| Programming | NavigationAgent3D | DONE | enemies use NavigationAgent3D on generated navmesh |
| Programming | Multiplayer API | PARTIAL | ENet LAN lobby/chat/avatar sync implemented; no authoritative backend |
| 3D content | Blender-authored models | DONE | Blender 4.0.2 used to merge CC0 Quaternius/KayKit bodies, outfits and hair into per-character GLBs (`assets/models/characters/`) |
| 3D content | Mixamo animations | NOT DONE | not used; CC0 Quaternius Universal Animation Library (`UAL1.glb`, 43 clips) drives hero rigs, enemy GLBs carry their own clips |
| 3D content | GLB/glTF pipeline | DONE | `CharacterRig` instantiates GLB scenes, retargets the shared UAL library, attaches weapons to `hand_r` bone |
| 3D content | PBR materials, normal/roughness/AO | DONE | ambientCG CC0 textures + flat PBR fallbacks |
| Graphics | LOW/MEDIUM/HIGH/ULTRA presets | DONE | shadows/fog/glow/particles/render scale |
| Graphics | Fog, rain, thunder, wind, day/night | DONE | EnvironmentRig + audio ambience |
| Graphics | Baked lighting | NOT DONE | real-time only |
| Graphics | LOD / occlusion culling | PARTIAL | visibility ranges/distance culling; no authored LOD meshes or OccluderInstance3D |
| Graphics | KTX2 | NOT DONE | ETC2/ASTC import enabled instead |
| Graphics | Dynamic resolution | DONE | adaptive scaling_3d_scale (disabled in editor) |
| World | 1 large haveli (all story inside) | DONE | `mahal`: foyer, aangan, grand hall, gallery, hidden shrine, wings, kitchen, library, nursery, mirror room, schoolroom, temple, conservatory, undercroft; 103 anchors, ~152k tris |
| World | Collision/navigation/lighting/audio/triggers | DONE | per-level validation test |
| World | Level streaming | PARTIAL | chapter-level load/unload; no intra-level streaming |
| Characters | 5 named characters + 8 enemy types | DONE | CC0 rigged GLB heroes + GLB monsters (ghost, demon, orc, skeletons) |
| Characters | Models, rigging, textures, materials, animations, sound, collision, AI | DONE | real 65-bone skeletons, skeletal clip state machine, bone-attached weapons, per-type tints/auras; procedural fallback kept for missing assets |
| Story | ≥8 chapters | DONE | 9 chapters (8 + finale) |
| Story | Quests, cutscenes, Hindi/English, multiple endings | DONE | intro/outro cutscenes, 3 endings |
| Story | Side quests | PARTIAL | collectible secrets act as optional objectives; no separate side-quest log |
| Player | Third-person movement, camera, sprint, jump, crouch, stealth, stamina, health, flashlight | DONE | verified movement + combat test |
| Player | Inventory, weapons, melee, interaction, collect, puzzles, quests, map, save/load | DONE | inventory/map/pause are real screens |
| Mobile | Virtual joystick, camera swipe, all actions, configurable | DONE | sensitivity, left-hand layout, button scale |
| AI | Patrol/investigate/chase/attack/search/retreat, vision/hearing | DONE | state machine verified |
| AI | Chudail teleport/vanish/fog/attacks; bosses weaknesses | PARTIAL | teleport, vanish, scream, projectiles, summons, phases; no fog-volume manipulation |
| Audio | Original music/ambience/SFX, spatial audio, buses | DONE | 9 tracks, 74 SFX, 5 buses |
| Audio | Hindi voice acting + English subtitles | PARTIAL | espeak-ng Hindi TTS, not human actors |
| UI | Main menu, HUD, real buttons, settings | DONE | New/Continue/Chapters/Multiplayer/Settings/Credits/Quit |
| UI | All buttons perform real actions | DONE | verified through playtests/manual QA |
| Online | Nakama/PostgreSQL accounts, matchmaking, cloud saves, leaderboards | NOT DONE | no Docker/Nakama/PostgreSQL backend available; no fake service |
| Online | LAN host/join/chat/avatars | PARTIAL | real ENet; story progress local per player |
| Save | Local, multiple slots, checkpoints, position/inventory/progress/settings | DONE | 3 slots + autosave; atomic + backup |
| Android | ARM64 APK | DONE | release APK signed, aapt2/apksigner verified |
| Android | AAB | DONE | Gradle release bundle; `bundletool validate` + `jarsigner` verified; target SDK 36 |
| Android | Real device/emulator test | NOT DONE | no `/dev/kvm` and no device attached; explicitly not claimed |
| Testing | Headless content + gameplay tests | DONE | custom harness; all suites pass |
| Testing | GUT | NOT DONE | replaced by a lightweight custom test runner (no GUT dependency) |
| Optimization | Object pooling, LOD, culling, compressed textures, optimized AI intervals | PARTIAL | batching, visibility ranges, ETC2/ASTC, 0.22 s AI perception; no explicit pools/LOD meshes |
| Performance | 30/45/60 FPS targets | UNVERIFIED | cannot be measured on device here; software-render results are not representative |
| Docs | README, tech stack, manifest, GDD, test/bug/perf/status/log | DONE | this repo |

## Deliverables checklist
- [x] Complete Godot project source
- [x] Integrated assets (CC0 GLB characters/kits + CC0 textures + original audio)
- [x] Original characters and environments
- [x] 9-chapter story mode with endings
- [x] Working missions with checkpoints
- [x] Horror AI with special abilities
- [x] Mobile touch controls
- [x] Music, SFX, Hindi TTS
- [x] Save system
- [x] Main menu + settings + inventory + map + pause
- [x] Signed release APK
- [x] Signed release AAB
- [x] Installation instructions
- [x] Test/performance/asset documentation
- [ ] Physical Android device installation and launch verification (blocked: no device/emulator KVM)
