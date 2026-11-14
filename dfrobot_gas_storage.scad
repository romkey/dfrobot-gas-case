// SPDX-FileCopyrightText: 2026 John Romkey <romkey@users.noreply.github.com>
// SPDX-License-Identifier: MIT

// ============================================================================
//  dfrobot-gas-storage
//
//  A two-piece storage case for nine DFRobot Gravity electrochemical gas
//  sensors. Each sensor sits board-down with its probe facing up.
//
//  This is the entry point. Render it directly, or pick a part from the
//  command line:
//
//      openscad -o stl/tray.stl -D 'part="tray"' dfrobot_gas_storage.scad
//
//  Sensor dimensions live in src/params.scad; storage layout in
//  src/storage_params.scad.
// ============================================================================

include <src/params.scad>
include <src/util.scad>
include <src/sensor_module.scad>
include <src/storage_params.scad>
include <src/storage_tray.scad>
include <src/storage_lid.scad>
include <src/storage_assembly.scad>

// storage | storage_layout | tray | lid | sensor
part = "storage";

// Lay single parts out the way they should be printed, rather than the way
// they sit in the assembly.
print_ready = true;

if (part == "storage") {
    storage_assembly(explode = explode_gap);

} else if (part == "storage_layout") {
    storage_layout();

} else if (part == "tray") {
    if (print_ready) translate([0, 0, -tray_base_z]) storage_tray();
    else storage_tray();

} else if (part == "lid") {
    if (print_ready) translate([0, 0, lid_h]) rotate([180, 0, 0]) storage_lid();
    else storage_lid();

} else if (part == "sensor") {
    sensor_module(probe_up = true);

} else {
    assert(false, str("unknown part: ", part));
}

echo(str("tray footprint  : ", tray_ow, " x ", tray_od, " mm"));
echo(str("cell            : ", cell_w, " x ", cell_d, " mm, ", cell_cols, " x ",
         cell_rows));
echo(str("probe stack     : ", probe_stack_h, " mm above the board"));
echo(str("board standoff  : ", stand_h, " mm, connector well below"));
echo(str("tray wall       : ", tray_wall_h, " mm outer, ", cell_wall_h,
         " mm ribs, shoulder at ", tray_shoulder_z, " mm"));
echo(str("lid             : ", lid_h, " mm tall, ", lid_overlap, " mm overlap"));
echo(str("overall height  : ", storage_h, " mm closed"));
