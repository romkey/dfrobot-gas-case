// ============================================================================
//  Base plate: carries the four sensor boards, lets the probes hang through,
//  and provides the rim the cover snaps onto.
//
//  Origin is the centre of the plate, z = 0 is its top face. The plate itself
//  occupies z = -base_t .. 0, so the probes protrude probe_drop below it into
//  the shroud, which grips the groove round the edge of the plate.
// ============================================================================

// Shelf, guides and reliefs for one board. Placed at a bay centre.
module bay_solid() {
    ow = pcb_w + 2 * pcb_fit;
    od = pcb_d + 2 * pcb_fit;
    at_corners(ow, od) l_guide(guide_arm, guide_t, guide_h);
}

module bay_cut() {
    // Probe penetration.
    translate([probe_off_x, probe_off_y, -base_t - 1])
        cylinder(d = probe_hole_d, h = base_t + 2);

    // Clearance for solder tails, leaving a shelf pcb_ledge wide.
    translate([0, 0, -pcb_under_h])
        rbox(pcb_w - 2 * pcb_ledge, pcb_d - 2 * pcb_ledge, pcb_under_h + 0.01, 2);
}

// No ornament on the base plate, so it has no accent half.
module base_plate() {
    difference() {
        union() {
            translate([0, 0, -base_t]) rbox(plate_w, plate_d, base_t, corner_r);
            rframe(rim_ow, rim_od, rim_h, corner_r, rim_wall);

            at_bays() bay_solid();

            for (s = snap_specs()) on_wall(s[0], s[1]) snap_bump();
        }

        at_bays() bay_cut();

        shroud_groove();
        plate_lead_in_cut();
        cable_port();
    }
}
