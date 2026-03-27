/* ================================================================
   Elecrow CrowPanel 5.0" HMI Enclosure – Standoff Mount Design
   ================================================================
   Front plate carries bosses with M3 heat-set inserts.
   Back plate has plain CSK holes; hardware spans the gap.

   Per-corner hardware:
     M3×5  flat-head screw  (back plate outer face → standoff female end)
     M3×8+6 M-F hex standoff (body 8 mm, male thread 6 mm)
       female end flush with back plate inner face
       male thread through PCB hole → into front boss heat-set insert

   Front boss : hangs from bezel inner face, tip on PCB front face.
   Walls 1 mm everywhere; boss OD 7 mm.

   Print orientation (no supports):
     front_plate – face-down
     back_plate  – outer face down
   ================================================================ */

// RENDER: "both" | "front" | "back"
RENDER     = "both";
PRINT_MODE = false;   // false = assembled preview, true = print-ready flat layout

// ── Board ────────────────────────────────────────────────────
pcb_w  = 137.20;
pcb_h  =  79.90;
pcb_t  =   1.6;
disp_above = 5.5;   // display glass height above PCB front face
comp_below = 6.0;   // tallest component below PCB back face; drives standoff body length

// LCD module bezels (non-active area around the display glass)
lcd_bezel_top    = 3.0;   // mm above active area
lcd_bezel_bottom = 7.0;   // mm below active area
lcd_bezel_side   = 5.0;   // mm on each side

// Viewport: active area with 0 mm margin (tightened 1 mm per side from 110×67)
vp_w  = 108.0;
vp_h  =  65.0;
vp_dx =    0;
// vp_dy = 0 keeps the viewport centred on the PCB centre, giving equal plastic
// frame on all 4 sides.  The LCD active area is ~2 mm off-centre (hardware fact)
// but that cannot be corrected without breaking frame symmetry.
vp_dy =    0;

// PCB mounting holes (from PCB bottom-left corner)
mh_pos = [
    [  3.5,        3.5      ],
    [pcb_w-3.5,    3.5      ],
    [  3.5,       pcb_h-3.5 ],
    [pcb_w-3.5,   pcb_h-3.5 ]
];

// USB-C port on left (–X) wall
usbc_port_w = 9.5;
usbc_port_h = 4.2;
usbc_cy     = pcb_h / 2;
usbc_cz     = pcb_t / 2;

// ── Enclosure ────────────────────────────────────────────────
wall      = 1.0;
side_clr  = 0.9;    // PCB-to-wall clearance (+0.5 mm for components)
bezel_t   = 1.0;
floor_t   = 1.0;    // back plate panel thickness
corner_r  = 3.0;
lip       = 0.8;    // front plate overhangs back plate

// ── Boss / Post dimensions ───────────────────────────────────
front_boss_h  = disp_above;           // 5.5 mm – hangs from bezel inner face
back_boss_h   = comp_below + 0.5;    // 7.6 mm = standoff body length
boss_od       = 7.0;                 // front boss OD
ins_d        = 4.0;   // M3 heat-set insert hole in front boss
ins_h        = 4.5;   // insert depth from front boss free tip

// ── Standoff hex capture boss (back plate inner face) ────────
standoff_af   = 5.0;    // M3 hex standoff body across-flats (measured)
standoff_clr  = 0.25;   // fitment clearance for hex bore
hex_boss_wall = 1.5;    // wall around hex bore
hex_boss_h    = 4.0;    // capture depth — enough to prevent wobble

// ── CSK on back plate outer face (M3 flat-head, 90°) ────────
bp_clr_d   = 3.4;                         // M3 clearance shaft
csk_od     = 6.0;                         // flat-head diameter
csk_cone_h = (csk_od - bp_clr_d) / 2;    // 1.3 mm cone depth (bleeds slightly into boss base)

// ── Wall Mount (IKEA ALFTA hook — vertical keyhole) ──────────
alfta_entry_w =  6.0;   // entry hole width (X, ⊥ slide direction)
alfta_entry_h = 10.0;   // entry hole height (Y, along slide direction)
alfta_track_w =  2.5;   // track width (X, ⊥ slide direction)
alfta_track_l =  6.0;   // track length (Y, slide distance)
alfta_t       =  3.5;   // rim depth (hook is 4 mm; 0.5 mm intentional clearance)
alfta_clr     =  0.2;   // fitment clearance
mount_inset_y = 16.0;   // retention slot centre from top edge

// ── Derived ──────────────────────────────────────────────────
in_w    = pcb_w + 2*side_clr;
in_h    = pcb_h + 2*side_clr;
enc_w   = in_w  + 2*wall;
// enc_h is driven by uniform-bezel constraint, not PCB height.
// bezel_frame = (enc_w - vp_w)/2; enc_h = vp_h + 2*bezel_frame = vp_h + enc_w - vp_w
// (always ≥ in_h + 2*wall since PCB is narrower than the display in this axis)
enc_h   = vp_h + (enc_w - vp_w);
inner_r = max(0.5, corner_r - wall);

