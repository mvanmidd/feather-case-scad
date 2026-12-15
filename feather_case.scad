// Parametric Adafruit Feather case with snap-on lid
// ---------------------------------------------------------------
// Shell, snap lid, switch nest and tail hole geometry are taken from
// Adafruit's "Feather Box V2" Fusion 360 model (values read directly
// from the B-Rep). USB port hole and the optional lid reset hole / speaker
// grille are taken from the custom "Thirsty Tree" ESP32 case.
// See README.md for all reference dimensions.
//
// Coordinate frame (assembled):
//   interior cavity = [0, interior_length] x [0, interior_width] x [0, interior_height]
//   z = 0 is the top of the floor, case walls end at z = interior_height,
//   lid plate sits on top of the walls.
//   USB end wall is at x = 0, tail end wall at x = interior_length.
//   On a Feather the JST battery jack is on the +y side when USB is at x=0
//   (components up), so the switch nest goes on the y = 0 wall by default.
// All units mm.

/* [Main] */
// Interior height, floor top to underside of lid
interior_height = 14;
// Interior width (across the board). Auto-widened on the switch side if the switch would hit the board.
interior_width = 35;
// Interior length (along the board)
interior_length = 56;
// Add slide-switch hole + retaining nest
include_switch = false;
// Open-top wire "tail" slot in the end wall opposite USB
tail_hole = false;
// Extend the USB hole into a slot open to the top of the case
usb_port_open_top = false;
// Standoff height above floor
standoff_height = 3;
// Standoff hole diameter (1.83 = M2.5 self-tapping in PLA)
standoff_hole_d = 1.83;
// Reset-button access hole in lid (over USB end of board)
lid_reset_hole = false;
// Speaker grille holes in lid
lid_speaker_grille = false;
// What to render
part = "both"; // [both, case, lid, assembled]

/* [Shell] */
wall = 1.5;              // Adafruit: 1.5 (keeps their snap stiffness)
floor_thickness = 1.5;   // Adafruit: 1.5
lid_thickness = 1.5;     // Adafruit: 1.5
outer_corner_r = 3;      // Adafruit: 3 (plan-view corner radius)
edge_round = 1.5;        // Adafruit: 1.5 (case bottom edges / lid top edges)

/* [Snap lid - Adafruit Feather Box V2] */
snap_tolerance = 0.4;    // lip-to-wall gap (Adafruit "snapTolerances")
lip_height = 2;          // lid lip depth into case
lip_thickness = 1.5;
nub_length = 14;         // Adafruit "nubLength"
nub_depth = 1;           // ridge protrusion from wall / groove depth

/* [Feather board] */
board_length = 50.8;     // 2.0"
board_width = 22.86;     // 0.9"
hole_inset = 2.54;       // 0.1": front (USB-end) holes inset from the USB edge
hole_spacing_length = 45.72;  // 1.8": front holes to rear holes
// Across-width spacing differs by end on ESP32 Feathers (measured from user's case)
hole_spacing_front = 17.78;   // 0.7"  (USB end)
hole_spacing_rear = 18.542;   // 0.73" (non-USB end; classic Feather spec is 17.78)
// Gap from USB-end inner wall to board edge
board_usb_gap = 2.6;
// Shift board in +y from centered
board_y_offset = 0;
standoff_od = 5;
standoff_hole_through = true;

/* [USB port] */
usb_width = 15;
usb_height = 7;
usb_corner_r = 2.35;
// Hole bottom is this far below the standoff top
usb_below_standoff = 1;

/* [Tail hole] */
tail_width = 6;
// Lowest point of the slot, above the floor top
tail_bottom = 5;

/* [Lid reset hole - from custom case] */
// Size along case length
reset_hole_len = 9.5;
// Size across case width
reset_hole_wid = 19;
reset_hole_r = 1;
// Hole center measured from the board's USB-end edge (custom case: 3.96)
reset_hole_from_board_end = 3.96;

/* [Lid speaker grille - from custom case] */
// Hole rows along case length
grille_rows = 6;
// Hole columns across case width
grille_cols = 5;
grille_pitch = 3.175;    // 1/8"
grille_hole_d = 1.83;
// Grille center measured from the board's USB-end edge (custom case: 33.57)
grille_from_board_end = 33.57;

