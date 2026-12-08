// Printer and material constants shared by every part. Units: mm.
// Include with: include <../lib/printer.scad>

// Bambu Lab P2S, 0.4 mm nozzle.
build_volume = [256, 256, 256];
nozzle = 0.4;
layer_height = 0.2;

// Per-side gap between mating parts (a hole is d + 2 * gap).
// Generic PLA starting points: replace them with what parts/clearance_test.scad
// measures on this printer and filament.
clearance_press = 0.05; // needs force, does not come apart by hand
clearance_snug = 0.10; // pushes in by hand and holds
clearance_slip = 0.20; // slides or rotates freely

// Three perimeters: the thinnest wall that is reliably strong.
min_wall = 3 * nozzle;

// Bottom-edge chamfer that cancels elephant's foot on the first layers.
first_layer_chamfer = 0.4;
