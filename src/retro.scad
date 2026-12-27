// ============================================================================
//  Optional retro trim: atomic age ornament in a second colour.
//
//  Nothing here appears unless `retro` is true. Every ornament exists once, as
//  a solid in the <part>_accent() modules; the body is the plain part with
//  exactly that solid removed. The two therefore never overlap and never leave
//  a gap, which is what a slicer needs to print them as two materials.
//
//  Same coordinates as the parts themselves. Nothing here needs support.
// ============================================================================

retro_on_shroud = retro && (retro_fins || retro_stars);
retro_on_cover  = retro && (retro_emblem != "none" || retro_stripes);
retro_on_leg    = retro && retro_legs;

// Show the body, the accent, or both, according to color_part.
// children(0) is the body, children(1) the accent.
//
// The two share faces, which the quick preview draws as speckle, so with the
// trim on each is rendered properly first.
module two_tone(body_col, alpha = 1) {
    if (!retro) color(body_col, alpha) children(0);
    else {
        if (color_part != "accent") color(body_col, alpha) render() children(0);
        if (color_part != "body")   color(accent_color)    render() children(1);
    }
}

/* --------------------------------- 2D art -------------------------------- */

// Star with n points. Waist is the radius of the valleys between them.
module star2d(n, r, waist) {
    polygon([ for (i = [0 : 2 * n - 1])
        let (a = 90 + i * 180 / n, q = (i % 2 == 0) ? r : waist)
            [q * cos(a), q * sin(a)] ]);
}

// Drop anything narrower than w, so no point tapers away to less than the
// nozzle can draw.
module printable2d(w = retro_min_feature) {
    offset(r = w / 2) offset(delta = -w / 2) children();
}

// Mid century starburst: four long points with four short ones between them.
module starburst2d(r) {
    printable2d() union() {
        star2d(4, r, r * 0.17);
        rotate(45) star2d(4, r * 0.62, r * 0.17);
    }
}

// Three electron orbits round a nucleus.
module atom2d(r) {
    w = max(1.2, r * 0.07);
    for (a = [0, 60, 120]) rotate(a) difference() {
        scale([1, 0.38]) circle(r = r);
        offset(delta = -w) scale([1, 0.38]) circle(r = r);
    }
    circle(r = r * 0.15);
}

// Rocket, standing on its tail, with a porthole. The fins reach 1.14 r.
module rocket2d(r) {
    printable2d() difference() {
        union() {
            // Hull: two arcs meeting at the nose, cut off flat at the tail.
            intersection() {
                translate([-r * 0.95, -r * 0.1]) circle(r = r * 1.3);
                translate([ r * 0.95, -r * 0.1]) circle(r = r * 1.3);
                translate([-r, -r * 0.66]) square([2 * r, 2 * r]);
            }
            for (s = [0, 1]) mirror([s, 0])
                polygon([[r * 0.2, -r * 0.1], [r * 0.62, -r * 0.62],
                         [r * 0.62, -r * 0.95], [r * 0.2, -r * 0.6]]);
            translate([-r * 0.13, -r * 0.8]) square([r * 0.26, r * 0.3]);
        }
        translate([0, r * 0.2]) circle(r = r * 0.14);
    }
}

module emblem2d(r) {
    if (retro_emblem == "starburst") starburst2d(r);
    else if (retro_emblem == "atom") atom2d(r);
    else if (retro_emblem == "rocket") rocket2d(r * 0.85); // tail fins reach past r
}

/* ---------------------------------- cover -------------------------------- */

// Solid disc left in the middle of the lid for the emblem to sit in.
module emblem_keepout() {
    if (retro && retro_emblem != "none")
        translate([0, 0, cover_h - cover_top_t - 1])
            cylinder(r = emblem_r + emblem_border, h = cover_top_t + 2);
}

