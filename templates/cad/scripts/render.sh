#!/usr/bin/env bash
# Build a part for the slicer and render views to look at.
#
#   scripts/render.sh parts/foo.scad [openscad args, e.g. -D 'width=40']
#
# Writes out/foo.3mf and out/foo-{iso,top,front,right}.png. OUT_DIR overrides out/.
set -euo pipefail

if [[ $# -lt 1 || ${1##*.} != scad ]]; then
    echo "usage: $0 <part.scad> [openscad args...]" >&2
    exit 2
fi

src=$1
shift
name=$(basename "$src" .scad)
out=${OUT_DIR:-out}
mkdir -p "$out"

openscad --backend=manifold --quiet -o "$out/$name.3mf" "$@" "$src"
echo "$out/$name.3mf"

# --camera=0,0,0,<rot x>,<rot y>,<rot z>,0 with --viewall: rotation only, auto distance.
declare -A rotations=(
    [iso]="55,0,25"
    [top]="0,0,0"
    [front]="90,0,0"
    [right]="90,0,90"
)
for view in iso top front right; do
    projection=ortho
    [[ $view == iso ]] && projection=perspective
    openscad --backend=manifold --quiet --render \
        --camera="0,0,0,${rotations[$view]},0" --viewall --autocenter \
        --projection="$projection" --imgsize=1200,900 --colorscheme=Tomorrow \
        -o "$out/$name-$view.png" "$@" "$src"
    echo "$out/$name-$view.png"
done
