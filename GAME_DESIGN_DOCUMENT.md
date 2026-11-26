# GAME DESIGN DOCUMENT — KAALRATRI: THE CURSE OF INDIA

## 1. Vision
A single-player, third-person Indian supernatural horror adventure designed for landscape Android phones. The player explores the great haveli of the fictional village **Devrajpur** — every chapter plays inside the one huge mahal — uncovers the truth about the Rakt Chudail and the cursed banyan, and chooses how the night ends.

Pillars:
1. **Dread over jump scares.** Slow fog, practical lights, sound design and a stalking Chudail.
2. **Place as story.** Every chapter is a distinct location with its own silhouette, weather and sounds.
3. **Playable on a phone.** Touch-first controls, readable HUD, checkpoints, short traversal distances, scalable quality.
4. **Original Indian folklore.** Hindi/English dialogue, Devanagari typography, diyas, havelis, temples, ghats and village ritual.

## 2. Audience / rating
- 16+ horror, supernatural violence, blood, flashing lightning.
- Sessions: 8–12 minute chapters, 90–150 minute total story depending on exploration.

## 3. World: Devrajpur
| # | Location | Chapter | Character |
|---|---|---|---|
| 1 | The Haveli Gate | I | Foyer and aangan of the great haveli; diyas, the well, Meera. |
| 2 | Haveli of Whispers | II | Grand hall, sealed door, diary pages, mirrors, the Chudail's first waking. |
| 3 | Temple of Kali | III | The temple inside the haveli; offerings, idols, guardians, the trishul. |
| 4 | The Glass Forest | IV | The overgrown conservatory; forest spirits, kalmegh herbs, Baba's camp. |
| 5 | The Cremation Chamber | V | The undercroft pyre room; bones, fire, the Pishach Alpha. |
| 6 | The Haunted Schoolroom | VI | Classroom seven; evidence, bells, the stairwell down. |
| 7 | The Service Tunnels | VII | The dark undercroft corridors; valves, floodgate, hidden chamber. |
| 8 | The Hidden Shrine | VIII | North gallery and the secret shrine; relics, the Rakt Chudail. |
| 9 | The Cursed Banyan | IX (finale) | The banyan in the aangan; blood anchors, final choice, three endings. |

Each location is built from a modular kit with original batching, collision, runtime navigation, practical lights, environmental particles and a chapter-specific soundscape. Level streaming is at chapter granularity; sub-level props use visibility ranges and a 160 m camera far plane.

## 4. Characters
- **Arjun** — player. Returning son, carries his grandfather's knife; earns the Trishul of Kali in Chapter III.
- **Meera** — survivor who knows more than she reveals; her name is in the well.
- **Baba Rudranath** — ascetic guide; explains the curse and the relics.
- **Inspector Vikram** — investigator looking for his daughter.
- **Rakt Chudail** — the antagonist; a wronged woman bound to the banyan, appears at the haveli, tunnels, shrine and finale.
- Enemies: Chudail, Pishach, Pishach Alpha, Shadow, Forest Spirit, Haunted Villager, Haunted Child, Temple Guardian.
- Bosses: **Pishach Alpha** (Chapter V), **Rakt Chudail** (Chapters VIII and IX, two-phase).

## 5. Core loop
1. Enter a chapter and receive an objective.
2. Explore, read/listen, collect ritual items.
3. Solve the location's interaction puzzle.
4. Survive enemy escalation or a boss encounter.
5. Reach the exit / complete the chapter.
6. Checkpoint saves automatically; continue to the next chapter.

## 6. Chapter structure
### I — The Road to Devrajpur
Objectives: talk to Meera at the well → gather 3 oil lamps → light the crossroad shrine → escape to the gate while two haunted villagers wake.

### II — The Haveli of Whispers
Objectives: find 3 diary pages → open the four-symbol seal (order: Rakt, Tri, Shool, Kali) → descend to the courtyard well → escape as the Chudail wakes and hunts.

### III — The Temple of Kali
Objectives: find 3 offerings → place them on the altar → rotate Kali/Shiva/Ganesh idols to face the flame (South, East, West) → take the Trishul. Temple Guardians animate.

### IV — The Dense Forest
Objectives: find Baba's camp → gather 5 kalmegh herbs → survive a 40-second Pishach hunt → reach the banyan clearing.

### V — The Cremation Ground
Objectives: collect 3 charnel bones → stack the pyre (3 interactions) → light it → destroy the Pishach Alpha. Fire and light are safety; the boss slams and enrages.

### VI — The Haunted School
Objectives: recover 3 pieces of evidence → ring four bells in the register's order (III, I, IV, II) → enter the basement. Haunted children patrol the classrooms.

### VII — Tunnels Beneath Devrajpur
Objectives: find the valve wheel → turn 3 pressure valves → open the floodgate → reach the hidden chamber → escape the flooding tunnel. Chudail teleports through the dark.

### VIII — The Mountain Shrine
Objectives: climb three waypoints → place 4 relics → survive the Rakt Chudail's first full manifestation.

### IX — The Cursed Banyan
Objectives: reach the banyan → smash 3 blood anchors → destroy the Rakt Chudail → choose the ending.

## 7. Endings
| Ending | Trigger | Tone |
|---|---|---|
| **The Sacrifice** | Always available | Arjun binds the curse to his own name; the village sees morning without him. |
| **The Severance** | Requires **6 of 8** hidden secrets + the Trishul | The banyan is cut; the village is free but empty. |
| **The New Rakt Chudail** | Always available | Arjun accepts Meera's hand; Devrajpur gains a new guardian. |

