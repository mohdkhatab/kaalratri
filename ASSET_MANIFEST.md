# ASSET MANIFEST

All shipped content is original, procedurally generated, or CC0/OFL licensed. No copyrighted samples, models, music or fonts are included.

## Fonts
| Asset | Source | License | Attribution | Location | Status |
|---|---|---|---|---|---|
| Cinzel variable | Google Fonts (`ofl/cinzel`) | SIL Open Font License 1.1 | The Cinzel Project Authors | `assets/fonts/Cinzel.ttf` | Integrated |
| Noto Sans variable | Google Fonts (`ofl/notosans`) | SIL OFL 1.1 | The Noto Project Authors | `assets/fonts/NotoSans.ttf` | Integrated |
| Noto Sans Devanagari variable | Google Fonts (`ofl/notosansdevanagari`) | SIL OFL 1.1 | The Noto Project Authors | `assets/fonts/NotoSansDevanagari.ttf` | Integrated |
| OFL license text | Google Fonts | SIL OFL 1.1 | — | `assets/fonts/OFL.txt` | Included |

## PBR environment textures
Source: **ambientCG** · License: **CC0 1.0 Universal** · downloaded 2026-11-26.

| Asset ID | Intended use | Maps shipped | Status |
|---|---|---|---|
| `Ground037` | village dirt, grass base | Color, NormalGL, Roughness, AO | Integrated |
| `Ground054` | mud, cremation ground, finale ground | Color, NormalGL, Roughness, AO | Integrated |
| `Bricks023` | village brick, haveli walls, roof tiles | Color, NormalGL, Roughness, AO | Integrated |
| `Concrete034` | school, concrete, tunnel ceilings | Color, NormalGL, Roughness | Integrated |
| `Fabric030` | cloth, banners, tents, sari accents | Color, NormalGL, Roughness, AO | Integrated |
| `PavingStones070` | temple floors, pathways, courtyards | Color, NormalGL, Roughness, AO | Integrated |
| `Plaster001` | haveli/village plaster | Color, NormalGL, Roughness | Integrated |
| `Wood066` | doors, carts, fences, furniture | Color, NormalGL, Roughness | Integrated |
| `Rock030` | forest boulders, shrine cliffs | Color, NormalGL, Roughness, AO | Integrated |
| `Bark012` | tree trunks, banyan roots | Color, NormalGL, Roughness, AO | Integrated |

Downloaded but not used (source ZIP failed validation and was discarded): `RoofingTiles020`, `Metal046`. Roofs use tinted `Bricks023`; metal uses tuned flat PBR materials.

## 3D content
All 3D models are CC0. No copyrighted or paywalled assets are shipped.

### Rigged characters (heroes)
Source: **Quaternius "KayKit" / Ultimate Animated Character pack**, mirrored on GitHub as **Dallolz/moorfall-assets** (CC0 1.0). Quaternius's own Google Drive link was quota-blocked at download time, so the GitHub mirror of the same CC0 files was used. Downloaded 2026-11-26.

| File(s) | Use | Status |
|---|---|---|
| `characters/Superhero_Male.glb`, `characters/Superhero_Female.glb` | base 65-bone rigged bodies | merged into hero GLBs |
| `outfits/Male_Peasant.glb`, `outfits/Female_Peasant.glb`, `outfits/Male_Ranger.glb` | Arjun/Baba/Villager, Meera/Chudail, Vikram outfits | merged into hero GLBs |
| `hair/Hair_SimpleParted.glb`, `Hair_Long.glb`, `Hair_Beard.glb` | per-character hair | merged into hero GLBs |
| `animations/UAL1.glb` | shared 43-clip animation library (Idle, Walk, Jog, Sprint, Crouch, Punch, Sword_Attack, Death01, ...) retargeted onto every hero at runtime | `assets/models/anim/UAL1.glb` |
| Merged per-character GLBs (Blender 4.0.2 join of body+outfit+hair, exported without animation) | Arjun, Meera, Baba Rudranath, Inspector Vikram, Chudail/Rakt Chudail, Villager | `assets/models/characters/*.glb` |