/* [Switch nest - Adafruit Feather Box V2] */
// Switch center, measured from board's USB-end edge (Adafruit: 10.85)
switch_from_board_end = 10.85;
// Which long wall: false = y=0 side (opposite JST), true = y=max side
switch_on_far_wall = false;
switch_hole_w = 6.4;
switch_hole_h = 4.1;
switch_chamfer = 1;      // 45 deg outside chamfer
switch_post_gap = 12.1;  // clear space between posts (switch body length)
switch_post_t = 1.5;
switch_post_depth = 6;
switch_post_h = 4.1;
switch_bar_len = 8.5;    // low back-stop bar
switch_bar_t = 1.5;
switch_bar_h = 1.5;
switch_bar_dist = 6;     // wall to bar
// Switch body depth from inner wall (Adafruit switch model: 6.3)
switch_body_depth = 6.3;
// Required gap between switch body and board edge / board underside
switch_clearance = 0.5;

/* [Hidden] */
// Width of the open-top slot above the USB hole (usb_port_open_top). Narrower than
// the port so the case wall still frames the plug; edit here to change.
usb_slot_width = tail_width;
$fa = 4; $fs = 0.25;
eps = 0.01;
L = interior_length; H = interior_height;
inner_r = max(outer_corner_r - wall, 0);
board_x = board_usb_gap;
switch_center_x = board_x + switch_from_board_end;

// Switch/board clearance: the switch body (switch_body_depth deep, switch_post_h
// tall) sits under the board edge unless the board is lifted clear of it. If it
// would collide, widen the case on the switch side only (board keeps its
// distance from the opposite wall, so JST clearance is unchanged).
board_y_nominal = (interior_width - board_width) / 2 + board_y_offset;
sw_gap_nominal = switch_on_far_wall ? interior_width - board_y_nominal - board_width : board_y_nominal;
sw_needed = switch_body_depth + switch_clearance;
sw_board_overlaps = include_switch && standoff_height < switch_post_h + switch_clearance;
widen = sw_board_overlaps ? max(0, sw_needed - sw_gap_nominal) : 0;
W = interior_width + widen;
board_y = board_y_nominal + (switch_on_far_wall ? 0 : widen);
board_cy = board_y + board_width / 2;
// Front pair at the USB end, rear pair hole_spacing_length further on; each
// pair is centered on the board center line.
standoff_pts = [for (e = [[board_x + hole_inset, hole_spacing_front],
                          [board_x + hole_inset + hole_spacing_length, hole_spacing_rear]])
                for (s = [-1, 1]) [e[0], board_cy + s * e[1] / 2]];
// snap feature x-extents (centered on length)
nub_x0 = L / 2 - nub_length / 2;
groove_x0 = nub_x0 - snap_tolerance;
groove_len = nub_length + 2 * snap_tolerance;

assert(outer_corner_r > edge_round, "outer_corner_r must exceed edge_round");
assert(H > lip_height + 1, "interior_height too small for lid lip");

if (widen > 0)
    echo(str("WARNING: switch would hit the board (board edge ", sw_gap_nominal,
             "mm from switch wall, need ", sw_needed, "mm). Interior width increased from ",
             interior_width, " to ", W, "mm on the switch side."));

// ---------------------------------------------------------------
// helpers

module rrect(x0, y0, x1, y1, r) {
    if (r <= 0) translate([x0, y0]) square([x1 - x0, y1 - y0]);
    else translate([x0 + r, y0 + r]) offset(r = r) square([x1 - x0 - 2 * r, y1 - y0 - 2 * r]);
}