Secrets (one per chapter, hidden near landmarks): Meera's Locket, Haveli Seal, Eye of Kali, Bone Flute, Vikram's Badge, Class VII Notebook, Tunnel Map, Broken Trishul Tip. Secrets persist in the save and are shown in the inventory.

## 8. Player mechanics
- **Movement:** walk 3.3 m/s, sprint 6.0 m/s, crouch 1.55 m/s; gravity 18 m/s²; jump 6.2 m/s.
- **Stamina:** 100; sprint drains 17/s, regenerates 8/s (11/s crouched).
- **Health:** 100; melee damage scales by difficulty; 1.05 s invulnerability after a hit.
- **Torch:** 22 m spot, 0.75%/s battery drain, 50% per battery item; flashlight is a real shadow-casting SpotLight3D on High/Ultra.
- **Combat:** knife 24 damage / 0.52 s; Trishul 42 damage / 0.68 s. Attacks cost 9 stamina, emit noise and can be heard by AI.
- **Stealth:** crouch reduces enemy vision range by 38% and movement noise radius from 7 m to 2.2 m; sprinting noise is 14 m.
- **Noise:** footsteps/attacks emit global noise events; enemies investigate or chase.
- **Interaction:** nearest active story object/NPC within 3 m; objectives gate interactables so sequence-breaking cannot brick progress.
- **Inventory:** story items, consumables (bandage +40 HP, battery +50% torch), secrets.
- **Map:** live top-down drawing from the level's actual obstacle rectangles, objective markers, player facing and explored trail.
- **Save:** 3 slots + autosave; atomic write, `.bak` fallback, mission step + counts + inventory + position + health + torch + secrets + endings.
- **Difficulty:** Story (player damage ×0.55, enemy damage ×0.6, slower/short-sighted enemies), Survival (1.0), Nightmare (player ×1.8, enemy ×1.7, faster/keener enemies).

## 9. Horror AI
Base state machine: **PATROL → INVESTIGATE → CHASE → ATTACK → SEARCH → RETREAT → DEAD**, with IDLE breaks.
- Vision: 110° cone, 17–28 m by type, line-of-sight raycast, crouch reduction.
- Hearing: noise events (radius-based) trigger investigation.
- NavigationAgent3D pathing on a generated NavigationMesh, direct steering fallback before the nav map syncs.
- Attacks use telegraph anim + wind-up + range check; bosses have AoE slams and phase transitions.

Special abilities:
- **Chudail / Rakt Chudail:** teleport behind the player during chases, vanish/reappear, scream alerts, blood-bolt projectiles (Rakt Chudail), summons Shadows at 66% and 33% health, increasing speed/attack rate.
- **Pishach:** retreats at 25% health, then re-engages.
- **Shadow:** short-range dash to close distance.
- **Pishach Alpha:** ground slam below 6 m, enrages at half health.

## 10. Puzzles
1. **Haveli Seal** — four Devanagari symbols in the order Rakt → Tri → Shool → Kali; wrong entry resets and plays a failure sting.
2. **Temple Idols** — rotate three idols with repeated interactions; target directions South / East / West; solved via the world state controller.
3. **School Bells** — ring four bells in the register order III · I · IV · II; wrong bell resets the sequence with a clash.

## 11. Presentation
- Cinematic letterboxed dialogue with Hindi (Devanagari) and English subtitles, speaker names, title cards and skip.
- Main-menu diorama: banyan, haveli and temple silhouettes, rain, mist, diyas, fireflies, heat lightning.
- HUD: gold/blood palette, Cinzel display type, Noto Sans/Devanagari body; health/stamina/torch, objectives, prompt, subtitles, boss bar, damage vignette, low-health pulse.
- Weather: clear, fog, rain, storm, underground; lightning + thunder events; day/night cycle for village/forest.
- Audio: original 9-track score, 74 SFX, 52 Hindi TTS lines, 4 mix buses, spatial 3D SFX, heartbeat tied to danger/health.

## 12. Technical design
- Procedural level kit (`EnvBuilder`) batches static geometry per material, builds collision, registers navigation obstacles and emits a NavigationMesh (`NavigationMesh.add_polygon`) without a runtime bake.
- Terrain: FastNoiseLite heightfield, ArrayMesh + HeightMapShape3D collision; flatten zones keep buildings, puzzles and boss arenas readable.
- Mission data is fully data-driven (`ChapterDefs`) and executed by `MissionManager` with checkpoint saves after every step, including inventory pre-counting to prevent soft locks.
- Android: mobile renderer, ETC2/ASTC, ARM64, adaptive 3D resolution, quality presets, no Forward+ dependency.
- LAN co-op: ENet host/join, chat, synchronized player avatars, shared starting chapter. Story state remains local per player.

## 13. Content matrix
| System | Chapters |
|---|---|
| Collect | I, II, III, IV, V, VI, VII, VIII |
| Talk | I, IV, V, VI |
| Interact chain | I, II, III, IV, V, VI, VII, VIII, IX |
| Puzzle | II, III, VI |
| Survival timer | IV |
| Boss | V, VIII, IX |
| Choice/ending | IX |

## 14. Future work
- Human Hindi voice cast and performance capture.
- Blender-sculpted, rigged GLB characters with Mixamo/AnimationTree locomotion blends.
- Baked lightmaps/occluders and Vulkan device profiling.
- Nakama + PostgreSQL accounts, cloud saves, leaderboards, matchmaking.
- Additional side quests and difficulty modifiers.