module cover_accent() {
    if (retro && retro_emblem != "none")
        translate([0, 0, cover_h - inlay_t])
            linear_extrude(height = inlay_t) {
                difference() {
                    circle(r = emblem_r);
                    circle(r = emblem_r - emblem_ring_w);
                }
                emblem2d(emblem_r - emblem_ring_w - 1.5);
            }

    if (retro && retro_stripes)
        for (z = stripe_z) translate([0, 0, z])
            rframe(plate_w, plate_d, stripe_h, corner_r, inlay_t);
}

/* --------------------------------- shroud -------------------------------- */

// Side view of the blade: x runs out from the corner, y is height above the
// bed. It only ever narrows going up, so it prints without support.
module fin_profile() {
    n = 24;
    polygon(concat(
        [[-0.6, 0], [fin_reach, 0], [fin_reach, fin_tip_h]],
        [ for (i = [1 : n]) let (t = i / n)
            [fin_reach * pow(1 - t, 2), fin_tip_h + (fin_h - fin_tip_h) * t] ],
        [[-0.6, fin_h]]
    ));
}

// One fin, in a frame whose origin is the centre of the corner radius and
// whose +x points out along the diagonal. The root is a dovetail let into the
// wall, so the fin is held mechanically and not only by the two materials
// sticking to each other.
module fin() {
    linear_extrude(height = fin_h)
        intersection() {
            polygon([
                [case_r - fin_root_d, -fin_t / 2 - fin_root_flare],
                [case_r,              -fin_t / 2],
                [case_r,               fin_t / 2],
                [case_r - fin_root_d,  fin_t / 2 + fin_root_flare]
            ]);
            circle(r = case_r);
        }
    translate([case_r, fin_t / 2, 0])
        rotate([90, 0, 0])
            linear_extrude(height = fin_t) fin_profile();
}

module shroud_accent() {
    if (retro && retro_fins)
        at_corners(case_w - 2 * case_r, case_d - 2 * case_r)
            translate([0, 0, floor_bottom]) rotate([0, 0, 45]) fin();

    // Stars go on the solid pilasters, below where the snap tabs start to flex.
    if (retro && retro_stars)
        for (s = shroud_snap_specs())
            on_rect(case_w, case_d, s[0], s[1])
                translate([0, 0, star_z])
                    rotate([90, 0, 0])
                        linear_extrude(height = inlay_t) starburst2d(star_r);
}

/* ----------------------------------- leg --------------------------------- */

// The ferrule on the end of a tapered leg.
module leg_accent() {
    if (retro && retro_legs)
        intersection() {
            leg_body();
            translate([0, 0, -leg_h - 1])
                cylinder(r = leg_size, h = ferrule_h + 1);
        }
}

/* --------------------------------- checks -------------------------------- */
assert(!retro || retro_emblem == "none" || retro_emblem == "starburst"
       || retro_emblem == "atom" || retro_emblem == "rocket",
       str("unknown retro_emblem: ", retro_emblem));
assert(!retro || retro_emblem == "none"
       || emblem_r + emblem_border < min(plate_w, plate_d) / 2 - cover_wall,
       "the emblem does not fit on the lid");
assert(!retro || (inlay_t < cover_top_t && inlay_t < cover_wall - 0.8
       && inlay_t < wall_t - 0.8),
       "inlay_t cuts too far through the walls");
assert(!retro || !retro_stripes
       || (min(stripe_z) > snap_top + 3 && min(stripe_z) > port_h
           && max(stripe_z) + stripe_h < cover_h),
       "the stripes run into the snap slots or off the cover");
assert(!retro || !retro_fins
       || (fin_h < -floor_bottom - base_t && fin_root_d < wall_t - 0.8),
       "the fins run into the skirt or through the wall");
assert(!retro || !retro_stars
       || (star_z + star_r < -sflex_depth && star_z - star_r > floor_bottom + 1
           && star_r < sbump_len / 2 + 1.6 + flex_slot_w / 2 + 1),
       "the stars do not fit on the pilasters");
