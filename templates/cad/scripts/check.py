#!/usr/bin/env python3
"""Check that meshes are printable before they reach the slicer.

    scripts/check.py out/foo.3mf [more.stl ...]

Reports size, volume, separate bodies and overhangs, and fails (exit 1) when a
mesh has holes, inconsistent faces, or does not fit the build volume.
"""

import argparse
import math
import sys

import numpy as np
import trimesh

BUILD_VOLUME_MM = (256.0, 256.0, 256.0)  # Bambu Lab P2S
PLA_DENSITY_G_PER_CM3 = 1.24
OVERHANG_LIMIT_DEG = 45.0
BED_TOLERANCE_MM = 0.05


def overhang_area(mesh: trimesh.Trimesh) -> float:
    """Area of downward faces steeper than the limit, excluding faces on the bed."""
    threshold = -math.cos(math.radians(OVERHANG_LIMIT_DEG))
    downward = mesh.face_normals[:, 2] < threshold
    face_min_z = mesh.vertices[mesh.faces][:, :, 2].min(axis=1)
    on_bed = face_min_z <= mesh.bounds[0][2] + BED_TOLERANCE_MM
    return float(mesh.area_faces[downward & ~on_bed].sum())


def check(path: str) -> bool:
    mesh = trimesh.load(path, force="mesh")
    extents = mesh.extents
    bodies = mesh.split(only_watertight=False)
    problems: list[str] = []

    if not mesh.is_watertight:
        problems.append("not watertight (holes or open edges)")
    if not mesh.is_winding_consistent:
        problems.append("inconsistent face winding")
    if any(size > limit for size, limit in zip(extents, BUILD_VOLUME_MM)):
        problems.append(f"larger than the {BUILD_VOLUME_MM} mm build volume")

    volume_cm3 = mesh.volume / 1000 if mesh.is_watertight else float("nan")
    min_z = mesh.bounds[0][2]

    print(path)
    print(f"  size      {extents[0]:.2f} x {extents[1]:.2f} x {extents[2]:.2f} mm")
    print(f"  bodies    {len(bodies)}")
    print(
        f"  volume    {volume_cm3:.2f} cm3"
        f" (~{volume_cm3 * PLA_DENSITY_G_PER_CM3:.1f} g PLA if solid)"
    )
    print(f"  overhangs {overhang_area(mesh):.1f} mm2 steeper than {OVERHANG_LIMIT_DEG:.0f} deg")
    if not np.isclose(min_z, 0, atol=BED_TOLERANCE_MM):
        print(f"  note      lowest point is z={min_z:.2f}; the slicer will drop it to the bed")
    for problem in problems:
        print(f"  FAIL      {problem}")
    if not problems:
        print("  ok")
    return not problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("meshes", nargs="+", help="STL, 3MF or OBJ files")
    args = parser.parse_args()
    results = [check(path) for path in args.meshes]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
