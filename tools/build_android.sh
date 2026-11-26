#!/usr/bin/env bash
# KAALRATRI Android build script.
# Requires JDK 17, Android SDK 36, Build Tools 36, NDK 29, Godot 4.7.2 + export templates.
set -euo pipefail
cd "$(dirname "$0")/.."

GODOT_BIN="${GODOT_BIN:-/home/ubuntu/tools/Godot_v4.7.2-stable_linux.x86_64}"
JAVA_HOME="${JAVA_HOME:-/home/ubuntu/tools/jdk-17.0.21.1+2}"
ANDROID_HOME="${ANDROID_HOME:-/home/ubuntu/android-sdk}"
export JAVA_HOME ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$JAVA_HOME/bin:$PATH"
mkdir -p build

echo "== Importing assets =="
"$GODOT_BIN" --headless --path . --import

echo "== Release APK =="
"$GODOT_BIN" --headless --path . --export-release "Android" build/kaalratri-release.apk

echo "== Release AAB (Gradle) =="
GRADLE_OPTS="-Dorg.gradle.daemon=false" \
"$GODOT_BIN" --headless --path . --install-android-build-template \
  --export-release "Android AAB" build/kaalratri.aab

echo "== Verify =="
bash tools/verify_android.sh
echo "Artifacts:"
ls -lh build/kaalratri-release.apk build/kaalratri.aab
