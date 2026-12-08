# 3D models

OpenSCAD parts for the Bambu Lab P2S. Enter the tools with `nix develop`.

```sh
scripts/render.sh parts/clearance_test.scad   # out/*.3mf + iso/top/front/right PNGs
scripts/check.py out/clearance_test.3mf       # watertight, size, overhangs
```

Open the `.3mf` in OrcaSlicer or Bambu Studio to slice and print.

`openscad-unstable` is often missing from the binary cache and slow to build. Lock
nixpkgs to the system flake's revision so the shell reuses the system's OpenSCAD:

```sh
nix flake lock --override-input nixpkgs github:nixos/nixpkgs/<rev of the system nixpkgs input>
```

## Layout

- `lib/printer.scad`: build volume, nozzle and fit clearances. Every part includes it.
- `parts/`: one `.scad` per printable part, with dimensions as top-level variables.
- `scripts/`: rendering and checks. Output goes to `out/`, which git ignores.

## Calibrating fits

Print `parts/clearance_test.scad` in the filament you use most. Each peg's
tab shows its per-side gap. For press, snug and slip fits, find the smallest gap
that behaves that way and write it into `lib/printer.scad`.
