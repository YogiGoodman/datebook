#!/usr/bin/env bash
# The check to run after every merge: CI's checks, then the device tests.
# Usage: tool/check.sh [--no-devices | --ios | --android]
# Override devices with IOS_DEVICE, ANDROID_DEVICE and ANDROID_EMULATOR.
set -euo pipefail
cd "$(dirname "$0")/.."

IOS_DEVICE="${IOS_DEVICE:-iPhone}"
ANDROID_DEVICE="${ANDROID_DEVICE:-emulator-5554}"
ANDROID_EMULATOR="${ANDROID_EMULATOR:-}"

run_ios=true
run_android=true
case "${1:-}" in
  --no-devices) run_ios=false; run_android=false ;;
  --ios) run_android=false ;;
  --android) run_ios=false ;;
  "") ;;
  *) echo "Usage: tool/check.sh [--no-devices | --ios | --android]" >&2; exit 2 ;;
esac

step() { printf '\n==> %s\n' "$*"; }

wait_for_device() {
  for _ in $(seq 1 60); do
    flutter devices 2>/dev/null | grep -q "$1" && return 0
    sleep 3
  done
  echo "No device matching '$1' after 3 minutes." >&2
  return 1
}

step "Pull main"
git pull --ff-only

step "Packages and generated code"
flutter pub get
dart run build_runner build

# Golden images are made on Linux and differ by a few pixels elsewhere; CI checks them.
tags=""
[[ "$(uname)" == Linux ]] || tags="--exclude-tags golden"

step "Format, analyze, test (as CI does)"
dart format --output=none --set-exit-if-changed lib test testing integration_test
flutter analyze
flutter test $tags
TZ=Pacific/Kiritimati flutter test $tags

if $run_ios; then
  step "iOS simulator: $IOS_DEVICE"
  flutter devices | grep -q "$IOS_DEVICE" || { open -a Simulator; wait_for_device "$IOS_DEVICE"; }
  flutter test integration_test -d "$IOS_DEVICE"
fi

if $run_android; then
  step "Android emulator: $ANDROID_DEVICE"
  if ! flutter devices | grep -q "$ANDROID_DEVICE"; then
    if [ -z "$ANDROID_EMULATOR" ]; then
      ANDROID_EMULATOR="$(flutter emulators 2>/dev/null | awk -F' • ' '/android/ {print $1; exit}' | xargs)"
    fi
    [ -n "$ANDROID_EMULATOR" ] || { echo "No Android emulator found; create one in Android Studio." >&2; exit 1; }
    flutter emulators --launch "$ANDROID_EMULATOR"
    wait_for_device "$ANDROID_DEVICE"
  fi
  flutter test integration_test -d "$ANDROID_DEVICE"
fi

step "All checks passed"
echo "To look at the app: flutter run -d $IOS_DEVICE   (or -d $ANDROID_DEVICE)"
