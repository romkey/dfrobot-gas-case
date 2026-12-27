// ============================================================================
//  dfrobot-gas-case - all tunable parameters
//
//  Everything in this project is driven from this file. The other files in
//  src/ contain geometry only and are pulled into one scope by the top level
//  dfrobot_gas_case.scad, so editing a value here changes every part.
//
//  Units are millimetres.
// ============================================================================

/* ---------------------------------------------------------------- quality */
$fs = $preview ? 1.0 : 0.4;
$fa = $preview ? 6 : 2;

/* ------------------------------------------- sensor module (SEN0465 etc.) */
// Adapter board shared by SEN0465..SEN0476. Datasheet gives 37 x 32 mm.
pcb_w = 37.0;
pcb_d = 32.0;
pcb_t = 1.6;

// Electrochemical probe: datasheet says o23.5 x 24.5 mm. The probe plugs into
// the board and here hangs below it, through the base plate.
probe_dia = 23.5;
probe_len = 24.5;

// Probe centre relative to the centre of the board. Measure your own board
// and adjust - the published drawing does not dimension this.
probe_off_x = 0;
probe_off_y = 0;

// Height of solder tails / small parts on the underside of the board. The
// base plate is relieved by this much so the board sits flat on its rim.
pcb_under_h = 1.5;

// Gravity connector, on the top face at one end of the board, entered from
// the side. plug_reach is how far a mated plug stands out past the board edge.
conn_w = 11;    // along the board edge
conn_d = 6;     // in from the board edge
conn_h = 6.5;   // above the top face of the board
plug_reach = 8;

/* ------------------------------------------------------------ bay layout */
cols = 2;
rows = 2;

// Turn the right hand column round so the connectors of the two columns face
// each other across the middle of the case.
connectors_inward = true;

// Clear space between neighbouring boards. The long direction has to swallow
// two mated plugs facing each other plus room to bend the cable, so the
// budget is 2 * plug_reach plus whatever slack you want in the middle.
bay_gap_x = 25;
bay_gap_y = 6;
inner_margin = 3; // clear space between outer boards and the rim

/* ----------------------------------------------------------------- fits */
pcb_fit   = 0.4;  // per side, board to corner guides
probe_fit = 0.6;  // radial, probe to base plate hole
skirt_fit = 0.25; // per side, base rim to cover skirt
plate_fit = 0.3;  // per side, base plate to the shroud it drops into
lock_fit  = 0.2;  // leg twist lock

/* ------------------------------------------------------------ base plate */
// Thick enough for the shroud's snap groove to live in its edge.
base_t    = 6.0;  // plate thickness
rim_h     = 12.0; // perimeter wall the cover snaps onto, and what the port is cut into
rim_wall  = 2.4;
corner_r  = 4.0;
pcb_ledge = 3.5;  // width of the shelf the board rests on
guide_t     = 1.8; // corner guide wall thickness
guide_arm   = 9.0; // corner guide arm length
guide_extra = 0.8; // how far guides rise above the top of the board

/* ---------------------------------------------------------------- shroud */
// The lower box. Encloses the part of each probe that hangs below the plate,
// carries the legs, and the base plate drops into the top of it.
shroud_wall     = 2.0;  // skirt around the base plate
shroud_shoulder = 1.5;  // inward ledge the plate lands on
floor_t         = 3.0;
probe_clear     = 12;   // air gap below the face of the probes

// Snap between the shroud skirt and the groove in the edge of the base plate.
plate_lead_in = 0.6; // chamfer on the bottom edge of the plate, to start it in
sgroove_z   = -4.6;  // z of the flat bottom of the groove
sgroove_h   = 1.8;   // straight height; a 45 deg release chamfer sits above it
sgroove_d   = 1.0;   // depth into the edge of the plate
sbump_p     = 0.8;   // how far the shroud's catch stands proud
sbump_flat  = 0.8;
sbump_len   = 16;

/* --------------------------------------------------------------- louvers */
// Two bands of angled slots. The lower band tilts up on the way in, so it
// scoops air into the chamber and water cannot run in. The upper band tilts
// the other way, so its openings face down and out. Flip either sign to
// mirror that band: +1 rises going inwards, -1 falls going inwards.
louver_tilt_lower = 1;
louver_tilt_upper = -1;
louver_h      = 2.6;  // slot height at the wall face
louver_pitch  = 4.6;
louver_margin = 3;    // clear space at the ends of each run
louver_edge   = 3;    // solid band left at the top and bottom of the wall
louver_split  = 2;    // solid band between the two halves

