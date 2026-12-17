#!/usr/bin/env bash
# Renders the app icon masters in tool/app_icon/ into the iOS and Android
# icon files. Usage: tool/app_icon/generate.sh [n4a | n1b]   (default n4a)
# Needs rsvg-convert (librsvg) and ImageMagick: brew install librsvg imagemagick
set -euo pipefail
cd "$(dirname "$0")/../.."

variant="${1:-n4a}"
src="tool/app_icon/$variant"
[[ -d "$src" ]] || { echo "No icon called $variant in tool/app_icon/" >&2; exit 2; }
command -v rsvg-convert >/dev/null || { echo "Install librsvg: brew install librsvg" >&2; exit 1; }
if command -v magick >/dev/null; then im=(magick); else im=(convert); fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
render() { rsvg-convert -w "$2" -h "$2" "$1" -o "$3"; }

# iOS: one 1024 image per appearance. The App Store rejects alpha, so flatten.
ios="ios/Runner/Assets.xcassets/AppIcon.appiconset"
for look in light dark tinted; do
  render "$src/ios-$look.svg" 1024 "$tmp/ios-$look.png"
  "${im[@]}" "$tmp/ios-$look.png" -background black -alpha remove -alpha off \
    -define png:color-type=2 "$ios/AppIcon-$look.png"
done

# Android: adaptive layers on the 108dp canvas, and legacy icons for API < 26.
res="android/app/src/main/res"
densities=(mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4)
render "$src/android-background.svg" 1024 "$tmp/bg.png"
render "$src/android-foreground.svg" 1024 "$tmp/fg.png"
"${im[@]}" "$tmp/bg.png" "$tmp/fg.png" -composite "$tmp/full.png"
# What a launcher shows: the middle 72dp of the 108dp canvas.
"${im[@]}" "$tmp/full.png" -gravity center -crop 683x683+0+0 +repage "$tmp/visible.png"
for entry in "${densities[@]}"; do
  d="${entry%%:*}"; s="${entry##*:}"
  layer=$(awk "BEGIN{print int(108*$s)}"); icon=$(awk "BEGIN{print int(48*$s)}")
  bell=$(awk "BEGIN{print int(24*$s)}")
  mkdir -p "$res/mipmap-$d" "$res/drawable-$d"
  for part in background foreground monochrome; do
    render "$src/android-$part.svg" "$layer" "$res/mipmap-$d/ic_launcher_$part.png"
  done
  r=$(awk "BEGIN{print int($icon*0.18)}")
  "${im[@]}" "$tmp/visible.png" -resize "${icon}x${icon}" \
    \( -size "${icon}x${icon}" xc:none -fill white -draw "roundrectangle 0,0,$((icon-1)),$((icon-1)),$r,$r" \) \
    -compose DstIn -composite "$res/mipmap-$d/ic_launcher.png"
  "${im[@]}" "$tmp/visible.png" -resize "${icon}x${icon}" \
    \( -size "${icon}x${icon}" xc:none -fill white -draw "circle $((icon/2)),$((icon/2)) $((icon/2)),0" \) \
    -compose DstIn -composite "$res/mipmap-$d/ic_launcher_round.png"
  render tool/app_icon/notification.svg "$bell" "$res/drawable-$d/ic_notification.png"
done

# Google Play listing icon: 512 x 512, square, no alpha (Play rounds the corners).
mkdir -p tool/app_icon/store
"${im[@]}" "$tmp/visible.png" -resize 512x512 -alpha off "tool/app_icon/store/play-icon-512.png"
echo "Rendered the $variant icon."
