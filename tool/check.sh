#!/usr/bin/env bash
# The check to run after every merge: CI's checks, then the device tests.
# Usage: tool/check.sh [--no-devices | --ios | --android]
# Override devices with IOS_DEVICE, ANDROID_DEVICE and ANDROID_EMULATOR; by
# default iOS uses a booted iPhone simulator, booting one if none is.
set -euo pipefail
cd "$(dirname "$0")/.."

IOS_DEVICE="${IOS_DEVICE:-}"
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

# Output is captured before grep: piping into `grep -q` closes the pipe early,
# which crashes `flutter devices` with "Broken pipe" and fails under pipefail.
has_device() {
  local devices
  devices="$(flutter devices 2>/dev/null || true)"
  grep -qF -- "$1" <<<"$devices"
}

wait_for_device() {
  for _ in $(seq 1 60); do
    has_device "$1" && return 0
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

# The id of a booted iPhone simulator, booting the first available one if
# none is. A name such as "iPhone" would also match a connected iPhone.
ios_simulator() {
  local uuid='[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}'
  local list ids
  list="$(xcrun simctl list devices booted)"
  ids="$(grep iPhone <<<"$list" | grep -Eo "$uuid" || true)"
  if [ -z "$ids" ]; then
    list="$(xcrun simctl list devices available)"
    ids="$(grep iPhone <<<"$list" | grep -Eo "$uuid" || true)"
    [ -n "$ids" ] || { echo "No iPhone simulator; add one in Xcode under Window > Devices and Simulators." >&2; return 1; }
    xcrun simctl boot "${ids%%$'\n'*}" >&2
  fi
  # By path: `open -a Simulator` fails when Launch Services hasn't seen Xcode's copy.
  open -a "$(xcode-select -p)/Applications/Simulator.app"
  echo "${ids%%$'\n'*}"
}

if $run_ios; then
  if [ -z "$IOS_DEVICE" ]; then
    IOS_DEVICE="$(ios_simulator)"
  fi
  step "iOS: $IOS_DEVICE"
  wait_for_device "$IOS_DEVICE"
  flutter test integration_test -d "$IOS_DEVICE"
fi

if $run_android; then
  step "Android emulator: $ANDROID_DEVICE"
  if ! has_device "$ANDROID_DEVICE"; then
    if [ -z "$ANDROID_EMULATOR" ]; then
      emulators="$(flutter emulators 2>/dev/null || true)"
      ANDROID_EMULATOR="$(awk -F' • ' '/android/ {print $1; exit}' <<<"$emulators" | xargs)"
    fi
    [ -n "$ANDROID_EMULATOR" ] || { echo "No Android emulator found; create one in Android Studio." >&2; exit 1; }
    flutter emulators --launch "$ANDROID_EMULATOR"
    wait_for_device "$ANDROID_DEVICE"
  fi
  flutter test integration_test -d "$ANDROID_DEVICE"
fi

step "All checks passed"
echo "To look at the app: flutter run -d ${IOS_DEVICE:-<iPhone simulator>}   (or -d $ANDROID_DEVICE)"
