# Parametric Feather case (OpenSCAD)

`feather_case.scad` is a parametric box for an Adafruit Feather. It has a snap-on lid and these optional features:
- switch nest
- tail slot
- nose slot (same as the tail slot, in the USB end wall)
- reset-button hole in the lid
- speaker grille in the lid

It combines two reference designs found in `inputs/`:

| Source | What we took from it |
|---|---|
| Adafruit **Feather Box V2** (Fusion 360, `inputs/adafruits_fusion360_parametrized_modular/`) | Shell thicknesses, corner and edge radii, **snap lid (exact)**, **switch nest (exact)**, tail-slot shape |
| User's **"Thirsty Tree" ESP32 case** (Tinkercad STLs, `inputs/my_custom_case/`) | Interior size (~35 × 56), USB-C port hole shape, lid reset hole, lid speaker grille |

## Quick use

```sh
openscad -o case.stl -D 'part="case"' feather_case.scad
openscad -o lid.stl  -D 'part="lid"'  feather_case.scad          # already flipped for printing (plate down)
openscad -o both.stl feather_case.scad                            # default part="both": print layout
openscad -D 'part="assembled"' feather_case.scad                  # lid in place, for checking fit (GUI)
openscad -o x.stl -D include_switch=true -D tail_hole=true -D nose_hole=true \
         -D lid_reset_hole=true -D lid_speaker_grille=true feather_case.scad
```
`stl/feather_case_default.stl` and `stl/feather_lid_default.stl` are the current defaults; re-export them when the defaults change. All parameters also show up in the OpenSCAD Customizer.

**Saved presets:** `feather_case.json` holds Customizer parameter sets, which OpenSCAD picks up automatically because the name matches the .scad file. Select one in the Customizer's preset dropdown, or from the CLI: `openscad -p feather_case.json -P "power lights" -o out.stl feather_case.scad`.
- `minimal footprint`: the original defaults (56 × 35 × 14 interior, M2 screw standoffs, 3 high). Every parameter is pinned, so later default changes don't affect it.
- `power lights`: 60 × 35 × 40 interior, tail and nose slots at 20, M2.5 insert standoffs, 17.78 rear spacing. Originally recovered from `../feather_case_for_power_lights.stl`, which was made with an older version (5 OD / 1.83 standoffs, 17.78 rear spacing, 7 tall USB hole, `usb_port_open_top`).

**Shell gotcha (zsh):** `ARGS="-D a=1 -D b=2"; openscad $ARGS` does **not** word-split in zsh. Pass `-D` flags literally or use an array.

## Parameters (main ones)

