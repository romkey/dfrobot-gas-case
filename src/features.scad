// ============================================================================
//  Placement helpers and features shared between the base plate and the cover.
// ============================================================================

// Boards in the right hand column are turned round so that every Gravity
// connector faces the gap running up the middle of the case.
function bay_yaw(ix) = (connectors_inward && ix >= cols / 2) ? 180 : 0;

// Centre and heading of every sensor bay, on the top face of the base plate.
function bay_transforms() = [
    for (ix = [0 : cols - 1], iy = [0 : rows - 1])
        [ (ix - (cols - 1) / 2) * bay_pitch_x,
          (iy - (rows - 1) / 2) * bay_pitch_y,
          bay_yaw(ix) ]
];

// Put children into every bay, oriented the same way as the board that goes
// there. Anything that follows the board - the probe hole, the guides, the
// hold-down posts - belongs inside this.
module at_bays() {
    for (b = bay_transforms())
        translate([b[0], b[1], 0])
            rotate([0, 0, b[2]])
                children();
}

// Which wall each snap catch lives on, and where along it.
function snap_specs() = [
    [0, -rim_ow / 4], [0,  rim_ow / 4],
    [2, -rim_ow / 4], [2,  rim_ow / 4],
    [1, 0], [3, 0]
];

// Shorthand for the rim the cover snaps onto.
module on_wall(side, offset = 0) {
    on_rect(rim_ow, rim_od, side, offset) children();
}

// A single snap catch, sitting proud of the wall it is placed on. The flat
// underside is the retaining face; the ramp above it lets the cover push past.
module snap_bump(len = snap_len) {
    translate([len / 2, 0, 0])
        rotate([0, -90, 0])
            linear_extrude(height = len)
                polygon([
                    [snap_z, 0],
                    [snap_z, snap_p],
                    [snap_z + snap_flat, snap_p],
                    [snap_z + snap_flat + snap_ramp, 0]
                ]);
}

// The matching recess in the cover skirt. Slightly over size so the parts
// click rather than jam.
module snap_pocket(len = snap_len) {
    h = snap_flat + snap_ramp + 0.8;
    translate([0, (snap_p + 0.6) / 2 - 0.3, snap_z - 0.4 + h / 2])
        cube([len + 0.8, snap_p + 0.6, h], center = true);
}

// Relief slots either side of a catch, turning that piece of skirt into a
// cantilever so the cover flexes instead of the walls bulging.
module flex_slots(len = snap_len) {
    for (sx = [-1, 1])
        translate([sx * (len / 2 + 1.6), (cover_wall + skirt_fit) / 2, (snap_top + 3) / 2])
            cube([flex_slot_w, cover_wall + skirt_fit + 2, snap_top + 3], center = true);
}

/* ------------------------------- shroud joint ---------------------------- */
// The shroud's skirt grips a groove running right round the edge of the base
// plate. The plate carries the groove because it is the rigid half; the catches
// and the relief slots that let them flex are on the shroud.

function shroud_snap_specs() = [
    [0, -plate_w / 4], [0,  plate_w / 4],
    [2, -plate_w / 4], [2,  plate_w / 4],
    [1, 0], [3, 0]
];

// Groove round the edge of the plate: a straight channel with a 45 degree
// chamfer above it, so the joint can be forced apart again without breaking.
module shroud_groove() {
    bw = plate_w + 6;
    bd = plate_d + 6;
    br = corner_r + 3;
    iw = plate_w - 2 * sgroove_d;
    id = plate_d - 2 * sgroove_d;
    ir = max(0.5, corner_r - sgroove_d);

    difference() {
        translate([0, 0, sgroove_z]) rbox(bw, bd, sgroove_h, br);
        translate([0, 0, sgroove_z - 0.5]) rbox(iw, id, sgroove_h + 1, ir);
    }
    difference() {
        translate([0, 0, sgroove_z + sgroove_h]) rbox(bw, bd, sgroove_d, br);
        translate([0, 0, sgroove_z + sgroove_h])
            rbox_taper(iw, id, ir, plate_w, plate_d, corner_r, sgroove_d);
    }
}

// Chamfer on the bottom edge of the plate, so it starts into the skirt and
// pushes the catches out of its way as it goes down.
module plate_lead_in_cut() {
    c = plate_lead_in;
    difference() {
        translate([0, 0, -base_t]) rbox(plate_w + 6, plate_d + 6, c, corner_r + 3);
        translate([0, 0, -base_t])
            rbox_taper(plate_w - 2 * c, plate_d - 2 * c, max(0.5, corner_r - c),
                       plate_w, plate_d, corner_r, c);
    }
}

// The catch itself, standing proud of the inside face of the shroud skirt.
// Flat on top so it holds, chamfered underneath so it prints.
module shroud_bump(len = sbump_len) {
    top = sgroove_z + sgroove_h - 0.1;
    translate([len / 2, 0, 0])
        rotate([0, -90, 0])
            linear_extrude(height = len)
                polygon([
                    [top, 0],
                    [top, -sbump_p],
                    [top - sbump_flat, -sbump_p],
                    [top - sbump_flat - sbump_p, 0]
                ]);
}

// Relief slots run well down the wall, so each catch sits on a long enough
// tab to flex without cracking.
module shroud_flex_slots(len = sbump_len) {
    for (sx = [-1, 1])
        translate([sx * (len / 2 + 1.6), shroud_wall / 2, -sflex_depth / 2])
            cube([flex_slot_w, 2 * wall_t + 4, sflex_depth], center = true);
}

// The way out for all four sensor cables. Cut from both the base rim and the
// cover skirt so the two halves form one opening at the parting line. Its
// floor is the top face of the plate, which is what the cables lie on.
//
// The full width is carried up port_straight, which is the part the stack of
// cables lives in, then the shoulders come in at 45 degrees and the rest of
// the top is a flat bridge. Neither part needs support: in the base the
// shoulders hold the bridge up, and in the cover, which prints upside down,
// the opening is bridged by its own floor.
module cable_port() {
    flat = port_w / 2 - port_roof;

    on_wall(port_side, port_offset)
        rotate([90, 0, 0])
            linear_extrude(height = 16, center = true)
                polygon([
                    [-port_w / 2, -0.01],
                    [ port_w / 2, -0.01],
                    [ port_w / 2, port_straight],
                    [ flat,       port_h],
                    [-flat,       port_h],
                    [-port_w / 2, port_straight]
                ]);
}
