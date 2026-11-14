// ============================================================================
//  dfrobot-gas-storage - all tunable parameters
//
//  Included after src/params.scad so sensor dimensions are shared. Every name
//  here is prefixed cell_/tray_/lid_/eject_/grip_ to avoid clashing with the
//  active case.
//
//  Units are millimetres.
// ============================================================================

/* ----------------------------------------------------------- cell layout */
cell_cols = 3;
cell_rows = 3;

cell_fit   = 0.5;   // per side, board to cell walls
cell_gap_x = 2.2;   // rib between neighbouring cells
cell_gap_y = 2.2;
cell_margin = 3;    // clear space between outer cells and the tray wall

// Height of the ribs between cells. Lower than the outer wall; the lid
// encloses the top of the probes.
cell_wall_h = 7;

/* ----------------------------------------------------------------- tray */
tray_floor_t = 2.4;
tray_wall    = 2.4;
tray_r       = corner_r;

// Exterior wall height above the board plane. The lid carries most of the
// height.
tray_wall_h = 9;

// Rim the lid slides over. The outer wall steps in at tray_shoulder_z.
tray_rim_wall = 2.4;

// Clearance under the Gravity connector hanging in the cell well.
conn_fit = 0.6;

/* ------------------------------------------------------------------ lid */
lid_wall    = 2.4;
lid_top_t   = 2.4;
lid_fit     = 0.25; // per side, lid skirt to tray rim
lid_overlap = 5;    // how far the rim stands above the shoulder

// Clear space above the probe face inside the closed box.
probe_head = 2.5;

/* --------------------------------------------------------------- eject */
eject_d = 12; // finger hole in the floor under each cell

/* ----------------------------------------------------------- grip cut */
grip_w = 30; // thumb scallop along the short sides of the tray
grip_r = 9;
grip_d = 2.0; // how far the scallop cuts into the lower wall

/* ============================== derived ==================================
   These follow from the values above; there should be no need to edit them.
   ======================================================================== */

cell_w = pcb_w + 2 * cell_fit;
cell_d = pcb_d + 2 * cell_fit;
cell_pitch_x = cell_w + cell_gap_x;
cell_pitch_y = cell_d + cell_gap_y;

tray_inner_w = cell_cols * cell_w + (cell_cols - 1) * cell_gap_x + 2 * cell_margin;
tray_inner_d = cell_rows * cell_d + (cell_rows - 1) * cell_gap_y + 2 * cell_margin;

tray_rim_r = max(0.1, tray_r - (lid_wall + lid_fit));
tray_inner_r = max(0.8, tray_rim_r - tray_rim_wall);

tray_rim_ow = tray_inner_w + 2 * tray_rim_wall;
tray_rim_od = tray_inner_d + 2 * tray_rim_wall;

tray_ow = tray_rim_ow + 2 * (lid_wall + lid_fit);
tray_od = tray_rim_od + 2 * (lid_wall + lid_fit);

stand_h = conn_h + conn_fit;
tray_base_z = -(stand_h + tray_floor_t);

tray_shoulder_z = tray_wall_h - lid_overlap;

// Wall thickness of the lower section below the shoulder.
tray_lower_wall_t = (tray_ow - tray_inner_w) / 2;

probe_stack_h = pcb_t + probe_len;
lid_h = probe_stack_h + probe_head - tray_shoulder_z + lid_top_t;
storage_h = stand_h + tray_floor_t + tray_shoulder_z + lid_h;

// Centre and heading of every cell, on the board plane at z = 0.
function cell_transforms() = [
    for (ix = [0 : cell_cols - 1], iy = [0 : cell_rows - 1])
        [ (ix - (cell_cols - 1) / 2) * cell_pitch_x,
          (iy - (cell_rows - 1) / 2) * cell_pitch_y,
          0 ]
];

assert(lid_overlap < tray_wall_h - 1,
       "lid_overlap leaves no lower wall below the shoulder");
assert(tray_shoulder_z > 1,
       "tray_shoulder_z is too close to the board plane");
assert(cell_wall_h > pcb_t + 3,
       "cell_wall_h is too low for the board");
assert(cell_wall_h <= tray_wall_h,
       "cell_wall_h exceeds the tray wall");
assert(eject_d < min(pcb_w, pcb_d) - 2 * pcb_ledge - 2,
       "eject hole is too large for the well");
assert(conn_w + 2 * conn_fit < pcb_d - 2 * pcb_ledge,
       "connector notch eats the whole ledge on that side");
assert(grip_d < tray_lower_wall_t - 1,
       "grip cut is too deep for the wall");
assert(grip_w > 2 * grip_r,
       "grip_w is too narrow for the capsule radius");