/* ----------------------------------------------------------- floor vents */
floor_cell   = 7.0;   // honeycomb cell, across the flats
floor_rib    = 1.8;
floor_margin = 5;     // solid border round the edge of the floor

/* ------------------------------------------------------------------ legs */
// Legs print standing on the foot and twist a quarter turn into the shroud
// floor. A stop and a detent on the floor keep them from turning back.
leg_size     = 14;
leg_corner_r = 3;
leg_h        = 10;    // ground clearance under the floor
leg_inset    = 11;    // leg centre in from the outer wall
lock_bore    = 9;     // round part of the hole in the floor
lock_lug_r   = 6;     // radius over the lugs
lock_lug_w   = 5;     // lug width across the flats
lock_lug_h   = 1.6;   // straight height of the lug
lock_slack   = 0.3;   // axial play between the lug and the floor
lock_stop_r  = 6.3;   // where the rotation stop stands, from the lock centre
lock_stop_d  = 3.0;
lock_stop_h  = 2.6;
lock_det_r   = 5.2;   // where the detent stands
lock_detent  = 0.8;   // how far it stands above the floor

/* ----------------------------------------------------------------- cover */
cover_wall  = 2.4;
cover_top_t = 2.4;
pcb_headroom = 12;  // clear space above the top face of the boards
retain_gap   = 0.3; // slack between hold-down posts and the boards
hold_down    = 5.5; // hold-down post cross section
cover_vents  = true;
vent_w   = 3;
vent_gap = 5;

/* -------------------------------------------------------------- snap fit */
snap_len   = 14;   // length of each catch along the wall
snap_p     = 0.9;  // how far the catch stands proud of the rim
snap_flat  = 1.4;  // straight section, this is what resists lifting
snap_ramp  = 2.2;  // lead-in ramp above the straight section
snap_z     = 4.5;  // height of the retaining face above the plate
flex_slot_w = 1.6; // relief slots that turn the skirt into a spring tab

/* ------------------------------------------------------------ cable port */
// All four sensor cables leave the case through one opening, so it is wide
// enough to pass a Gravity connector and tall enough to stack the cables.
port_side   = 2;   // 0 = +Y, 1 = +X, 2 = -Y, 3 = -X
port_offset = 0;   // along that wall, from its centre
cable_t   = 1.5;   // thickness of one Gravity cable where it stacks
cable_n   = 4;     // how many have to fit through
port_fit  = 2.0;   // slack on the width, so a connector passes
stack_fit = 1.0;   // slack on top of the stack
port_roof = 3.0;   // 45 deg shoulders; the rest of the top is a flat bridge

/* ------------------------------------------------------------ retro trim */
// Optional atomic age ornament in a second colour. `retro` is the master
// switch; the others pick what it turns on. See src/retro.scad.
retro         = false;
retro_fins    = true;        // rocket fins up the corners of the shroud
retro_stars   = true;        // starbursts on the walls of the shroud
retro_stripes = true;        // pinstripes round the cover
retro_legs    = true;        // tapered legs with a contrasting ferrule
retro_emblem  = "starburst"; // on the lid: starburst | atom | rocket | none

// Which colour to output: all | body | accent. The 3MF build exports the last
// two separately and puts them back together as one two-material object.
color_part   = "all";
accent_color = "#e2583e";    // preview only

inlay_t = 1.0;            // depth of everything set flush into a surface
retro_min_feature = 0.8;  // points narrower than this are rounded off

emblem_r      = 24;    // outside of the ring round the emblem
emblem_ring_w = 1.6;
emblem_border = 2.5;   // solid lid left outside the ring

stripe_h = 1.0;
stripe_z = [11.6, 13.6];  // bottom of each stripe, above the base plate

star_r = 7;            // height of the stars follows from the pilasters

fin_t     = 3.0;       // thickness
fin_reach = 14;        // how far the tip stands out from the corner
fin_tip_h = 4;         // height of the vertical edge at the tip
fin_drop  = 3;         // how far below the plate ledge the fin fades out
fin_root_d     = 1.8;  // depth of the dovetail into the wall
fin_root_flare = 0.8;  // how much wider it gets per side

leg_foot  = 10.5;      // foot of a tapered leg, across the flats; under 10 it
                       // barely holds on to the bed
ferrule_h = 3.6;