| Parameter | Default | Notes |
|---|---|---|
| `interior_height` | 24 | Floor top to lid underside. 14 (`minimal footprint`) fits a bare Feather; a stacked wing needs more (the user's wing case was 31.75) |
| `interior_width` | 40 | Across the board. **Auto-widened on the switch side** if the switch would hit the board or a standoff base (an ECHO warning is printed) |
| `interior_length` | 59 | Along the board |
| `include_switch` | false | Adafruit slide-switch hole and nest on a long wall (`switch_on_far_wall` picks the side) |
| `tail_hole` | false | 6 mm open-top slot in the end wall opposite USB. Bottom (round) is 5 mm above the floor top |
| `nose_hole` | false | Same open-top slot as `tail_hole`, but in the USB end wall (`nose_width` 6, `nose_bottom` 5). Centered on the board, so it overlaps the USB hole and continues to the top of the wall. Replaces the earlier `usb_port_open_top` option |
| `standoff_height` | 3.5 | Height above the floor top (= underside of the PCB) |
| `standoff_type` | `m2_insert` | `m2_screw`, `m2_insert` or `m2_5_insert`. Sizes are in the `[Standoff types]` section (table below) |
| `standoff_hole_through` | true | Screw holes go through the floor. For inserts, a screw-clearance hole continues below the insert bore |

**Standoff types** (all have a 45° lead-in chamfer at the top of the hole):

| Type | Hole | OD | Chamfer top Ø | Notes |
|---|---|---|---|---|
| `m2_screw` | 1.88 | 6.5 (straight) | 3.0 | M2 screw threads straight into the plastic. 1.83 (the user's earlier case) was too tight for M2 on their printer; 2.0 was judged too loose |
| `m2_insert` | 3.2 | 7 at top, conical | 3.6 | Bore = insert length (3) + 0.5 = 3.5 deep, then a Ø2.4 screw-clearance hole through the floor |
| `m2_5_insert` | 3.9 | 8 at top, conical | 4.3 | Bore = insert length (4) + 0.5 = 4.5, so with standoffs below 3.4 high (1.5 floor) the bore runs through the floor (ECHO note). Press the insert flush with the top. Ø2.9 clearance applies when the bore is shallower |

- **Insert sizing:** OD ≈ 2 × hole, the usual rule of thumb for heat-set bosses.
- **Taper:** insert standoffs taper outward toward the floor at `insert_standoff_taper_deg` (10° per side), so the base is 8.23 / 9.23 (M2 / M2.5) at the default 3.5 mm height. The taper can merge into a wall; that's fine.
- **Bore depth:** a bore that would leave less than 0.4 mm of floor runs straight through instead, so there's no paper-thin skin.
- **Switch clearance:** with `include_switch`, the case also widens until each standoff base clears the switch body and posts by `switch_clearance` (0.5). With the M2 screw standoffs this already needs ~36.4 wide instead of 35.73; with 3 mm high M2.5 insert standoffs it needs ~40.2. The default M2 inserts fit in the default 40.
| `wall` | 1.5 | Kept at Adafruit's 1.5 **to preserve the snap stiffness**. The user tried 1.2, then chose 1.5 |
| `lid_reset_hole` / `lid_speaker_grille` | false | From the user's lid; positioned relative to the board (see below) |
| `board_usb_gap` | 2.6 | USB-end inner wall to board edge (user's case: 2.54) |
| `board_y_offset` | 0 | Board is centered across the width by default |

## Coordinate frame (assembled, inside the SCAD)

- The interior cavity is `[0,L] × [0,W] × [0,H]`, with **z = 0 at the floor top**. The walls end at z = H, and the lid plate sits on the walls (z = H…H+lid_thickness).
- The **USB end wall is at x = 0**, and the tail end wall is at x = L.
- The Feather sits components-up with its USB end toward x = 0. The **JST battery jack is then on the +y side**, so the switch nest defaults to the **y = 0 wall**, opposite the JST (same as Adafruit's layout).
- The board corner is at `(board_x, board_y)`, and the board center line is at `board_cy`. The USB hole, tail slot, lid holes and standoffs all follow the board position.
- `case_print()` / `lid_print()` move the parts to the print bed (outer corner at the origin, bottom at z = 0). `lid_assembled()` puts the lid in its assembled position, in the same frame as `case_print()`.

Module map:
- Helpers:
  - `rrect` (2D rounded rectangle)
  - `rbox` (rounded box: plan-view corner radius plus a rounded bottom *or* top edge, clipped to its z range)
  - `prism_x`
  - `both_long_walls` / `switch_wall` (mirror children onto the walls; children are modeled for the y = 0 wall with +y pointing inward)
- Case: `snap_ridge`, `switch_nest`, `switch_hole`, `usb_hole`, `end_slot` (used by `tail_slot` and `nose_slot`), `case_body`
- Lid: `snap_groove`, `lip_pad`, `lid_holes_2d`, `lid_body` (holes cut the plate only; the lip stays a complete ring)

---

## Adafruit Feather dimensions

Board facts are from the Adafruit Feather spec page and from the Feather models in Adafruit's Fusion file (Feather 32u4 BLE and Feather OLED Wing). Frame: board corner at the origin, USB end at x = 0, components up.

| Item | Value |
|---|---|
| Board outline | **50.8 × 22.86 mm** (2.0" × 0.9"), the "classic" Feather/Wing size. Mainboards may get longer *away* from the USB end, but the USB side (two holes, pin positions) is fixed |
| PCB thickness | 1.6 (in the Fusion model the PCB is z 3.0…4.6 on 3 mm standoffs) |
| Mounting holes | 4 holes, M2.5 screws. Front pair 2.54 (0.1") from the USB edge; rear pair **45.72** (1.8") further on. Across the width: **front 17.78** (0.7"), **rear 17.78 on the classic spec but 18.542 (0.73") on the ESP32 Feathers** (measured from the user's case; the SCAD uses 18.542). Each pair is centered on the board. Adafruit's box used a 3.2 mm clearance hole. Ours depends on `standoff_type` (see the Standoff types table) |
| Rear spacing by board | **ESP32 Feathers: rear holes are wider apart (18.542) than the front (17.78).** **Older Feathers (e.g. M0, M4, RP2040; the user has several) use 17.78 for both front and rear.** For those boards set `hole_spacing_rear = 17.78` |
| Hole centers | Classic: (2.54, 2.54), (2.54, 20.32), (48.26, 2.54), (48.26, 20.32). ESP32 rear pair: (48.26, 2.049), (48.26, 20.811). Adafruit's box uses 4 mm slots at the far end (x 48.34…52.34) for Feathers with different lengths. SCAD parameters: `hole_inset`, `hole_spacing_length`, `hole_spacing_front`, `hole_spacing_rear` |
| USB connector | Centered across the width at the x = 0 end. micro-USB in the model: x 0…5.6, y 7.6…15.2, 0…2.6 above the PCB top. (User's board, an ESP32 V2, has USB-C, and its cable overmold needs the 15 × 8.5 opening) |
| JST-PH battery jack | On the +y edge, **0.425" (10.8) from the USB end** (model: x 6.67…14.67, y 16.86…22.86), 5.5 tall above the PCB top. Battery plug sticks out past the board edge on that side, which is why the user's case is ~35 wide instead of ~23 + clearance |
| Headers | 16-pin along y ≈ 0…2.5 (x 6.2…46.2; spec: centered 1.0" from the USB edge). 12-pin along y ≈ 20.36…22.86 (x 15.2…46.2; spec: 1.2" from the USB edge). Strips are 0.8" apart |
| Stacked wing | Fusion model: wing PCB underside sits 10.1 above the Feather PCB top (female and male header stack) |
| Slide switch (Adafruit model) | Bounding box 11.7 × 8 × 4.1 including the actuator; body ≈ 6.3 deep from the inner wall |

## Reference 1: Adafruit Feather Box V2 (Fusion 360)

Files: `inputs/adafruits_fusion360_parametrized_modular/Feather_Box_Source/Feather Box V2.{f3z,step}`. When the design is open in Fusion, it can be queried live (see Tools below).

**Fusion user parameters:**
- `caseHeight` = 14
- `caseMarginSides` = 12 (gap from board to side wall)
- `caseShell` = 1.5
- `caseLength` = 68
- `snapTolerances` = 0.4
- `nubLength` = 14
- `tabHole` = 4
- `batHeight` = 10

**Fusion frame:**
- Board: x 0…50.8, y 0…22.86, floor top z = 0
- Cavity: x −3…65, y −12…34.86, z 0…14
- Outer: x −4.5…66.5, y −13.5…36.36, z −1.5…14
- Lid: z 12…15.5

**Bodies:**
- Case component: `case`, `case (no fillet)`, `case [tabs]`, `case [switch]`, `case [switch + tabs]`
- Battery Holder component: 4 variants of a tray that snaps under the case for a 2000 mAh LiPo (60 × 37 × 7.5)
- Topper component: `top (full)`, `top (wing)` (cutout for the OLED wing), `top (header)`

**Geometry we copied (verified by overlaying cross-sections: `reference/verify_*.png`):**

- **Shell:**
  - Walls and floor 1.5.
  - Outer plan-view corner radius 3; inner radius 1.5.
  - Bottom outer edges rounded r 1.5.
- **Lid:**
  - Plate 1.5 thick, covering the full outer footprint; top outer edges rounded r 1.5 (the round takes the whole plate thickness).
  - Lip 2 tall, 1.5 thick, 0.4 gap to the wall. Lip outer corner r = inner wall r − 0.4; inner corners sharp.
- **Snap ridge (on the case):**
  - One on each long inner wall, centered on the length.
  - Triangular profile: protrudes 1.0, occupies the top 2 mm of the wall (z H−2…H), apex at H−1, both faces 45°.
  - Base length 14 (`nubLength`), apex length 12. The ends are 45° in plan view.
- **Snap groove (on the lid lip):**
  - A V-groove in the lip's outer face that matches the ridge profile, offset 0.4.
  - Depth 1 measured from the lip face (apex 1.4 from the wall).
  - Length 14.8 at the lip face, 12.8 at the apex.
  - Behind the groove, the lip's inner face is thickened 1 mm over 14.8 (16.8 at its base, 45° ends) to keep 1.5 of material.
  - When seated: 0.4 clearance all round. The lid can lift 0.4 before the snap engages; inserting it pushes the wall out about 0.6.
- **Tail slot:**
  - End wall opposite USB, centered on the board (y 11.43).
  - 6 wide, semicircle bottom (r 3) with its lowest point 4.5 above the floor top, open to the top.
  - Present in all of Adafruit's case bodies. *We use 5 above the floor (user's spec).*
- **Switch nest** (`case [switch]`, wall at y = −12, the side opposite the JST), centered x = 10.85 (board frame):
  - Wall hole: 6.4 wide × 4.1 tall, from the floor top up.
  - Outside chamfer: 45°, 1 deep, so the outer opening is 8.4 × (−1…5.1). It also cuts into the bottom edge round.
  - Two retaining posts: 1.5 thick, 6 deep from the wall, 4.1 tall, with 12.1 clear between them.
  - Back-stop bar: 8.5 long × 1.5 × 1.5 tall, 6…7.5 from the wall.
  - Adafruit's 12 mm side margin leaves room for the switch; our narrower cases may not, hence the auto-widen. The required board-edge distance is `switch_body_depth` (6.3) + `switch_clearance` (0.5) = 6.8, unless the standoffs lift the board above 4.1 + 0.5. It also must be far enough for every standoff base to clear the switch body and posts (a rectangle 6.3 deep spanning the posts) by 0.5.

**Adafruit features we left out (by request):**
- Floor V-recesses for the battery-holder snaps (x 23.6…38.4 along the long edges).
- Floor hole for the battery wire: 8 × 6, r 1, under the JST.
- `[tabs]` screw-mount ears.
- Standoffs: OD 6.2, Ø3.2 through holes with a 45° countersink underneath, and slotted far-end standoffs.
- A chamfered micro-USB opening with a 2 mm internal boss.

## Reference 2: the user's custom "Thirsty Tree" ESP32 case (Tinkercad)

Files:
- `inputs/my_custom_case/*.stl`
- Screenshots: `case and lid (overhead|perspective).png`

**Units:** the user calls these imperial, but **the STL coordinates are already mm** (designed on a 0.1" grid, so the values are inch multiples). Do not scale by 25.4.

**Case only (STL frame: centered on x/y, long axis along Y, USB end at +Y, z = 0 at the bottom):**
- Outer 39.116 × 59.436 × 33.528; corners rounded; no edge fillets.
- Walls and floor **1.778** (0.07"). Interior **35.56 × 55.88**, floor top z = 1.778. Tall because it held a stacked wing.
- Standoffs: OD 3.56, hole **Ø1.83 through the floor** (meant for M2 screws, but too tight on the user's printer), top 3.3 above the floor top.
  - Circle-fit centers: (±8.890, +22.860) at the USB end and (±9.271, −22.860) at the far end.
  - That is front spacing 17.78 and **rear spacing 18.542 (wider, as on ESP32 Feathers)**, 45.72 apart. The SCAD uses this pattern.
  - The board is centered both ways, 2.54 from each end wall.
- USB hole (+Y wall): rounded rectangle, corner r ≈ 2.35, centered. In that print it was **15.24 wide × 10.16 tall**, bottom 1.27 below the standoff top.
  - The user enlarged it for that project. **Use 15 wide, starting 1 mm below the standoff top.** The user first specified 7 tall, then raised it to **8.5** (`usb_height`); `nose_hole` covers taller needs.
- No snap features. The lid was a friction fit and **too loose**, which is why this design uses Adafruit's snap.

**Lid (in the "Case and Lid" STL at x ≈ +51.3; printed outer face down):**
- Total 2.54: plate 1.778 plus a 0.762 lip.
- Lip outer face is ≈ 0.13 from the walls in length (loose fit).
- Outer face (z = 0 side): text engraved 0.42 deep, mirrored as printed: "THIRSTY TREE?" / "MAY 2026".
- Reading the text the right way up puts the rectangular hole over the USB end. Positions below assume that orientation.
- **Reset-button hole:**
  - Rounded rectangle, r ≈ 1.
  - 19.06 across the width × 9.53 along the length.
  - Spans 1.74…11.27 from the USB inner wall, which is a center **3.96 from the board's USB edge** (`reset_hole_from_board_end`).
- **Speaker grille:**
  - 6 rows (along the length) × 5 columns (across), pitch **3.175** (1/8"), holes **Ø1.83**.
  - Grid center **33.57 from the board's USB edge**, which is 8.17 past the board center toward the tail end (`grille_from_board_end`).
  - Centered across the width.

## Verification done (repeat after changes)

1. **Fit check:** `openscad -D 'part="none"' -o /tmp/o.stl tools/test_overlap.scad`. The mesh volume must be ~0, meaning the case and the seated lid don't intersect. Check it with every option on.
2. **Match Adafruit:** render with `-D interior_length=68 -D interior_width=46.86` (wall 1.5 is the default).
   - The lid volume should be ≈ 5861 mm³, against Fusion's `top (full)` at 5879.7. The difference is faceting of the rounded edges.
   - Outer size must be 71 × 49.86 × 3.5.
   - Snap and switch cross-sections should overlay Adafruit's exactly (shift ours by (−4.5, −13.5, −1.5) to reach Fusion coordinates; for the switch use `switch_from_board_end=10.85`).
3. **Check hole positions:** take cross-sections with `tools/stl_section.py`. Defaults: USB hole y 12.5…27.5, z 2.5…11 (interior frame); tail and nose slots 6 wide from z 5.

## Tools (`tools/`)

- `fmcp.py`: minimal client for the **Fusion 360 MCP server at `127.0.0.1:27182/mcp`**. It is not registered as a Claude Code MCP server, so you talk to it over raw HTTP.
  - It **requires the header `Host: 127.0.0.1:27182`**; otherwise you get "Invalid Host header".
  - Flow: initialize → `Mcp-Session-Id` → notifications/initialized → tools/call.
  - Tools: `fusion_mcp_execute` (featureType `script`, Python Fusion API, `readOnly: true` for inspection), `fusion_mcp_read` (`screenshot`, `apiDocumentation`, …), `fusion_mcp_update` (undo/redo).
  - Don't save or modify the user's Fusion document unless asked.
- `fusion_script.py script.py`: runs a read-only Fusion script (it must define `run(_context: str)`; `print()` output is returned). Examples:
  - `example_fusion_dump_faces.py`: every B-Rep face with its bbox in mm and radius/normal. Fusion internal units are cm, so the script multiplies by 10.
  - `example_fusion_export_stl.py`: exports bodies to STL. **Only visible bodies export**; hidden ones are skipped silently.
- `fusion_screenshot.py out.png [direction]`: screenshot of the Fusion viewport. Passing a direction moves the user's camera.
- `stl.py`: numpy STL loader (binary and ascii) and plane-section helpers. `stl_section.py model.stl out.png z=1 x=0`: plots cross-sections.
  - Needs numpy and matplotlib from the user site-packages. Don't run with `python3 -I`, which hides them.
- `test_overlap.scad`: the case/lid intersection test.

`reference/` contains:
- the raw Adafruit face dumps (plain case and full lid, plus the switch-nest diff)
- the overlay plots proving the snap and switch nest match

Environment: OpenSCAD 2026.10 (`/opt/homebrew/bin/openscad`, Manifold backend, renders in well under a second).

## Ideas / open items

- The lid can go on either way round (it's symmetric). Lid holes assume the USB end matches the board's USB end.
- If the snap ever feels wrong: `snap_tolerance` (0.4) and `nub_depth` (1) control it. The wall must stay 1.5 for Adafruit's feel.
- The engraved lid text from the user's case is not reproduced.
