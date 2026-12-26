#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
DEFINES="-DMC_RENDER_STAGE_NONE=0 -DMC_RENDER_STAGE_SKY=1 -DMC_RENDER_STAGE_SUNSET=2 -DMC_RENDER_STAGE_CUSTOM_SKY=3 -DMC_RENDER_STAGE_SUN=4 -DMC_RENDER_STAGE_MOON=5 -DMC_RENDER_STAGE_STARS=6 -DMC_RENDER_STAGE_VOID=7 -DMC_RENDER_STAGE_TERRAIN_SOLID=8 -DMC_RENDER_STAGE_TERRAIN_CUTOUT_MIPPED=9 -DMC_RENDER_STAGE_TERRAIN_CUTOUT=10 -DMC_RENDER_STAGE_ENTITIES=11 -DMC_RENDER_STAGE_BLOCK_ENTITIES=12 -DMC_RENDER_STAGE_DESTROY=13 -DMC_RENDER_STAGE_OUTLINE=14 -DMC_RENDER_STAGE_DEBUG=15 -DMC_RENDER_STAGE_HAND_SOLID=16 -DMC_RENDER_STAGE_TERRAIN_TRANSLUCENT=17 -DMC_RENDER_STAGE_TRIPWIRE=18 -DMC_RENDER_STAGE_PARTICLES=19 -DMC_RENDER_STAGE_CLOUDS=20 -DMC_RENDER_STAGE_RAIN_SNOW=21 -DMC_RENDER_STAGE_WORLD_BORDER=22 -DMC_RENDER_STAGE_HAND_TRANSLUCENT=23"
set -e
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R shaders/lib shaders/prog "$tmp/"
for option in "$@"; do
  echo "$option" | grep -Eq '^[A-Z_][A-Z_0-9]*=-?[0-9]+([.][0-9]+)?$' || { echo "invalid option: $option" >&2; exit 2; }
  name=${option%=*}
  value=${option#*=}
  grep -Eq "^#define $name[[:space:]]" "$tmp"/lib/settings/*.glsl || { echo "unknown option: $name" >&2; exit 2; }
  sed -i "s/^#define $name .*/#define $name $value/" "$tmp"/lib/settings/*.glsl
done
find "$tmp" -name '*.glsl' -exec sed -i ':join; /\\$/ { N; s/\\\n//; b join; }' {} +
{
  cat "$tmp"/lib/settings/*.glsl
  sed '/^[[:space:]]*#[[:space:]]/d' shaders/shaders.properties
} | cpp -P -undef > "$tmp/programs"
status=0
found=0
for f in shaders/world*/*.vsh shaders/world*/*.fsh shaders/world*/*.csh; do
  [ -e "$f" ] || continue
  program=${f#shaders/}
  if grep -Fxq "program.${program%.*}.enabled=false" "$tmp/programs"; then continue; fi
  found=$((found + 1))
  case "${f##*.}" in
    vsh) stage=vert ;;
    fsh) stage=frag ;;
    csh) stage=comp ;;
  esac
  out=$(glslangValidator -l $DEFINES -P'#extension GL_GOOGLE_include_directive : enable' -I"$tmp" -S "$stage" "$f" 2>&1) || { echo "$out"; status=1; }
done
find "$tmp/lib" -name '*.glsl' -print > "$tmp/libraries"
while IFS= read -r f; do
  found=$((found + 1))
  printf '#version 330 compatibility\n#define FSH\n#define OVERWORLD\n#define PROGRAM_GBUFFERS_CHECKLIB\n#include "/%s"\nvoid main() {}\n' "${f#"$tmp"/}" > "$tmp/w.frag"
  out=$(glslangValidator -l $DEFINES -P'#extension GL_GOOGLE_include_directive : enable' -I"$tmp" -S frag "$tmp/w.frag" 2>&1) || { echo "$out"; status=1; }
done < "$tmp/libraries"
[ "$found" -gt 0 ] || { echo 'no shader sources found'; exit 1; }
[ "$status" -ne 0 ] || echo "$found sources OK"
exit "$status"
