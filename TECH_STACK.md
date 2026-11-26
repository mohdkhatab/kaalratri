# TECH STACK

## Engine
| Component | Version | Notes |
|---|---|---|
| Godot Engine | 4.7.2 stable (official `ed1daf0bf`) | Linux x86_64 editor binary at `/home/ubuntu/tools/Godot_v4.7.2-stable_linux.x86_64` |
| Renderer | **Mobile** (`rendering_method="mobile"`) | Vulkan on Android; GL Compatibility fallback configured for web/older devices |
| Language | GDScript | Typed GDScript 2.0, no C# |
| Physics | Godot 3D physics | HeightMapShape3D terrain, capsule characters, static box/cylinder props |
| Navigation | NavigationRegion3D + NavigationMesh generated from level occupancy, NavigationAgent3D | Runtime-generated to match procedural layouts |
| Audio | Godot audio buses (Master/Music/SFX/Voice/Environment), AudioStreamPlayer(3D) | OGG music, WAV SFX/voice |
| Multiplayer | Godot Multiplayer API over ENet | LAN host/join, chat, avatar sync; see limitations |

## Android toolchain
| Component | Version |
|---|---|
| JDK | OpenJDK 17.0.21.1 (`/home/ubuntu/tools/jdk-17.0.21.1+2`) |
| Android SDK Platform | android-36 (compileSdk 36) |
| Android Build Tools | 36.0.0 |
| Android NDK | 29.0.14206865 |
| Gradle | 8.9 (bundled wrapper/download) |
| Godot Android Export Templates | 4.7.2 stable (installed in `~/.local/share/godot/export_templates/4.7.2.stable`) |
| Min SDK | 24 |
| Target SDK | 36 |
| Architectures | arm64-v8a only |
| Texture import | ETC2/ASTC enabled (`rendering/textures/vram_compression/import_etc2_astc=true`) |

## Content tools
| Tool | Version | Usage |
|---|---|---|
| Blender | 4.0.2 | Installed/evaluated; final shipped characters/environments are procedural Godot meshes, no Blender GLBs in this build |
| FFmpeg | system (Ubuntu 24.04) | WAV → OGG (libvorbis), audio inspection |
| Python 3 + NumPy | 3.12 / 1.26.4 | `tools/audio_gen.py` synthesis and TTS/audio packaging |
| espeak-ng | Ubuntu package | Hindi TTS dialogue, processed with filters |
| aapt2 / apksigner | 36.0.0 | APK/manifest/signature verification |

## Keystores
- Debug: `build/debug.keystore` · alias `androiddebugkey` · store/key password `android`
- Release: `build/release.keystore` · alias `kaalratri` · store/key password `Kaalratri2026!` · CN=Kaalratri Studio
- **Demo key only. Generate a new release key and keep it private before publishing.**

## Render / performance configuration
- 3D viewport resolution scale controlled by `Viewport.scaling_3d_scale`; `GameState.apply_all_settings()` applies it.
- Presets: LOW, MEDIUM, HIGH, ULTRA. They change shadow enablement/distance, fog density, glow, particle counts, render scale and audio-independent visuals.
- Adaptive quality lowers/raises `scaling_3d_scale` between 0.55 and the user target based on measured FPS (disabled in editor builds).
- Visibility ranges cap most static props at 130 m; terrain/navigation sized per level (100–150 m).
- Every level batches static geometry by material into one MeshInstance per material (typically 9–27 draw batches per level).

## Build commands actually used
```bash
# Import assets and refresh global class cache
godot --headless --path . --import

# Content + gameplay tests
godot --headless --path . --script res://tests/level_smoke.gd
godot --headless --path . -- --chapter=0 --skipintro --test=basic --quit=60
godot --headless --path . -- --chapter=1 --skipintro --test=basic --quit=60
godot --headless --path . -- --chapter=2 --skipintro --test=temple --quit=60
godot --headless --path . -- --chapter=3 --skipintro --test=combat --quit=60
godot --headless --path . -- --chapter=5 --skipintro --test=school --quit=60

# Release APK (non-Gradle)
ANDROID_HOME=/home/ubuntu/android-sdk \
JAVA_HOME=/home/ubuntu/tools/jdk-17.0.21.1+2 \
godot --headless --path . --export-release "Android" build/kaalratri-release.apk

# Release AAB (Gradle)
ANDROID_HOME=/home/ubuntu/android-sdk \
JAVA_HOME=/home/ubuntu/tools/jdk-17.0.21.1+2 \
GRADLE_OPTS="-Dorg.gradle.daemon=false" \
godot --headless --path . --install-android-build-template \
  --export-release "Android AAB" build/kaalratri.aab
```

## Environment caveats
- Host: Ubuntu 24.04, 2 vCPU, 3.8 GiB RAM, no `/dev/kvm`, no attached Android device.
- Visual QA uses `xvfb` with Mesa llvmpipe and the **GL Compatibility** renderer (software). The Mobile/Vulkan renderer is configured for Android but could not be profiled on hardware.
- AAB Gradle builds are memory constrained (`android/build/gradle.properties` lowered to `-Xmx1400m`, no daemon, in-process Kotlin, 1 worker).
