// SPDX-FileCopyrightText: 2026 John Romkey <romkey@users.noreply.github.com>
// SPDX-License-Identifier: MIT

// ============================================================================
//  dfrobot-gas-case
//
//  A four-up case for DFRobot Gravity electrochemical gas sensors
//  (SEN0465 / 0466 / 0467 ... SEN0476 - they all share the 37 x 32 mm
//  adapter board and the o23.5 x 24.5 mm probe).
//
//  This is the entry point. Render it directly, or pick a part from the
//  command line:
//
//      openscad -o stl/base.stl -D 'part="base"' dfrobot_gas_case.scad
//
//  Add -D retro=true for the retro trim. It is a second colour, so to print
//  it use the ready made 3MFs, or `make`, rather than an STL.
//
//  Dimensions live in src/params.scad.
// ============================================================================

include <src/params.scad>
include <src/util.scad>
include <src/features.scad>
include <src/retro.scad>
include <src/sensor_module.scad>
include <src/base_plate.scad>
include <src/shroud.scad>
include <src/leg.scad>
include <src/cover.scad>
include <src/assembly.scad>
include <src/layout_view.scad>

// assembly | layout | base | shroud | cover | leg | sensor
part = "assembly";

// Lay single parts out the way they should be printed, rather than the way
// they sit in the assembly.
print_ready = true;

if (part == "assembly") {
    assembly(explode = explode_gap);

} else if (part == "layout") {
    layout_view();

} else if (part == "base") {
    if (print_ready) translate([0, 0, base_t]) base_plate();
    else base_plate();

} else if (part == "shroud") {
    if (print_ready) translate([0, 0, -floor_bottom]) shroud();
    else shroud();

} else if (part == "cover") {
    if (print_ready) translate([0, 0, cover_h]) rotate([180, 0, 0]) cover();
    else cover();

} else if (part == "leg") {
    if (print_ready) translate([0, 0, leg_h]) leg();
    else leg();

} else if (part == "sensor") {
    sensor_module();

} else {
    assert(false, str("unknown part: ", part));
}

echo(str("plate           : ", plate_w, " x ", plate_d, " mm"));
echo(str("gap down middle : ", bay_gap_x, " mm, ", cable_room,
         " mm clear between two mated plugs"));
echo(str("case footprint  : ", case_w, " x ", case_d, " mm"));
echo(str("probe protrusion: ", probe_drop, " mm below the plate, ",
         probe_clear, " mm clear above the shroud floor"));
echo(str("louvers         : ", louver_n, " per band, ", 2 * louver_n,
         " per wall"));
echo(str("cable port      : ", port_w, " x ", port_h, " mm, ", port_straight,
         " mm of it full width"));
echo(str("overall height  : ", overall_h, " mm on ", leg_h, " mm legs"));