// Rounded box from z0 to z1 with plan corners r and edges rounded by fr
// on the bottom (round_top=false) or top (round_top=true).
module rbox(x0, y0, x1, y1, z0, z1, r, fr, round_top = false) {
    zr = round_top ? z1 - fr : z0 + fr;
    intersection() {
        hull() for (cx = [x0 + r, x1 - r], cy = [y0 + r, y1 - r])
            translate([cx, cy, 0]) {
                translate([0, 0, zr]) rotate_extrude() translate([r - fr, 0]) circle(fr);
                // straight side portion (may be zero-height, e.g. lid where thickness == fr)
                translate([0, 0, round_top ? min(z0, zr) : zr])
                    cylinder(r = r, h = round_top ? max(zr - z0, eps) : max(z1 - zr, eps));
            }
        translate([x0 - 1, y0 - 1, z0]) cube([x1 - x0 + 2, y1 - y0 + 2, z1 - z0]);
    }
}

// Extrude a 2D profile given in (d, z) along x from x0 for len
module prism_x(x0, len) {
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(len) children();
}

// Place children on both long walls; children are modelled for the y=0
// wall with +y pointing into the case.
module both_long_walls() {
    children();
    translate([0, W, 0]) mirror([0, 1, 0]) children();
}

// Place children on the switch wall (same convention as above)
module switch_wall() {
    if (switch_on_far_wall) translate([0, W, 0]) mirror([0, 1, 0]) children();
    else children();
}

// ---------------------------------------------------------------
// Case

// Snap ridge on case inner wall: triangular profile protruding nub_depth,
// spanning the top lip_height of the wall, 45 deg chamfered ends.
module snap_ridge() {
    intersection() {
        prism_x(nub_x0 - 1, nub_length + 2)
            polygon([[-0.2, H - lip_height - 0.2], [0, H - lip_height], [nub_depth, H - lip_height / 2],
                     [0, H], [-0.2, H]]);
        translate([0, 0, H - lip_height - 1]) linear_extrude(lip_height + 2)
            polygon([[nub_x0 - 0.2, -0.2], [nub_x0 + nub_length + 0.2, -0.2],
                     [nub_x0 + nub_length - nub_depth, nub_depth], [nub_x0 + nub_depth, nub_depth]]);
    }
}

module switch_nest() {
    sx = switch_center_x;
    // posts
    for (s = [-1, 1])
        translate([sx + s * (switch_post_gap / 2 + switch_post_t / 2) - switch_post_t / 2, -eps, -eps])
            cube([switch_post_t, switch_post_depth + eps, switch_post_h + eps]);
    // back-stop bar
    translate([sx - switch_bar_len / 2, switch_bar_dist, -eps])
        cube([switch_bar_len, switch_bar_t, switch_bar_h + eps]);
}

module switch_hole() {
    sx = switch_center_x; hw = switch_hole_w / 2; c = switch_chamfer;
    // straight through-cut
    translate([sx - hw, -wall - 1, 0]) cube([switch_hole_w, wall + 1 + eps, switch_hole_h]);
    // 45 deg chamfer on outside face
    hull() {
        translate([sx - hw - c - 0.5, -wall - 0.5, -c - 0.5]) cube([switch_hole_w + 2 * c + 1, eps, switch_hole_h + 2 * c + 1]);
        translate([sx - hw, -wall + c, 0]) cube([switch_hole_w, eps, switch_hole_h]);
    }
}

