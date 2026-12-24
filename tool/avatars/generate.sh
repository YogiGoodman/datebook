#!/usr/bin/env bash
# Builds the animal faces in assets/avatars/ and the kind icons in
# assets/kinds/ from the unmodified Fluent Emoji
# 3D images in tool/avatars/fluent/ (spec 020, FR-008).
# Usage: tool/avatars/generate.sh     Needs ImageMagick: brew install imagemagick
#
# Source: https://github.com/microsoft/fluentui-emoji at commit
# 1ffb34c752ecf5d402f04cfb4b392c77f57c54bc, assets/<Name>/3D/<name>_3d.png,
# MIT licence in tool/avatars/fluent/LICENSE.
set -euo pipefail
cd "$(dirname "$0")/../.."
if command -v magick >/dev/null; then im=(magick); else im=(convert); fi

src="tool/avatars/fluent"
out="assets/avatars"
# The sphere's display size (AppSpacing.sphere, 196) at 3x, as a chosen photo.
size=588
quality=85
mkdir -p "$out"
rm -f "$out"/*.jpg

# id, source image, background. Order here is the grid's order (spec 020).
faces=(
  "bear bear_3d F7D0AE"
  "bunny rabbit_face_3d F8D6DC"
  "cat cat_face_3d E9DDF6"
  "puppy dog_face_3d F7D9C4"
  "panda panda_3d DDEFD9"
  "koala koala_3d D6E6F7"
  "lion lion_3d FFE9C7"
  "monkey monkey_face_3d FBE3D2"
  "hamster hamster_3d FBE3D2"
  "frog frog_3d F3E1B3"
  "owl owl_3d E6DCCF"
  "penguin penguin_3d CBE6E3"
  "pig pig_face_3d DDEFD9"
  "mouse mouse_face_3d F3E1B3"
  "tiger tiger_face_3d D6E6F7"
  "raccoon raccoon_3d F8D6DC"
  "cow cow_face_3d FFE9C7"
  "chick front-facing_baby_chick_3d E9DDF6"
  "polar_bear polar_bear_3d CBE6E3"
  "octopus octopus_3d D6E6F7"
)

# Each face is drawn on a 1024 canvas at 65% (664 px), a little below centre,
# then scaled to the shipped size.
for face in "${faces[@]}"; do
  read -r id file bg <<<"$face"
  "${im[@]}" -size 1024x1024 "xc:#$bg" \
    \( "$src/$file.png" -resize 664x664 \) -geometry +180+200 -composite \
    -resize "${size}x${size}" -strip -quality "$quality" "$out/$id.jpg"
done

# The couple face for anniversaries: a bear and a cat with a heart above.
"${im[@]}" -size 1024x1024 "xc:#F8D6DC" \
  \( "$src/red_heart_3d.png" -resize 300x300 \) -geometry +362+90 -composite \
  \( "$src/bear_3d.png" -resize 480x480 \) -geometry +70+380 -composite \
  \( "$src/cat_face_3d.png" -resize 480x480 \) -geometry +474+380 -composite \
  -resize "${size}x${size}" -strip -quality "$quality" "$out/couple.jpg"

# The kind icons beside a card's countdown (D133): each emoji on a clear
# 96 px canvas, about 20pt at 3x and over.
kinds="assets/kinds"
mkdir -p "$kinds"
for kind in "cake birthday_cake_3d" "heart red_heart_3d" "sparkles sparkles_3d"; do
  read -r id file <<<"$kind"
  "${im[@]}" "$src/$file.png" -resize 96x96 -strip "$kinds/$id.png"
done

# "In memory": the seedling without its soil, its leaves and stem only,
# centred on a square as wide as they are (D133). The soil starts 166 px
# down the 256 px source.
"${im[@]}" "$src/seedling_3d.png" -crop 256x166+0+0 +repage -trim +repage \
  -gravity center -background none -extent 236x236 -resize 96x96 -strip \
  "$kinds/sprout.png"
rm -f "$kinds/seedling.png"

du -ch "$out"/*.jpg | tail -1
