// ============================================================================
//  Generic helpers. Nothing here depends on project parameters.
// ============================================================================

// Rounded rectangle, 2D, centred on the origin.
module rrect(w, d, r) {
    offset(r = r) square([w - 2 * r, d - 2 * r], center = true);
}

// Rounded box growing upwards from z = 0, centred in x and y.
module rbox(w, d, h, r) {
    linear_extrude(height = h) rrect(w, d, r);
}

// Solid that tapers from one rounded footprint to another over height h.
// Both footprints are convex, so the hull is exactly the taper.
module rbox_taper(w1, d1, r1, w2, d2, r2, h) {
    hull() {
        rbox(w1, d1, 0.01, r1);
        translate([0, 0, h - 0.01]) rbox(w2, d2, 0.01, r2);
    }
}

// Hollow rounded frame of wall thickness t, growing upwards from z = 0.
module rframe(w, d, h, r, t) {
    linear_extrude(height = h)
        difference() {
            rrect(w, d, r);
            rrect(w - 2 * t, d - 2 * t, max(0.1, r - t));
        }
}

// L shaped corner guide. The corner sits at the origin and the guided object
// occupies the -x / -y quadrant.
module l_guide(arm, t, h) {
    linear_extrude(height = h)
        union() {
            translate([0, -arm]) square([t, arm + t]);
            translate([-arm, 0]) square([arm + t, t]);
        }
}

// Place children at the four corners of a w x d rectangle, mirroring each
// copy so that asymmetric children point outwards.
module at_corners(w, d) {
    translate([ w / 2,  d / 2, 0])                              children();
    translate([-w / 2,  d / 2, 0]) mirror([1, 0, 0])            children();
    translate([ w / 2, -d / 2, 0]) mirror([0, 1, 0])            children();
    translate([-w / 2, -d / 2, 0]) mirror([1, 0, 0]) mirror([0, 1, 0]) children();
}

// Place children at the centre of every cell in an nx x ny grid.
module at_grid(nx, ny, px, py) {
    for (ix = [0 : nx - 1], iy = [0 : ny - 1])
        translate([(ix - (nx - 1) / 2) * px, (iy - (ny - 1) / 2) * py, 0])
            children();
}

// How much straight wall a side of a w x d rectangle has, corners excluded.
function side_run(w, d, side, r) = ((side % 2 == 0) ? w : d) - 2 * r;

// Move children onto one side of a w x d rectangle. The local frame has +y
// pointing outwards, +x running along that side and the origin on the face
// itself, at z = 0 (the top surface of the base plate).
//   side: 0 = +Y, 1 = +X, 2 = -Y, 3 = -X
module on_rect(w, d, side, offset = 0) {
    a = [0, -90, 180, 90][side];
    r = (side % 2 == 0) ? d / 2 : w / 2;
    rotate([0, 0, a]) translate([offset, r, 0]) children();
}