module usb_hole() {
    z0 = standoff_height - usb_below_standoff;
    y0 = board_cy - usb_width / 2; y1 = board_cy + usb_width / 2;
    r = min(usb_corner_r, usb_width / 2, usb_height / 2);
    translate([-wall - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(wall + 1.5)
        union() {
            rrect(y0, z0, y1, z0 + usb_height, r);
            if (usb_port_open_top)
                translate([board_cy - usb_slot_width / 2, z0 + usb_height / 2])
                    square([usb_slot_width, H - z0 + 5]);
        }
}

module tail_slot() {
    r = tail_width / 2;
    translate([L - 0.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(wall + 1.5)
        hull() {
            translate([board_cy, tail_bottom + r]) circle(r);
            translate([board_cy - r, tail_bottom + r]) square([tail_width, H - tail_bottom + 5]);
        }
}

module case_body() {
    difference() {
        union() {
            difference() {
                rbox(-wall, -wall, L + wall, W + wall, -floor_thickness, H,
                     outer_corner_r, edge_round, round_top = false);
                translate([0, 0, 0]) linear_extrude(H + 1) rrect(0, 0, L, W, inner_r);
            }
            for (p = standoff_pts) translate([p.x, p.y, -eps]) cylinder(d = standoff_od, h = standoff_height + eps);
            both_long_walls() snap_ridge();
            if (include_switch) switch_wall() switch_nest();
        }
        for (p = standoff_pts)
            translate([p.x, p.y, standoff_hole_through ? -floor_thickness - 1 : 0.6])
                cylinder(d = standoff_hole_d, h = standoff_height + floor_thickness + 2);
        usb_hole();
        if (tail_hole) tail_slot();
        if (include_switch) switch_wall() switch_hole();
    }
}

// ---------------------------------------------------------------
// Lid (modelled in assembled position)

// V-groove in lip outer face that receives the case ridge
module snap_groove() {
    t = snap_tolerance; zb = H - lip_height;
    intersection() {
        prism_x(groove_x0 - 2, groove_len + 4)
            polygon([[t - 0.5, zb], [t, zb], [t + nub_depth, zb + lip_height / 2], [t, H], [t - 0.5, H]]);
        translate([0, 0, zb - 1]) linear_extrude(lip_height + 2)
            polygon([[groove_x0 - 0.5, t - 0.5], [groove_x0 + groove_len + 0.5, t - 0.5],
                     [groove_x0 + groove_len - nub_depth, t + nub_depth], [groove_x0 + nub_depth, t + nub_depth]]);
    }
}

// Thickening on lip inner face behind the groove
module lip_pad() {
    d0 = snap_tolerance + lip_thickness - eps;
    translate([0, 0, H - lip_height]) linear_extrude(lip_height + eps)
        polygon([[groove_x0 - nub_depth, d0], [groove_x0 + groove_len + nub_depth, d0],
                 [groove_x0 + groove_len, d0 + nub_depth + eps], [groove_x0, d0 + nub_depth + eps]]);
}

// Optional through-holes in the lid (2D, in case x/y)
module lid_holes_2d() {
    if (lid_reset_hole) {
        cx = board_x + reset_hole_from_board_end;
        rrect(cx - reset_hole_len / 2, board_cy - reset_hole_wid / 2,
              cx + reset_hole_len / 2, board_cy + reset_hole_wid / 2,
              min(reset_hole_r, reset_hole_len / 2, reset_hole_wid / 2));
    }
    if (lid_speaker_grille) {
        cx = board_x + grille_from_board_end;
        for (i = [0 : grille_rows - 1], j = [0 : grille_cols - 1])
            translate([cx + (i - (grille_rows - 1) / 2) * grille_pitch,
                       board_cy + (j - (grille_cols - 1) / 2) * grille_pitch])
                circle(d = grille_hole_d);
    }
}

module lid_body() {
    t = snap_tolerance; li = t + lip_thickness;
    // plate, with optional holes (holes cut the plate only; the lip stays a full ring)
    difference() {
        rbox(-wall, -wall, L + wall, W + wall, H, H + lid_thickness,
             outer_corner_r, edge_round, round_top = true);
        translate([0, 0, H - 1]) linear_extrude(lid_thickness + 2) lid_holes_2d();
    }
    // lip with snap grooves
    difference() {
        union() {
            translate([0, 0, H - lip_height]) linear_extrude(lip_height + eps)
                difference() {
                    rrect(t, t, L - t, W - t, inner_r - t);
                    rrect(li, li, L - li, W - li, inner_r - li);
                }
            both_long_walls() lip_pad();
        }
        both_long_walls() snap_groove();
    }
}

// ---------------------------------------------------------------
// Output

module case_print() translate([wall, wall, floor_thickness]) case_body();
module lid_print()
    translate([wall, W + wall, H + lid_thickness]) rotate([180, 0, 0]) lid_body();

module lid_assembled() translate([wall, wall, floor_thickness]) lid_body();

if (part == "case") case_print();
else if (part == "lid") lid_print();
else if (part == "assembled") { case_print(); color("orange", 0.6) lid_assembled(); }
else if (part == "both") { case_print(); translate([0, W + 2 * wall + 8, 0]) lid_print(); }
