// ============================================================================
//  Shroud: the vented box under the base plate that encloses the part of each
//  probe hanging below it, and that the legs twist into.
//
//  Same origin as everything else, so it runs from z = 0 at the top of the
//  skirt down to floor_bottom. The base plate drops into the top and lands on
//  a ledge at z = -base_t.
//
//  Prints floor down, walls up, no support: every louver roof is at 45
//  degrees, the leg lock is just a shaped hole in the first few layers, and
//  the catches inside the skirt are chamfered underneath.
// ============================================================================

module shroud_body() {
    difference() {
        translate([0, 0, floor_bottom])
            rbox(case_w, case_d, -floor_bottom, case_r);

        // Pocket the base plate drops into.
        translate([0, 0, -base_t]) rbox(bore_w, bore_d, base_t + 1, bore_r);

        // The chamber itself, one shroud_shoulder narrower all round; the step
        // between the two is the ledge the plate sits on.
        translate([0, 0, floor_top])
            rbox(chamber_w, chamber_d, chamber_h + 0.01, chamber_r);
    }
}

/* -------------------------------- louvers -------------------------------- */

// One slot, as a sheared prism. tilt = +1 climbs on the way in, -1 falls.
// The frame is the one on_rect hands over: origin on the outer face of the
// wall, +y pointing out, so the wall occupies y = 0 down to y = -wall_t.
module louver_slot(len, tilt) {
    ya =  1;
    yb = -wall_t - 1;
    za = -tilt * ya;
    zb = -tilt * yb;

    rotate([90, 0, 90])
        linear_extrude(height = len, center = true)
            polygon([
                [ya, za],
                [ya, za + louver_h],
                [yb, zb + louver_h],
                [yb, zb]
            ]);
}

// One band of slots, bottom of the band at z = base.
module louver_band(base, tilt, len) {
    slack = band_h - louver_used;
    // A slot that falls on the way in hangs wall_t below where it starts, so
    // that band has to begin that much higher up.
    z0 = base + slack / 2 + (tilt > 0 ? 0 : wall_t);

    for (i = [0 : louver_n - 1])
        translate([0, 0, z0 + i * louver_pitch])
            louver_slot(len, tilt);
}

// Each snap tab is cut free of the wall on both sides by its relief slots, so
// a louver crossing one would chop it into loose islands. Break the run into
// segments that leave a solid pilaster wherever a tab lives, and return each
// segment as [centre, length].
function louver_runs(side) =
    let (
        half  = side_run(case_w, case_d, side, case_r) / 2 - louver_margin,
        keep  = sbump_len / 2 + 1.6 + flex_slot_w / 2 + 1.0,
        cs    = [ for (s = shroud_snap_specs()) if (s[0] == side) s[1] ],
        edges = concat([-half], [ for (c = cs) each [c - keep, c + keep] ], [half])
    )
    [ for (i = [0 : 2 : len(edges) - 2])
        if (edges[i + 1] - edges[i] > 6)
            [ (edges[i] + edges[i + 1]) / 2, edges[i + 1] - edges[i] ] ];

module louvers() {
    lower = floor_top + louver_edge;
    upper = lower + band_h + louver_split;

    for (side = [0 : 3])
        for (run = louver_runs(side))
            on_rect(case_w, case_d, side, run[0]) {
                louver_band(lower, louver_tilt_lower, run[1]);
                louver_band(upper, louver_tilt_upper, run[1]);
            }
}

/* ------------------------------ floor vents ------------------------------ */

// Pointy top honeycomb filling a w x d area. cell is measured across the
// flats, rib is the material left between neighbours. Only whole cells are
// placed, so the border never ends up as a row of slivers.
module honeycomb(w, d, cell, rib, h) {
    r  = (cell + rib) / sqrt(3);
    cw = sqrt(3) * r;      // spacing between columns
    rh = 1.5 * r;          // spacing between rows
    hx = cell / 2;         // half width of one cell
    hy = cell / (2 * cos(30));
    nx = ceil(w / cw) + 1;
    ny = ceil(d / rh) + 1;

    for (iy = [-ny : ny], ix = [-nx : nx]) {
        x = ix * cw + (iy % 2 == 0 ? 0 : cw / 2);
        y = iy * rh;
        if (abs(x) + hx <= w / 2 && abs(y) + hy <= d / 2)
            translate([x, y, 0])
                rotate([0, 0, 30])
                    cylinder(d = cell / cos(30), h = h, $fn = 6);
    }
}

module floor_vents() {
    difference() {
        translate([0, 0, floor_bottom - 1])
            honeycomb(chamber_w - 2 * floor_margin,
                      chamber_d - 2 * floor_margin,
                      floor_cell, floor_rib, floor_t + 2);

        // Solid ground round each leg lock.
        at_corners(case_w - 2 * leg_inset, case_d - 2 * leg_inset)
            translate([0, 0, floor_bottom - 2])
                cylinder(r = lock_lug_r + 3.5, h = floor_t + 4);
    }
}

/* ------------------------------- leg locks ------------------------------- */

// Hole the leg twists into: a bore with two opposing notches for the lugs.
// Stops short of the top face of the floor so it cannot eat into the stop and
// detent standing on it.
module lock_hole() {
    translate([0, 0, floor_bottom - 1]) {
        cylinder(d = lock_bore + lock_fit, h = floor_t + 1);
        for (a = [0, 180])
            rotate([0, 0, a])
                translate([0, -(lock_lug_w + 2 * lock_fit) / 2, 0])
                    cube([lock_lug_r + lock_fit, lock_lug_w + 2 * lock_fit, floor_t + 1]);
    }
}

// A stop the lug comes to rest against after a quarter turn, and a detent it
// has to climb over on the way, both standing on the top face of the floor.
// The angles allow for how wide the lug is at each radius: a lug reaching
// radius r spans asin(half width / r) either side of its own axis.
function lug_half_angle(r) = asin(min(1, (lock_lug_w / 2) / r));

module lock_furniture() {
    stop_a = 90 + lug_half_angle(lock_stop_r) + asin((lock_stop_d / 2) / lock_stop_r);
    det_a  = 90 - lug_half_angle(lock_det_r) - asin(lock_detent / lock_det_r) - 4;

    for (a = [0, 180]) rotate([0, 0, a]) {
        rotate([0, 0, stop_a])
            translate([lock_stop_r, 0, floor_top])
                cylinder(d = lock_stop_d, h = lock_stop_h, $fn = 24);

        rotate([0, 0, det_a])
            translate([lock_det_r, 0, floor_top])
                sphere(d = 2 * lock_detent, $fn = 24);
    }
}

module leg_locks_cut() {
    at_corners(case_w - 2 * leg_inset, case_d - 2 * leg_inset) lock_hole();
}

module leg_locks_add() {
    at_corners(case_w - 2 * leg_inset, case_d - 2 * leg_inset) lock_furniture();
}

/* --------------------------------- part ---------------------------------- */

module shroud_plain() {
    difference() {
        union() {
            shroud_body();
            for (s = shroud_snap_specs())
                on_rect(bore_w, bore_d, s[0], s[1]) shroud_bump();
            leg_locks_add();
        }

        louvers();
        floor_vents();
        leg_locks_cut();

        for (s = shroud_snap_specs())
            on_rect(bore_w, bore_d, s[0], s[1]) shroud_flex_slots();
    }
}

// The shroud in one colour, less whatever the accent colour fills in.
module shroud_main() {
    if (retro_on_shroud) difference() { shroud_plain(); shroud_accent(); }
    else shroud_plain();
}

module shroud() {
    two_tone("#9aa6ae") { shroud_main(); shroud_accent(); }
}
