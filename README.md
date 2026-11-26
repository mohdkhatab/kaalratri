# KAALRATRI — THE CURSE OF INDIA

An original 3D Indian supernatural horror survival adventure for Android, built with **Godot 4.7.2** (Mobile renderer, GL Compatibility fallback).

You play **Arjun**, returning to the village of **Devrajpur**, where the dead do not stay buried and a **Rakt Chudail** has made the banyan tree her throne.

![Kaalratri](assets/ui/icon_512.png)

## What is in this repository

- Complete Godot project (GDScript, scene/resource system, signals, GLB skeletal animation state machines, NavigationAgent3D AI, ENet multiplayer API).
- 9 story chapters played entirely inside one huge haveli (mahal): foyer, aangan, grand hall, north gallery, hidden shrine, east/west wings, kitchen, library, nursery, mirror room, schoolroom, temple, conservatory and the service undercroft.
- Playable third-person controller with sprint, crouch, stamina, torch, melee combat, stealth, inventory, map, checkpoints and three save slots + autosave.
- Three puzzle types, three bosses/elite encounters, multiple endings, secrets.
- Real rigged 3D characters (CC0 Quaternius/KayKit GLB models with a shared animation library), CC0 Kenney interior/castle kits, CC0 PBR textures, an original synthesized horror score and 74 sound effects, plus Hindi TTS dialogue with English subtitles.
- Mobile HUD with virtual stick, touch camera and configurable buttons; desktop keyboard/mouse support for development.
- Android APK (arm64-v8a) and AAB export presets, signing key and build scripts.

## Requirements

- Godot **4.7.2 stable** (standard build, not the .NET build).
- JDK 17, Android SDK 36, Build Tools 36.0.0, NDK 29.0.14206865 for the Gradle AAB build.
- For the non-Gradle APK export: Godot Android export templates 4.7.2 and a keystore.

See `TECH_STACK.md` for exact versions and environment setup.

## Install the APK

**Download (phone-friendly):** [kaalratri-release.apk from GitHub Releases](https://github.com/mohdkhatab/kaalratri/releases/download/v1.0.0/kaalratri-release.apk) (105 MB, SHA-256 `4086a0732a7641270fa90ae5e67be7e7ef7bc6d11843d24dfa3cef41f7a01e2e`)

```bash
adb install -r build/kaalratri-release.apk
```

Or copy `build/kaalratri-release.apk` to the phone and allow installation from unknown sources.

- Source repo: https://github.com/mohdkhatab/kaalratri
- Package: `com.kaalratri.thecurse`
- Version: 1.0.0 (code 1)
- ABI: arm64-v8a
- Min SDK: 24 · Target SDK: 36
- Oriented landscape, immersive full-screen.

The APK is signed with the project release key in `build/release.keystore`.
**Rotate this key before publishing to Google Play.** Password and alias are in `TECH_STACK.md`.

## Controls

### Touch
- Left stick: move.
- Drag on the world (right side): look.
- HIT: melee (knife / trishul).
- USE: interact with the highlighted object/NPC.
- JUMP, DUCK, RUN (hold), LAMP (torch).
- MAP / BAG / II: map, inventory, pause.
- Buttons can be resized, mirrored for left-handed play, and camera sensitivity is adjustable in Settings.

### Desktop
| Action | Key |
|---|---|
| Move | WASD |
| Sprint | Shift (toggle) |
| Crouch | C |
| Jump | Space |
| Attack | Left Click |
| Interact | E |
| Torch | F |
| Inventory | I / Tab |
| Map | M |
| Pause | Esc |

## Run from source

```bash
godot --path . --editor        # open the project
godot --path .                 # run the game
godot --headless --path . --script res://tests/level_smoke.gd   # content validation
godot --headless --path . -- --chapter=0 --skipintro --test=basic --quit=60  # automated playthrough
```

### Build Android

```bash
export JAVA_HOME=/path/to/jdk-17
export ANDROID_HOME=/path/to/android-sdk
godot --headless --path . --install-android-build-template --export-release "Android AAB" build/kaalratri.aab
godot --headless --path . --export-release "Android" build/kaalratri-release.apk
```

## Tested on

- Godot 4.7.2 on Ubuntu 24.04 x86_64 (headless + X11 software OpenGL/Mesa).
- Automated content and gameplay tests: haveli level smoke (103 anchors, all chapter targets resolved), 52/52 playthrough checks, 9/9 chapter boots, 9-character rig preview (see `TEST_REPORT.md`).
- Two-peer LAN co-op test over ENet.
- APK signature, manifest, ABI and asset integrity verified with `aapt2`/`apksigner`; AAB validated with `bundletool` and `jarsigner`.

**Not tested on a physical Android device or emulator.** This build environment has no `/dev/kvm`, and no physical device is attached, so runtime performance on phones and app suspend/resume remain unverified. Do not treat the 30/45/60 FPS targets as measured device results. See `TEST_REPORT.md` and `PERFORMANCE_REPORT.md`.

## Known limitations

- The art direction is stylized low-poly horror built for mobile, not photoreal AAA. Characters are licensed CC0 rigged GLB models; the haveli is procedural architecture dressed with CC0 Kenney kits.
- Hindi dialogue uses open-source espeak-ng TTS, processed for atmosphere; it is not human voice acting.
- LAN co-op (host/join, chat, synchronized avatars, shared chapter) is implemented; account registration, matchmaking, cloud saves and leaderboards require a Nakama/PostgreSQL backend, which is not included. No fake online service is claimed.
- Baked lightmaps and authored occlusion culling are not present; the game uses real-time lights, fog, visibility ranges and adaptive 3D resolution.
- APK is large (≈83 MB release) because it embeds 1K PBR textures, music, SFX and voice.

## Project layout

```
assets/            fonts, textures, original audio, UI icons
scenes/            boot, game world, player, UI scenes
scripts/           autoloads, player, AI, world, missions, UI, networking, audio
resources/shaders/ vignette, mist
tests/             headless content + gameplay tests, icon generator
tools/             original audio generator
documentation/     design/technical reports
build/             APK/AAB/keystores
```

## Credits

Design, code, world building, characters, animation, music and sound: original work created for this project.
Typography: Cinzel, Noto Sans, Noto Sans Devanagari (SIL OFL 1.1).
Environment textures: ambientCG (CC0).
Engine: Godot 4.7.2 (MIT).
Hindi TTS: espeak-ng (GPLv3 tool; generated audio is original output).

See `ASSET_MANIFEST.md` and `documentation/THIRD_PARTY_LICENSES.md`.