/* ---------------------------------------------------- assembly / preview */
explode_gap = 0;    // pull the parts apart in the assembly view

/* ============================== derived ==================================
   These follow from the values above; there should be no need to edit them.
   ======================================================================== */
bay_pitch_x = pcb_w + bay_gap_x;
bay_pitch_y = pcb_d + bay_gap_y;

inner_w = cols * pcb_w + (cols - 1) * bay_gap_x + 2 * inner_margin;
inner_d = rows * pcb_d + (rows - 1) * bay_gap_y + 2 * inner_margin;

rim_ow = inner_w + 2 * rim_wall;
rim_od = inner_d + 2 * rim_wall;

plate_w = rim_ow + 2 * (cover_wall + skirt_fit);
plate_d = rim_od + 2 * (cover_wall + skirt_fit);

probe_hole_d = probe_dia + 2 * probe_fit;
probe_drop   = probe_len - base_t;          // probe protrusion below the plate

guide_h = pcb_t + guide_extra;
cover_h = pcb_t + pcb_headroom + cover_top_t;
port_w        = conn_w + port_fit;
port_straight = cable_n * cable_t + stack_fit;
port_h        = port_straight + port_roof;

snap_top = snap_z + snap_flat + snap_ramp;

// Shroud. Outer size is set by the plate it has to swallow; the wall below the
// plate ledge is thicker than the skirt, and that thickness is what the
// louvers are cut through.
case_w = plate_w + 2 * (plate_fit + shroud_wall);
case_d = plate_d + 2 * (plate_fit + shroud_wall);
case_r = corner_r + plate_fit + shroud_wall;

bore_w = plate_w + 2 * plate_fit;   // the pocket the base plate drops into
bore_d = plate_d + 2 * plate_fit;
bore_r = corner_r + plate_fit;

wall_t    = shroud_wall + shroud_shoulder;
chamber_w = bore_w - 2 * shroud_shoulder;
chamber_d = bore_d - 2 * shroud_shoulder;
chamber_r = max(0.5, bore_r - shroud_shoulder);
chamber_h = probe_drop + probe_clear;

floor_top    = -base_t - chamber_h;
floor_bottom = floor_top - floor_t;
case_bottom  = floor_bottom - leg_h;

// Louver bands. Each band gets the same height, so both end up with the same
// number of slots. A tilted slot needs wall_t of extra height on top of its
// own, because it climbs that far on the way through the wall.
louver_zone = chamber_h - 2 * louver_edge;
band_h      = (louver_zone - louver_split) / 2;
louver_n    = max(1, floor((band_h - louver_h - wall_t) / louver_pitch) + 1);
louver_used = (louver_n - 1) * louver_pitch + louver_h + wall_t;

// The relief slots behind the shroud's catches run down through the upper
// louver band and stop in the solid rib between the two bands, so they never
// leave a sliver of a rib behind.
sflex_depth = -(floor_top + louver_edge + band_h + louver_split / 2);

overall_h = cover_h - case_bottom;

// Fins run from the bed up to just under the plate ledge; the stars sit midway
// between the bottom of the shroud and the ends of the relief slots.
fin_h  = -floor_bottom - base_t - fin_drop;
star_z = (floor_bottom - sflex_depth) / 2;

// What is left between two plugs once they are both in, for the cable to bend.
cable_room = bay_gap_x - 2 * plug_reach;

assert(!connectors_inward || cable_room >= 0,
       "bay_gap_x is smaller than two mated plugs facing each other");
assert(cover_h > rim_h, "cover_h must exceed rim_h or the cover cannot reach the snaps");
assert(snap_top < rim_h, "the snap catches stick out above the top of the rim");
assert(port_h + 1.5 <= rim_h,
       "not enough rim left above the cable port - raise rim_h");
assert(rim_h < cover_h - cover_top_t, "the rim is taller than the inside of the cover");
assert(port_w > 2 * port_roof, "port_roof is so deep the shoulders cross over");
assert(probe_hole_d < pcb_d, "the probe hole is wider than the board is deep");
assert(louver_used <= band_h,
       "the louvers break out of the wall - raise probe_clear or shrink louver_h");
assert(sgroove_z > -base_t + 1 && sgroove_z + sgroove_h + sgroove_d < -0.5,
       "the shroud groove does not fit in the edge of the plate");
assert(lock_lug_r + lock_fit + 1 < leg_inset - wall_t,
       "the leg lock runs into the shroud wall - raise leg_inset");
