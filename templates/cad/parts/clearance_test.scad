// Clearance test: one plate of identical holes and a row of pegs, each peg
// smaller than the hole by twice the per-side gap engraved on its tab.
// Print in the filament you will use, then try every peg in a hole and note
// the smallest gap for each fit in lib/printer.scad.
include <../lib/printer.scad>

$fn = 96;

nominal_d = 10;
gaps = [0, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30, 0.40];

pitch = 16;
hole_count = 4;
plate_t = 6;
plate_margin = 5;

peg_h = plate_t + 2;
peg_lead_in = 0.6;
tab = [pitch - 2, 24, 2];
label_size = 4;
label_depth = 0.6;

font = "Liberation Sans:style=Bold";

module engraved_label(txt, depth) {
    linear_extrude(depth + 0.01)
        text(txt, size = label_size, font = font, halign = "center", valign = "center");
}

module hole_plate() {
    size = [hole_count * pitch + 2 * plate_margin, nominal_d + 2 * plate_margin + 8, plate_t];
    hole_y = plate_margin + nominal_d / 2;
    difference() {
        cube(size);
        for (i = [0:hole_count - 1]) {
            x = plate_margin + pitch / 2 + i * pitch;
            translate([x, hole_y, -0.01]) {
                cylinder(d = nominal_d, h = plate_t + 0.02);
                // Elephant's foot would otherwise narrow the bottom of the hole.
                cylinder(d1 = nominal_d + 2 * first_layer_chamfer, d2 = nominal_d, h = first_layer_chamfer + 0.01);
            }
        }
        translate([size.x / 2, size.y - 5, plate_t - label_depth])
            engraved_label(str("D", nominal_d), label_depth);
    }
}

module peg(gap) {
    d = nominal_d - 2 * gap;
    peg_y = tab.x / 2;
    difference() {
        translate([-tab.x / 2, 0, 0]) cube(tab);
        translate([0, tab.y - 6, tab.z - label_depth])
            engraved_label(str(gap), label_depth);
    }
    translate([0, peg_y, tab.z]) {
        cylinder(d = d, h = peg_h - peg_lead_in);
        translate([0, 0, peg_h - peg_lead_in])
            cylinder(d1 = d, d2 = d - 2 * peg_lead_in, h = peg_lead_in);
    }
}

for (i = [0:len(gaps) - 1])
    translate([pitch / 2 + i * pitch, 0, 0]) peg(gaps[i]);

translate([0, -(nominal_d + 2 * plate_margin + 8) - 6, 0]) hole_plate();
