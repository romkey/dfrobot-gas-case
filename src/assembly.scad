// ============================================================================
//  Assembly view. Set explode_gap in params.scad to pull the parts apart.
// ============================================================================

module legs_in_place(drop = 0) {
    at_corners(case_w - 2 * leg_inset, case_d - 2 * leg_inset)
        translate([0, 0, floor_bottom - drop])
            rotate([0, 0, 90])
                leg();
}

module assembly(explode = 0) {
    shroud();

    legs_in_place(explode);

    color("#b8c4cc") translate([0, 0, explode]) base_plate();

    translate([0, 0, explode]) at_bays() sensor_module();

    // See-through, so the boards show, unless there is trim on it to look at.
    translate([0, 0, explode * 2.2]) cover(alpha = retro_on_cover ? 1 : 0.55);
}
