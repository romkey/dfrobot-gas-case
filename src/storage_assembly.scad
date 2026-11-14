// ============================================================================
//  Storage assembly view. Set explode_gap in storage_params.scad to pull the
//  parts apart.
// ============================================================================

module storage_layout() {
    storage_tray();
    at_cells() sensor_module(plug = false, probe_up = true);
}

module storage_assembly(explode = 0) {
    color("#b8c4cc") storage_tray();

    color("#d8dde1", 0.55)
        translate([0, 0, tray_shoulder_z + explode * 2.2])
            storage_lid();

    at_cells() sensor_module(plug = false, probe_up = true);
}
