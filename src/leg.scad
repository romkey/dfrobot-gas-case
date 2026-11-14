// ============================================================================
//  Leg. Four of these lift the shroud so the floor vents have somewhere to
//  breathe from.
//
//  A quarter turn locks each one in: push the post up through the keyhole in
//  the shroud floor with the lugs lined up with the notches, turn 90 degrees,
//  and the lugs come to rest against a stop having clicked past a detent. The
//  floor ends up trapped between the lugs above and the shoulder below, and
//  the case's weight goes through the shoulder rather than the lock.
//
//  Defined with its mating face at z = 0 and the body hanging below, so it
//  drops straight into the assembly. Prints standing on the foot; the lug
//  undersides are chamfered at 45 degrees so nothing needs support.
// ============================================================================

module leg_body() {
    hull() {
        translate([0, 0, -leg_h])
            rbox(leg_size - 1.2, leg_size - 1.2, 0.6, max(0.5, leg_corner_r - 0.6));
        translate([0, 0, -leg_h + 0.6])
            rbox(leg_size, leg_size, leg_h - 0.6, leg_corner_r);
    }
}

// A disc of radius r cut down to a band lock_lug_w wide: the two lobes are
// what pass through the notches in the floor.
module lug_plate(r, h) {
    intersection() {
        cylinder(r = r, h = h);
        translate([0, 0, h / 2]) cube([2 * r + 1, lock_lug_w, h], center = true);
    }
}

module leg() {
    post_h = floor_t + lock_slack;

    union() {
        leg_body();

        // Post through the floor.
        translate([0, 0, -0.01])
            cylinder(d = lock_bore - lock_fit, h = post_h + 0.03);

        // Lugs. Flat underneath, which is what hooks over the floor and what
        // rides the detent; the only overhang is the millimetre or so by which
        // they oversail the post, which prints fine.
        translate([0, 0, post_h]) {
            lug_plate(lock_lug_r, lock_lug_h);

            // Lead-in on top, to find the notches by feel.
            translate([0, 0, lock_lug_h - 0.01])
                hull() {
                    lug_plate(lock_lug_r, 0.01);
                    translate([0, 0, 0.8]) lug_plate(lock_lug_r - 0.8, 0.01);
                }
        }
    }
}
