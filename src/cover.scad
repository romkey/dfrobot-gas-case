// ============================================================================
//  Cover: drops over the base plate rim, clicks onto the snap catches and
//  keeps the boards from lifting out of their bays.
//
//  Shares the base plate's origin, so it spans z = 0 .. cover_h and its skirt
//  lands on the ledge outside the rim.
// ============================================================================

module cover_shell() {
    difference() {
        rbox(plate_w, plate_d, cover_h, corner_r);
        translate([0, 0, -0.01])
            rbox(plate_w - 2 * cover_wall,
                 plate_d - 2 * cover_wall,
                 cover_h - cover_top_t + 0.01,
                 corner_r - cover_wall);
    }
}

// Posts that come down onto the corners of each board. They stop the boards
// lifting without clamping them, and they run right up through the lid so a
// vent slot can never undercut one.
module hold_downs() {
    at_bays()
        at_corners(pcb_w - hold_down - 2, pcb_d - hold_down - 2)
            translate([0, 0, pcb_t + retain_gap])
                rbox(hold_down, hold_down, cover_h - pcb_t - retain_gap, 1);
}

module vents() {
    if (cover_vents) {
        vl   = plate_w - 2 * (cover_wall + 8);
        span = plate_d - 2 * (cover_wall + 8);
        step = vent_w + vent_gap;
        n    = max(1, floor(span / step));
        for (i = [0 : n - 1]) {
            y = -((n - 1) * step) / 2 + i * step;
            translate([0, y, cover_h - cover_top_t - 0.5])
                rbox(vl, vent_w, cover_top_t + 1, vent_w / 2 - 0.05);
        }
    }
}

module cover_plain() {
    union() {
        difference() {
            cover_shell();

            for (s = snap_specs()) on_wall(s[0], s[1]) {
                snap_pocket();
                flex_slots();
            }

            difference() { vents(); emblem_keepout(); }
            cable_port();
        }

        hold_downs();
    }
}

// The cover in one colour, less whatever the accent colour fills in.
module cover_main() {
    if (retro_on_cover) difference() { cover_plain(); cover_accent(); }
    else cover_plain();
}

module cover(alpha = 1) {
    two_tone("#d8dde1", alpha) { cover_main(); cover_accent(); }
}