Hero GLB merge done with Blender 4.0.2 (`tools/merge_character.py`); textures re-exported as PNG next to each GLB.

### Enemies / monsters
Same CC0 pack (Dallolz/moorfall-assets):

| File | Maps to | Status |
|---|---|---|
| `enemies/Ghost.glb` | shadow, forest spirit (tinted) | `assets/models/enemies/ghost.glb` |
| `enemies/Demon.glb` | unused spare (kept out of the build) | — |
| `enemies/Orc.glb` | pishach, pishach alpha (tinted dark) | `assets/models/enemies/orc.glb` |
| `enemies/Skeleton_Warrior.glb` | temple guardian | `assets/models/enemies/skeleton_warrior.glb` |
| `enemies/Skeleton_Mage.glb` | spare mage variant | `assets/models/enemies/skeleton_mage.glb` |

### Haveli architecture & props
Source: **Kenney** asset kits, CC0 1.0, downloaded 2026-11-26 from kenney.nl.

| Kit | Files used | Use |
|---|---|---|
| `furniture-kit` | chairs, tables, benches, bookcases, beds, desks, plants, rugs, lamps, stools | all interior furnishing (`assets/models/haveli/furniture/`) |
| `castle-kit` | arches, pillars, banners, metal gate, flags, tower pieces | doorways, gate, banners, shrine dressing (`assets/models/haveli/castle/`) |

Walls, floors, ceilings, stairs, idols, wells, chandeliers, diyas and the banyan remain original procedural geometry (`scripts/world/env_builder.gd`, `scripts/world/levels.gd`), textured with the ambientCG sets above.

### Item tokens, weapons
Trishul/weapon visuals and pickup tokens: original procedural meshes (`scripts/world/`), original work.

## Audio
| Asset group | Source | License | Status |
|---|---|---|---|
| Music: menu, explore, haunt, chase, boss, mystic, tension, emotional, ending | Synthesized by `tools/audio_gen.py` (NumPy additive/subtractive synthesis, FFT reverb, Karplus-Strong plucks) | Original work | Integrated, 9 OGG loops (~7.1 MB) |
| 74 SFX: footsteps by surface, torch, heartbeat, thunder, rain/wind/drip/fire loops, whispers, Chudail laugh, bells, creaks, combat, UI, stingers | Synthesized by `tools/audio_gen.py` | Original work | Integrated (~13 MB WAV) |
| Hindi cutscene dialogue (52 unique lines) and 3 NPC barks | Generated with espeak-ng Hindi TTS, then filtered/normalized; filenames are hashes of the Hindi text | Original generated audio; espeak-ng is GPLv3 tooling, output is not a derivative of its source code | Integrated |
| Music/sfx track names and playback logic | `scripts/audio/audio_manager.gd` | Original | Integrated |

## UI / 2D
| Asset | Source | License | Status |
|---|---|---|---|
| App icon, adaptive icon layers | Original SVG (`icon.svg`) rendered to PNGs | Original work | Integrated |
| Vignette, mist, film-grain shaders | Original GLSL (`resources/shaders/`) | Original work | Integrated |
| Menu/UI artwork | Built at runtime from themed controls, gradients and typography | Original work | Integrated |

## Engine and tooling
| Component | License | Notes |
|---|---|---|
| Godot Engine 4.7.2 + export templates | MIT | Not distributed as source; standard engine runtime included in APK |
| Noto/Cinzel fonts | OFL 1.1 | Redistributed inside the game |
| ambientCG textures | CC0 | No attribution required; recorded here for provenance |
| espeak-ng | GPLv3 | Build-time tool only; not shipped |
| NumPy/Python/FFmpeg | BSD/GPL/LGPL | Build-time tools only |

## Attribution summary for in-game Credits
Typography: Cinzel, Noto Sans, Noto Sans Devanagari (OFL). Environment textures: ambientCG (CC0). Characters/enemies: Quaternius KayKit via Dallolz/moorfall-assets (CC0). Furniture/castle: Kenney (CC0). Engine: Godot 4.7.2 (MIT). Music/SFX/voice: original generated.