frame_z    = back_boss_h + pcb_t + front_boss_h;
wall_depth = frame_z + floor_t + lip;

fit_clr = 0.2;    // back panel clearance per side (0.4 mm total per axis)
bp_w    = in_w - 2*fit_clr;
bp_h    = in_h - 2*fit_clr;
bp_r    = max(0.5, inner_r - fit_clr);

// PCB sits below the enclosure centre so the display's active area
// (which is (lcd_bezel_bottom-lcd_bezel_top)/2 above PCB centre) aligns
// with the viewport (centred in the enclosure → uniform bezel on all sides).
pcb_offset_y = -(lcd_bezel_bottom - lcd_bezel_top) / 2;  // = -2 mm

// Boss centres in PCB-centred coords (align with PCB mounting holes)
post_cx  = pcb_w/2 - 3.5;
post_cy  = pcb_h/2 - 3.5;
post_pos = [[-post_cx,-post_cy],[post_cx,-post_cy],
            [-post_cx, post_cy],[post_cx, post_cy]];

// USB-C Z measured from back plate inner face
usbc_z_from_bp = back_boss_h + usbc_cz;

$fn = 60;

// ================================================================
// Helpers
// ================================================================

module rbox(w, h, d, r=3) {
    rc = min(r, w/2-0.01, h/2-0.01);
    hull() for (x=[rc, w-rc], y=[rc, h-rc])
        translate([x, y, 0]) cylinder(r=rc, h=d);
}
module rbox_c(w, h, d, r=3) { translate([-w/2, -h/2, 0]) rbox(w, h, d, r); }
module ring_c(ow, oh, iw, ih, d, or_=3, ir_=2) {
    difference() {
        rbox_c(ow, oh, d, r=or_);
        translate([0, 0, -0.05]) rbox_c(iw, ih, d+0.1, r=ir_);
    }
}
// Rounded-rectangle USB-C slot — profile matches the port shape.
// Centred at caller origin; extrudes through the left wall in X.
module _usbc_slot() {
    clr = 0.4;   // fitment clearance around port
    w   = usbc_port_w + 2*clr;
    h   = usbc_port_h + 2*clr;
    r   = h / 2;
    len = wall + 2;
    hull() for (dy = [-(w/2 - r), (w/2 - r)])
        translate([-(enc_w/2 + 1), dy, 0])
            rotate([0, 90, 0])
                cylinder(r=r, h=len);
}

// Vertical keyhole for IKEA ALFTA hook:
//   Rounded-rect entry at bottom, narrow track extends upward to retention.
//   Hook head passes through entry, panel drops down → shaft seats in track →
//   head shoulders provide pull-out resistance.
//   Origin = retention centre (top end of track).
module alfta_slot() {
    ew = alfta_entry_w + 2*alfta_clr;   // entry width (X) — loose clearance
    eh = alfta_entry_h + 2*alfta_clr;   // entry height (Y) — loose clearance
    tw = alfta_track_w + 0.2;            // track width (X) — +0.2 mm printer clearance
    r  = min(ew, eh) / 2;               // entry corner radius
    d  = floor_t + 0.2;                 // track depth (panel only)
    de = alfta_t + 0.2;                 // entry depth (panel + rim)

    // Entry hole — cuts through panel AND rim so hook head passes cleanly
    translate([0, -(alfta_track_l + eh/2), 0])
        hull()
            for (dx = [-(ew/2 - r), (ew/2 - r)])
                for (dy = [-(eh/2 - r), (eh/2 - r)])
                    translate([dx, dy, 0]) cylinder(r=r, h=de);

    // Track — rounded capsule overlapping into entry, top end matches hook curve
    hull() {
        translate([0,  0,                         0]) cylinder(r=tw/2, h=d);
        translate([0, -(alfta_track_l + eh/2),    0]) cylinder(r=tw/2, h=d);
    }
}

// U-channel rim on inner face along track — captures hook body extension
// past the panel (alfta_t − floor_t = 1.5 mm), preventing Z-axis wobble.
// Open on entry side (bottom) so the hook can slide in.
module alfta_rim() {
    tw  = alfta_track_w + 0.2;        // match slot track width
    rw  = 1.5;                        // rim wall thickness
    rd  = alfta_t - floor_t;          // rim height (captures hook protrusion)
    tl  = alfta_track_l;
    difference() {
        // Outer box around track
        translate([-(tw/2 + rw), -(tl + rw), floor_t])
            cube([tw + 2*rw, tl + 2*rw, rd]);
        // Inner capsule — rounded top matches hook curve, open on entry side (bottom)
        translate([0, 0, floor_t - 0.1])
            hull() {
                cylinder(r=tw/2, h=rd + 0.2);
                translate([0, -(tl + rw + 0.1), 0]) cylinder(r=tw/2, h=rd + 0.2);
            }
    }
}

