#!/usr/bin/env bash
# Structural verification for the Android artifacts. This does NOT prove the app
# launches on a phone; it verifies package, ABI, signature and bundle contents.
# NOTE: no `pipefail` here — `unzip -l | grep -q` would make unzip exit via
# SIGPIPE on large listings and report a false MISSING.
set -u
cd "$(dirname "$0")/.."

SDK="${ANDROID_HOME:-/home/ubuntu/android-sdk}"
BT="$SDK/build-tools/36.0.0"
AAPT="$BT/aapt2"
APKSIGNER="$BT/apksigner"
APK="build/kaalratri-release.apk"
AAB="build/kaalratri.aab"
fail=0

echo "== APK =="
if [ -f "$APK" ]; then
  "$AAPT" dump badging "$APK" | grep -E "^(package:|application-label:|native-code:|sdkVersion:|targetSdkVersion:)" || true
  if "$APKSIGNER" verify "$APK" >/dev/null 2>&1; then
    echo "signature: VERIFIED"
  else
    echo "signature: FAILED"; fail=1
  fi
  if unzip -l "$APK" | grep -q "lib/arm64-v8a/libgodot_android.so"; then
    echo "arm64 native lib: PRESENT"
  else
    echo "arm64 native lib: MISSING"; fail=1
  fi
  if unzip -l "$APK" | grep -q "assets/"; then
    echo "assets: PRESENT"
  else
    echo "assets: MISSING"; fail=1
  fi
else
  echo "APK missing"; fail=1
fi

echo "== AAB =="
if [ -f "$AAB" ]; then
  # AAB is a zip with a base/ module and BundleConfig.pb
  if unzip -l "$AAB" | grep -q "BundleConfig.pb"; then
    echo "bundle config: PRESENT"
  else
    echo "bundle config: MISSING"; fail=1
  fi
  if unzip -l "$AAB" | grep -q "base/lib/arm64-v8a/libgodot_android.so"; then
    echo "arm64 native lib: PRESENT"
  else
    echo "arm64 native lib: MISSING"; fail=1
  fi
  if command -v jarsigner >/dev/null 2>&1; then
    jarsigner -verify "$AAB" >/dev/null 2>&1 && echo "signature: VERIFIED" || { echo "signature: check with bundletool"; }
  fi
else
  echo "AAB missing"; fail=1
fi

exit $fail
