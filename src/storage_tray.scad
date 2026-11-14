// ============================================================================
//  Storage tray: nine cell pockets, stepped rim the lid slides over, eject
//  holes and thumb scallops for getting the lid off.
//
//  Origin is the centre of the cell area, z = 0 is the board plane. Each cell
//  has a raised ledge with a well below for the underside Gravity connector.
//  The tray bottom is at tray_base_z, the shoulder at tray_shoulder_z, and
//  the top of the rim at z = tray_wall_h.
// ============================================================================

module at_cells() {
    for (t = cell_transforms())
        translate([t[0], t[1], 0])
            rotate([0, 0, t[2]])
                children();
}

// Well cut from the shelf slab, leaving a ledge pcb_ledge wide round the edge.
module cell_pocket() {
    translate([0, 0, -stand_h])
        rbox(pcb_w - 2 * pcb_ledge, pcb_d - 2 * pcb_ledge, stand_h + 0.01, 2);
}

// Notch in the +x ledge where the connector reaches the board edge.
module conn_notch() {
    x0 = pcb_w / 2 - pcb_ledge - 0.5;
    x1 = cell_w / 2;
    translate([(x0 + x1) / 2, 0, -stand_h / 2])
        cube([x1 - x0, conn_w + 2 * conn_fit, stand_h + 0.02], center = true);
}

module cell_eject() {
    translate([0, 0, tray_base_z - 1])
        cylinder(d = eject_d, h = tray_floor_t + 2);
}

// Shelf slab the ledges are cut from, built up from the floor with no
// overhang.
module cell_shelves() {
    translate([0, 0, -stand_h])
        rbox(tray_inner_w, tray_inner_d, stand_h, tray_inner_r);
}

// Lower wall plus rim as one stepped solid, hollowed to the cell area.
module tray_body() {
    difference() {
        union() {
            translate([0, 0, tray_base_z])
                rbox(tray_ow, tray_od, tray_floor_t + stand_h + tray_shoulder_z, tray_r);
            translate([0, 0, tray_shoulder_z])
                rbox(tray_rim_ow, tray_rim_od, lid_overlap, tray_rim_r);
        }

        translate([0, 0, -stand_h - 0.01])
            rbox(tray_inner_w, tray_inner_d, stand_h + tray_wall_h + 1, tray_inner_r);
    }
}

// Vertical ribs between neighbouring cells.
module cell_partitions() {
    for (ix = [0 : cell_cols - 2]) {
        x = (ix - (cell_cols - 1) / 2 + 0.5) * cell_pitch_x;
        translate([x, 0, cell_wall_h / 2])
            cube([cell_gap_x, tray_inner_d, cell_wall_h], center = true);
    }

    for (iy = [0 : cell_rows - 2]) {
        y = (iy - (cell_rows - 1) / 2 + 0.5) * cell_pitch_y;
        translate([0, y, cell_wall_h / 2])
            cube([tray_inner_w, cell_gap_y, cell_wall_h], center = true);
    }
}

// Thumb scallops in the lower wall on the two short sides. Deepest at the
// shoulder so the lid edge stands proud and can be pushed up.
module grip_cuts() {
    for (side = [1, 3])
        on_rect(tray_ow, tray_od, side, 0)
            translate([0, grip_r - grip_d, tray_shoulder_z])
                hull()
                    for (sx = [-1, 1])
                        translate([sx * (grip_w / 2 - grip_r), 0, 0])
                            sphere(r = grip_r);
}

// Lead-in on the top outer edge of the rim.
module rim_lead_in() {
    c = 0.6;
    difference() {
        translate([0, 0, tray_wall_h - c])
            rbox(tray_rim_ow + 2, tray_rim_od + 2, c + 0.01, tray_rim_r + 1);
        translate([0, 0, tray_wall_h - c])
            rbox_taper(tray_rim_ow - 2 * c, tray_rim_od - 2 * c, max(0.1, tray_rim_r - c),
                       tray_rim_ow, tray_rim_od, tray_rim_r, c);
    }
}

module storage_tray() {
    difference() {
        union() {
            tray_body();
            cell_shelves();
            cell_partitions();
        }

        at_cells() {
            cell_pocket();
            conn_notch();
            cell_eject();
        }

        grip_cuts();
        rim_lead_in();
    }
}