// ================================================================
// FRONT BOSS
// Hangs from bezel inner face (Z = wall_depth) downward.
// Free tip contacts PCB front face; heat-set insert opens at tip.
// Caller: translate([px, py, wall_depth - front_boss_h])
// ================================================================

module _front_boss() {
    difference() {
        cylinder(d=boss_od, h=front_boss_h);
        // Heat-set insert from free tip (Z=0 in local coords)
        translate([0, 0, -0.1])
            cylinder(d=ins_d, h=ins_h + 0.1);
    }
}

// ================================================================
// FRONT PLATE
//
// Z = 0                    → back edge (opening)
// Z = wall_depth           → bezel inner face
// Z = wall_depth + bezel_t → front outer face
// ================================================================

module front_plate() {
    union() {
        // Outer shell with cutouts
        difference() {
            rbox_c(enc_w, enc_h, wall_depth + bezel_t, r=corner_r);

            // Cavity open at back — inner dims match PCB, offset for display alignment
            translate([0, pcb_offset_y, -0.1])
                rbox_c(in_w, in_h, wall_depth + 0.1, r=inner_r);

            // Viewport — centred in enclosure for uniform bezel on all 4 sides
            translate([vp_dx - vp_w/2, vp_dy - vp_h/2, wall_depth - 0.1])
                cube([vp_w, vp_h, bezel_t + 0.2]);

            // USB-C cutout — position is PCB-relative (usbc_cy from PCB bottom edge)
            translate([0, pcb_offset_y + (-pcb_h/2 + usbc_cy),
                       lip + floor_t + usbc_z_from_bp - usbc_port_h/2])
                _usbc_slot();
        }

        // Front bosses — PCB-relative coords shifted by pcb_offset_y
        for (p = post_pos)
            translate([p[0], p[1] + pcb_offset_y, wall_depth - front_boss_h])
                _front_boss();
    }
}

// ================================================================
// BACK PLATE
//
// Z = 0       → outer face (recessed by lip inside front plate)
// Z = floor_t → inner face
// Hex capture bosses: floor_t … floor_t + hex_boss_h (hold standoff body)
//
// Assembly per corner:
//   M3×5 flat-head screw (outer face) → CSK → panel → standoff female end
//   Standoff male thread → PCB hole → front boss heat-set insert
//
// Assembled: translate([0, 0, lip])
// ================================================================

// Hex capture boss on back plate inner face.
// Standoff drops in female-end-down; screw from outer face secures it.
// Circumradius of a regular hex with across-flats AF = AF / sqrt(3).
module _hex_standoff_boss() {
    bore_r = (standoff_af + 2*standoff_clr) / sqrt(3);
    outer_r = bore_r + hex_boss_wall;
    difference() {
        cylinder(r=outer_r, h=hex_boss_h);
        translate([0, 0, -0.1])
            cylinder(r=bore_r, h=hex_boss_h + 0.2, $fn=6);
    }
}

module _csk_hole() {
    // Origin at panel outer face (Z=0). CSK cone widens outward (90° included angle).
    translate([0, 0, -0.1])
        cylinder(d1=csk_od, d2=bp_clr_d, h=csk_cone_h + 0.1);
    // Clearance shaft through panel only — standoff female end seats on inner face
    translate([0, 0, csk_cone_h - 0.05])
        cylinder(d=bp_clr_d, h=floor_t + 0.15);
}

module back_plate() {
    difference() {
        union() {
            // Flat panel
            rbox_c(bp_w, bp_h, floor_t, r=bp_r);
            // Hex standoff capture bosses on inner face
            for (p = post_pos)
                translate([p[0], p[1], floor_t])
                    _hex_standoff_boss();

            // ALFTA retaining rim — single centred slot
            translate([0, bp_h/2 - mount_inset_y, 0])
                alfta_rim();

        }

        // CSK + clearance holes through panel (standoff female end seats on inner face)
        for (p = post_pos)
            translate([p[0], p[1], 0]) _csk_hole();

        // Single centred ALFTA hook slot
        translate([0, bp_h/2 - mount_inset_y, -0.1])
            alfta_slot();

    }
}

// ================================================================
// Render
// ================================================================

if (!PRINT_MODE) {
    if (RENDER == "front" || RENDER == "both")
        color("SteelBlue", 0.85) front_plate();
    if (RENDER == "back"  || RENDER == "both")
        color("CadetBlue", 0.85) translate([0, pcb_offset_y, lip]) back_plate();
} else {
    // Print-ready orientation — each part centred on the build plate
    if (RENDER == "front")
        translate([0, 0, wall_depth + bezel_t]) rotate([180, 0, 0]) front_plate();
    else if (RENDER == "back")
        back_plate();
    else {  // "both" — stacked along Y to fit 256×256 mm bed
        spacing_y = enc_h + 15;
        translate([0, 0, wall_depth + bezel_t]) rotate([180, 0, 0]) front_plate();
        translate([0, spacing_y, 0]) back_plate();
    }
}
