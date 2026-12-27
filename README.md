# dfrobot-gas-case

> **AI disclosure:** This project was produced by John Romkey's AI assistant
> under his direction — designed, modeled, and documented by AI with human
> review and edit.

Parametric OpenSCAD cases for DFRobot Gravity electrochemical gas sensors
(SEN0465..SEN0476 — they all share the 37 x 32 mm adapter board and the
ø23.5 x 24.5 mm probe). Two designs live in this repo:

1. **Active case** — a vented four-up enclosure for live use, with legs, a
   louvered shroud and a cable port. Comes plain, or with optional
   [retro trim](#retro-trim) in a second colour.
2. **Storage case** — a two-piece box that holds nine sensors board-down with
   their probes facing up. No cables, no ventilation, just protection.

## Active case

The boards lie flat in a 2 x 2 grid on a base plate, with their probes hanging
down through it. Above the plate a snap-on cover protects the electronics;
below it a louvered shroud encloses the probes and keeps them out in moving air
rather than sealed away. The two columns of boards face each other, leaving a
channel up the middle for the Gravity plugs and cabling. Four legs twist into
the floor of the shroud and lift it clear of whatever it is standing on.

![assembly](img/assembly.png)

![exploded](img/exploded.png)

## Parts (active case)

| Part | Qty | Notes |
|---|---|---|
| `base` | 1 | Plate, sensor bays, snap rim, cable port |
| `shroud` | 1 | Louvered box under the plate, honeycomb floor |
| `cover` | 1 | Snaps over the rim, holds the boards down |
| `leg` | 4 | Quarter turn twist lock into the shroud floor |

At the default settings the case is 119.7 x 90.7 mm and stands 65.5 mm tall on
10 mm legs. The probes drop 18.5 mm below the base plate and their faces end up
12 mm above the shroud floor.

## Retro trim

![retro](img/retro.png)

An optional set of atomic age ornaments, printed in a second colour: rocket fins
up the corners of the shroud, starbursts on its walls, pinstripes round the
cover, an emblem on the lid and tapered legs with a contrasting ferrule. It is
all off by default. The trimmed parts fit together just like the plain ones, and
the base plate is the same either way.

### Ready to print files

| Folder | For |
|---|---|
| `3mf/plain/` | The plain case, one colour. Opens in any slicer |
| `3mf/retro/extruder/` | Retro, for slicers whose object list has an **Extruder** column |
| `3mf/retro/filament/` | Retro, for slicers whose object list has a **Filament** column |

The two retro folders hold the same parts. Slicers disagree about how a 3MF
says which piece is which filament, and none of them reads the other kind
properly. If a part comes in all one colour, or as two separate objects, you
have the wrong folder.

Set up two filaments before opening a file. Filament 1 is the body and filament
2 the trim. The files carry no printer or print settings, so yours stay as they
are. Each folder is a complete case, and `leg.3mf` already contains all four
legs. Everything still prints without support.

Filament changes add up in very different ways, going by a test slice at 0.2 mm:

| Part | Filament changes | Why |
|---|---|---|
| `leg` | 2 | The ferrule is simply the bottom of the leg |
| `cover` | about 20 | The emblem is in the first millimetre, then two stripes |
| `shroud` | about 155 | Fins and stars share their layers with the body |

If that is too much waste on the shroud, print `3mf/plain/shroud.3mf` with the
retro cover and legs, or turn off `retro_fins` and keep the stars, which only
span 9 mm of height. The shroud with fins needs about 138 x 109 mm of bed.

### Changing it

The switches are in `src/params.scad`:

| Parameter | Default | |
|---|---|---|
| `retro` | `false` | Master switch |
| `retro_fins` | `true` | Rocket fins, dovetailed into the corners of the shroud |
| `retro_stars` | `true` | Starbursts on the shroud, clear of the louvers and snap tabs |
| `retro_stripes` | `true` | Pinstripes round the cover |
| `retro_legs` | `true` | Tapered legs with a ferrule |
| `retro_emblem` | `"starburst"` | `"starburst"`, `"atom"`, `"rocket"` or `"none"` |

With `retro = true` the OpenSCAD window shows both colours. To get printable
files, let `make` do the two colour export; `RETRO` passes settings along:

```bash
make -B 3mf RETRO='-D retro_emblem=\"atom\" -D retro_fins=false'
```

![retro from above](img/retro_top.png)

The lid vents stop short of the emblem, so the retro lid has less open area. The
louvers and the floor, which are what the probes breathe through, are untouched.

## Ventilation

Electrochemical sensors work by diffusion, so the shroud is as open as it can
be while still being a box.

The walls carry two bands of louvers, split at mid height. The lower band tilts
up on the way in, so it aims incoming air up into the chamber; the upper band
tilts the other way, so its openings face down and out. That gives the chamber
a low intake and a high exhaust rather than one undifferentiated set of holes.
`louver_tilt_lower` and `louver_tilt_upper` are +1 for a slot that climbs going
inwards and -1 for one that falls, so either band can be mirrored on its own.

The floor is a honeycomb, which is the most open pattern that still prints as
one piece and drains. Whole cells only — the border is solid rather than a ring
of half cells that would print as slivers.

![shroud](img/shroud.png)

Two things to know about this arrangement:

- **It will slow the sensors down.** Any enclosure does. The published T90
  figures assume the probe is in open air; expect them to stretch. Raising
  `probe_clear` gives the chamber more height and buys more louvers, at the
  cost of overall height.
- **The upper band can let water track in.** A louver whose opening faces down
  and out necessarily slopes downhill towards the inside, so wind driven rain
  can follow it. The lower band does not have this problem — its channel runs
  uphill, so water would have to climb to get in. That is fine indoors. If this
  ever goes outside, set `louver_tilt_upper = 1` and both bands become weather
  louvers, at the cost of the up/down contrast.

## The channel up the middle

`connectors_inward` rotates the right hand column 180° so all four Gravity
connectors face the centre line, and `bay_gap_x` sets how much room they get.
The budget is two mated plugs nose to nose plus slack for the cable:

```
bay_gap_x (25) = 2 x plug_reach (8) + cable_room (9)
```

![layout](img/layout.png)

`plug_reach` is how far a mated plug stands out past the edge of the board, so
change that if your plugs measure differently, and change `bay_gap_x` to trade
cable room against overall width — every millimetre added to the gap adds one to
the plate. OpenSCAD prints the resulting figures when it renders, and refuses to
build if the gap is too narrow for the plugs alone.

## The cable port

All four sensor cables leave through one opening at the centre of the front
wall, at the bottom of that same channel, so the run out of the case follows
the run between the boards. It is cut from the base rim and the cover skirt
together, so the two halves make one opening at the parting line, and its floor
is the top face of the plate — the cables lie on the plate and run straight
out.

It is sized from two things: wide enough to pass a Gravity connector, so cables
can go in and out already made up, and tall enough at full width to stack the
cables.

```
port_w        (13) = conn_w (11) + port_fit (2)
port_straight  (7) = cable_n (4) x cable_t (1.5) + stack_fit (1)
```

Above the straight part the shoulders come in at 45° for `port_roof` and the
rest of the top is a flat bridge, which keeps both halves printable: in the
base the shoulders hold the bridge up, and the cover, printing upside down,
bridges the opening with its own floor. Measure your cables and set `cable_t`
if they are fatter than 1.5 mm; OpenSCAD prints the resulting opening when it
renders and refuses to build if it eats too far into the rim.

## Building

```bash
make -j4        # everything: STLs into stl/, plain and retro 3MFs into 3mf/
make stl        # just the STLs, plain parts of both designs
make 3mf        # just the 3MFs of the active case
make png        # regenerate the preview renders
```

This needs OpenSCAD, and Python 3 for the 3MFs. No Python packages are required.

Or from the OpenSCAD GUI:

- **Active case** — open `dfrobot_gas_case.scad` and change `part` to
  `assembly`, `layout`, `base`, `shroud`, `cover`, `leg` or `sensor`.
- **Storage case** — open `dfrobot_gas_storage.scad` and change `part` to
  `storage`, `storage_layout`, `tray`, `lid` or `sensor`.

With `print_ready = true` (the default) single parts come out already oriented for
the bed.

## Printing (active case)

Everything prints without support.

- **Base** – flat on the plate, rim upwards.
- **Shroud** – floor down, walls up. Every louver roof is at 45°, the keyholes
  are just shaped holes in the first few layers, and the catches inside the
  skirt are chamfered underneath.
- **Cover** – upside down, lid on the bed, skirt upwards.
- **Leg** – standing on the foot, post upwards. Print four.

Both snap joints want a material with some give; PETG or ABS are happier than
brittle PLA, though PLA works if you print the cover and shroud with three or
more perimeters.

## Assembly (active case)

1. Twist a leg into each corner of the shroud floor: line the two lugs up with
   the notches in the keyhole, push the post up until the lugs clear the floor,
   then turn 90° until it clicks past the detent and comes up against the stop.
   The lugs sit above the floor and the shoulder below it, so the floor is
   trapped between them and the weight of the case goes through the shoulder
   rather than the lock.
2. Drop each sensor into a bay on the base plate, probe first, with its
   connector facing the middle of the case. The four corner guides locate the
   board; there is nothing to screw down.
3. Plug the Gravity cables in and lay them along the central channel, then
   stack all four together where they turn towards the front wall.
4. Press the base plate down into the top of the shroud. Its bottom edge pushes
   the six catches out of the way and they snap into the groove that runs right
   round the plate.
5. Feed the stack of cables out through the port in the front wall.
6. Push the cover on until its catches click.

Both snap joints have a 45° chamfer on the retaining face, so they come apart
again with a firm pull rather than being permanent.

## Storage case

Nine sensors in a 3 x 3 grid, each lying board-down with its probe facing up.
Each cell has a raised ledge round the edge with a well below for the Gravity
connector on the underside of the board, so the boards sit level. A removable
lid slides over the rim and lands on a shoulder; there are no catches, just a
snug friction fit. Round eject holes in the floor let you push a sensor up from
below, and thumb scallops cut into the lower wall on the short sides expose the
lid edge so you can push it off.

![storage](img/storage.png)

![storage exploded](img/storage_exploded.png)

### Parts (storage case)

| Part | Qty | Notes |
|---|---|---|
| `tray` | 1 | Floor, nine cells, rim, eject holes, grip scallops |
| `lid` | 1 | Plain shell, slides over the rim |

At the default settings the tray is 134.5 x 119.5 mm, each cell is 38 x 33 mm,
the tray wall is 9 mm tall with 7 mm cell ribs, the board standoff is 7.1 mm,
the lid is 27 mm deep, and the closed box is 40.5 mm tall.

### Printing (storage case)

Both parts print without support.

- **Tray** — floor down, walls up.
- **Lid** — upside down, top on the bed, skirt upwards.

### Assembly (storage case)

1. Drop each sensor into a cell, board down, probe up. The ledge carries the
   board while the connector hangs in the well below.
2. Slide the lid down over the rim until it seats on the shoulder.
3. To remove a sensor, poke up through the eject hole underneath. To remove
   the lid, push up on the exposed edge at the thumb scallops on either short
   side.

## Dimensions and where they came from

The board outline (37 x 32 mm) is from the DFRobot wiki spec table, and the
probe (ø23.5 x 24.5 mm) is from the electrochemical module datasheet. DFRobot's
published dimension drawing is a CAD export with no usable numbers on it, so
some things are guesses that you should check against a real board before
committing to a print:

- **`probe_off_x` / `probe_off_y`** — the probe is assumed centred on the
  board. If yours is offset, measure it and set these. The two columns are
  mirrored, so the holes will follow.
- **`pcb_under_h`** — how much room the underside of the board needs so it sits
  flat on its shelf. Currently 1.5 mm.
- **`conn_*` and `plug_reach`** — the connector and plug are eyeballed from a
  4-pin PH2.0 pair. They set the width of the central channel in the active
  case, and in the storage tray `conn_h` plus `conn_fit` sets the board
  standoff and connector well depth — measure your board and adjust if the
  boards do not sit level.

The boards each have four mounting holes, which this design does not use; the
cover's hold-down posts capture the boards by their corners instead. That keeps
the design tolerant of not knowing exactly where the holes are.

## Layout of the source

| File | Contents |
|---|---|
| `dfrobot_gas_case.scad` | Active case entry point and part selector |
| `dfrobot_gas_storage.scad` | Storage case entry point and part selector |
| `src/params.scad` | Sensor dimensions shared by both designs |
| `src/storage_params.scad` | Storage case layout and fit parameters |
| `src/util.scad` | Generic geometry helpers |
| `src/features.scad` | Active case placement, snap joints, cable port |
| `src/base_plate.scad` | Base plate |
| `src/shroud.scad` | Shroud, louvers, honeycomb, leg locks |
| `src/cover.scad` | Cover |
| `src/leg.scad` | Leg |
| `src/retro.scad` | Optional second colour trim |
| `tools/pack3mf.py` | Packs one STL per colour into a 3MF |
| `src/storage_tray.scad` | Storage tray |
| `src/storage_lid.scad` | Storage lid |
| `src/storage_assembly.scad` | Storage assembly and layout views |
| `src/sensor_module.scad` | Stand-in sensor for the assembly views |
| `src/assembly.scad` | Active case assembly view |
| `src/layout_view.scad` | Active case plan view with the cover off |

Each entry point pulls its files into a single scope. Sensor dimensions in
`src/params.scad` propagate to both designs. For the active case, most of the
interesting knobs are the grid (`cols`, `rows`, `bay_gap_*`, `connectors_inward`),
the fits (`pcb_fit`, `probe_fit`, `skirt_fit`, `plate_fit`, `lock_fit`), the
heights (`probe_clear`, `leg_h`, `pcb_headroom`), the cable port (`cable_t`,
`cable_n`, `port_side`) and the two sets of louver and snap parameters. For
storage, see `cell_*`, `tray_*`, `lid_*`, `eject_*` and `grip_*` in
`src/storage_params.scad`.

## Not done yet

- **Carrier board.** The Gravity/Qwiic carrier is not modelled and lives
  outside the case for now, which is why all four cables run out through the
  front wall. If it should move inside, the obvious home is the central
  channel, either lying in the bottom of it or on standoffs above the cables,
  and the cable port then goes back to being a single Qwiic pigtail.
- Nothing restrains the cables in the channel or at the port yet — no comb,
  clips, strain relief or tie-down points.
- The cover vents are decorative more than functional. The probes breathe
  through the shroud, not through the lid, and the space above the boards is
  sealed off from the space below them by the plate.
