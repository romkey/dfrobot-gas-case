// ============================================================================
//  Rough stand-in for a DFRobot SEN0465 family sensor, for the assembly view
//  only. Nothing else in the project depends on it.
//
//  Drawn as it is mounted here: board flat on the plate with its bottom face
//  at z = 0, probe hanging below through the plate, Gravity connector on top
//  at the +x end. Bays in the right hand column are rotated 180 degrees, so
//  that end is the one facing the middle of the case.
//
//  With probe_up = true the board is still at z = 0 but the probe stands
//  above it and the Gravity connector hangs below the board, as in the
//  storage tray.
// ============================================================================

module sensor_module(plug = true, probe_up = false) {
    // Adapter board.
    color("#1f7a3f")
        translate([0, 0, pcb_t / 2])
            cube([pcb_w, pcb_d, pcb_t], center = true);

    // Electrochemical probe.
    color("#303030")
        if (probe_up)
            translate([probe_off_x, probe_off_y, pcb_t])
                cylinder(d = probe_dia, h = probe_len);
        else
            translate([probe_off_x, probe_off_y, -probe_len])
                cylinder(d = probe_dia, h = probe_len);

    // Gravity connector.
    color("#e8e8e8")
        translate([pcb_w / 2 - conn_d, -conn_w / 2, probe_up ? -conn_h : pcb_t])
            cube([conn_d, conn_w, conn_h]);

    // Mated plug and the first bit of cable, to show what the gap in the
    // middle of the case has to swallow.
    if (plug && !probe_up) {
        color("#f0f0f0")
            translate([pcb_w / 2 - conn_d, -(conn_w - 2) / 2, pcb_t + 0.6])
                cube([conn_d + plug_reach, conn_w - 2, conn_h - 1.2]);

        color("#404040")
            translate([pcb_w / 2 + plug_reach - 2, 0, pcb_t + conn_h / 2])
                rotate([0, 90, 0])
                    cylinder(d = 3.5, h = 4);
    }
}
