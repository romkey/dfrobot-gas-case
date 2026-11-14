// ============================================================================
//  Storage lid: plain shell that slides over the tray rim and lands on the
//  shoulder. No catches — friction fit only.
//
//  Origin is the shoulder contact plane, z = 0. The lid grows upward to z =
//  lid_h. The inner bore clears the rim with lid_fit per side.
// ============================================================================

module lid_lead_in() {
    c = 0.6;
    iw = tray_ow - 2 * lid_wall;
    id = tray_od - 2 * lid_wall;
    ir = max(0.1, tray_r - lid_wall);

    translate([0, 0, -0.01])
        rbox_taper(iw + 2 * c, id + 2 * c, ir + c, iw, id, ir, c + 0.02);
}

module storage_lid() {
    difference() {
        rbox(tray_ow, tray_od, lid_h, tray_r);

        translate([0, 0, -0.01])
            rbox(tray_ow - 2 * lid_wall, tray_od - 2 * lid_wall,
                 lid_h - lid_top_t + 0.01, max(0.1, tray_r - lid_wall));

        lid_lead_in();
    }
}
