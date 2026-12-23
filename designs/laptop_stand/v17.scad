// Tilted "open book" laptop stand — v17: hook cradle, wood block 1/3 from the rear, gusseted pocket (print 2x, one mirrored)
// Defaults fit a MacBook Pro 16" (M4); the wedge-shaped hook also grips thinner laptops (see min_t).
// For another laptop, set the [Laptop] parameters.
// The laptop's front edge drops into a hook; the incline only supports the lower half of the base.
// Cradles sit 1/4 of the laptop width in from each side, joined by a 33x33 wood block at the back
// (one roof screw + one end screw per side). Prints lying on its outer face, no supports.

/* [Main] */
base_angle = 40;   // tilt of the laptop base from horizontal
front_clr  = 15;   // height of the laptop's front-bottom edge above the desk
wedge_l    = 15;   // inner part of the hook: the finger underside tapers down toward the end stop
support_l  = 134 + wedge_l;  // incline length: 134 of the 248 mm base, from where the default laptop seats
foot_back  = 185 + wedge_l * cos(base_angle);  // rear end of the foot (stays under the laptop's own footprint)
block_frac = 2/3;  // wood block centre, as a fraction of the cradle length from the front
width      = 15;   // cradle width
foot_w     = 40;   // width of the wood pocket block (only the block is this wide)

/* [Laptop] */
laptop_w   = 355.7;
laptop_t   = 12.7;  // base only (measured), not the 16.8 closed thickness
trackpad_w = 160;  // MacBook Pro 16" trackpad, centred
pad_margin = 3;    // keep the hook finger this far outside the trackpad

/* [Hook] */
tape_t     = 1.5;  // foam tape on the hook floor and under the finger
hook_play  = 0.6;  // extra play on top of laptop + tape
hook_gap   = laptop_t + 2 * tape_t + hook_play; // channel opening
hook_wall  = 4;    // end stop thickness
finger_l   = 10;   // flat part of the finger over the top deck, past the wedge
min_t      = 7;    // thinnest laptop base the wedge still pinches (with tape on both sides)
gap_min    = min_t + 2 * tape_t;   // opening at the end stop
finger_t   = 4;

/* [Frame] */
beam      = 9;
foot_h    = 6;     // height of the foot on the desk
fillet_r  = 2;     // inside corners (hook roots, truss joints)
round_r   = 1.5;   // outside corners (tab tip, hook nose)
contact_r = 1.5;   // round on the edges that touch the laptop
web_top   = 2;     // width of the triangular web bars at the outer face (on the bed); full beam at the inner face
gusset_l  = 25;    // reach of the pocket gussets along the foot
flange    = 8;     // size of the flange on the gusset / pocket wall seam, at the frame end
mirror_it = false; // set true for the second (opposite side) cradle

/* [Wood block] */
wood      = 32;    // square cross-section (actual block is 33: undersized for a snug press fit)
wood_clr  = 0.6;   // total play around the wood
wall      = 4;     // pocket wall thickness
end_wall  = 5;     // closed outer end of the pocket (holds the end screw)
screw_d   = 4.5;   // clearance for #8 / 4 mm wood screws
screw_hd  = 8.5;   // countersink head diameter
side_y    = 24;    // front/rear wall screws: height, clear of the end screw (y = pocket / 2) and the flanges
side_z    = [22, 33]; // front, rear: staggered so they miss the roof screw and each other

/* [Hidden] */
$fn = 48;
u  = [cos(base_angle), sin(base_angle)];    // up the incline
n  = [-sin(base_angle), cos(base_angle)];   // surface normal
P0 = [0, front_clr];                        // laptop front-bottom edge
P1 = P0 + support_l * u;
wv = wedge_l * u + (hook_gap - gap_min) * n;   // wedge face, from the end stop outward
wedge_len = norm(wv);
wh = wv / wedge_len;
pocket  = wood + wood_clr;
block_l = pocket + 2 * wall;
block_h = pocket + wall;

cradle_c = laptop_w / 4;                                   // cradle centre from laptop side
outer_in = cradle_c - width / 2;                           // outer face from laptop side
finger_w = (laptop_w - trackpad_w) / 2 - pad_margin - outer_in;
wood_len = laptop_w - 2 * outer_in - 2 * end_wall - 2;     // 1 mm gap at each end
foot_front = -(P0 - hook_wall * u + (hook_gap + finger_t) * n).x;
assert(gap_min < hook_gap, "wedge would open the wrong way");
block_x = -foot_front + block_frac * (foot_front + foot_back) - block_l / 2;
hole_x  = block_x + wall + pocket / 2;
assert(finger_w > 5, "hook finger would hit the trackpad");
assert(finger_w < width, "finger wider than the cradle");

module bar(p1, p2) {
    hull() { translate(p1) circle(d = beam); translate(p2) circle(d = beam); }
}

module quad(a, b, c, d) polygon([a, b, c, d]);

// fillet inside corners, then round outside corners
module smooth2d() offset(r = round_r) offset(delta = -round_r) offset(r = -fillet_r) offset(delta = fillet_r) children();

module profile2d() {
    // foot
    translate([-foot_front, 0]) square([foot_front + foot_back, foot_h]);
    // incline (lower jaw of the hook)
    quad(P0, P1, P1 - beam * n, P0 - beam * n);
    // end stop of the hook, merged down into the foot. Two hulls: one hull over both would
    // bridge the channel and fill it with a wedge. The upper one stays in front of the stop face.
    hull() {
        quad(P0 - hook_wall * u, P0, P0 + hook_gap * n, P0 + hook_gap * n - hook_wall * u);
        translate([-foot_front, 0]) square([foot_front + 4, foot_h]);
    }
    hull() {
        quad(P0 - beam * n - hook_wall * u, P0 - beam * n, P0, P0 - hook_wall * u);
        translate([-foot_front, 0]) square([foot_front + 20, foot_h]);
    }
    translate([block_x, 0]) square([block_l, block_h]);    // wood pocket block
}

// web bars: [from, to] in the profile plane
T = P1 - beam / 2 * n;
web = [
    [T, [T.x, beam / 2]],                                       // post under the incline tip
    [T, [foot_back - beam / 2, beam / 2]],                      // strut to the rear of the foot
    [[20, beam / 2], P0 + 0.5 * support_l * u - beam / 2 * n],  // front diagonal
];

// triangular gusset in the local (a, z) plane: a is 2D, along the given axis, tapering to the pocket's inner end
module taper2d(a0, a1) polygon([[a0, width - 1], [a1, width - 1], [a1, width], [a0, foot_w]]);

// flange on the seam between a gusset and the pocket wall at x0; dir points away from the wall.
// Tapers to nothing at the pocket's inner end, staying within the gusset's own taper.
module seam_flange(x0, dir) hull() {
    translate([0, 0, width - 1]) linear_extrude(0.01)
        polygon([[x0 - dir, foot_h - 1], [x0 + dir * flange, foot_h - 1], [x0 + dir * flange, foot_h],
                 [x0, foot_h + flange], [x0 - dir, foot_h + flange]]);
    translate([0, 0, foot_w - 0.01]) linear_extrude(0.01)
        polygon([[x0 - dir, foot_h - 1], [x0, foot_h - 1], [x0, foot_h], [x0 - dir, foot_h]]);
}

// stiffen the pocket against side-to-side flex: wedges on the foot, front and rear
module gussets() {
    for (g = [[block_x + 1, block_x - gusset_l], [block_x + block_l - 1, block_x + block_l + gusset_l]])
        translate([0, foot_h, 0]) rotate([90, 0, 0]) linear_extrude(foot_h) taper2d(g[0], g[1]);
    seam_flange(block_x, -1);
    seam_flange(block_x + block_l, 1);
}

// triangular-section bar: web_top wide on the bed (z = 0, outer face), full beam width at z = width (inner face)
module ridge(p1, p2) {
    hull() for (p = [p1, p2]) translate([p.x, p.y, 0]) {
        cylinder(d = web_top, h = 0.01);
        translate([0, 0, width - 0.01]) cylinder(d = beam, h = 0.01);
    }
}

// rounds the two long edges of a face lying in the local XZ plane (material at y < 0),
// from x = x0 to x1, edges at z = 0 and z = w. Stop short of the 2D corner fillets:
// a straight cutter crossing a curved fillet leaves paper-thin slivers.
module edge_round(x0, x1, w) {
    r = contact_r;
    // box overshoots only on the outside (y > 0, past the edge face), never past the arc
    for (e = [[-0.01, r], [w - r, w - r]]) difference() {
        translate([x0, -r, e[0]]) cube([x1 - x0, r + 0.01, r + 0.01]);
        translate([x0 - 1, -r, e[1]]) rotate([0, 90, 0]) cylinder(r = r, h = x1 - x0 + 2);
    }
}

// local frame: origin o, x along a, y along b (2D profile vectors)
module frame(o, a, b) multmatrix([[a.x, b.x, 0, o.x], [a.y, b.y, 0, o.y], [0, 0, 1, 0], [0, 0, 0, 1]]) children();

// finger over the top deck, only on the outer part of the cradle (trackpad clearance).
// Root and finger overlap instead of sharing edges: OpenSCAD 2021's CGAL rejects the touching version.
module finger2d() {
    quad(P0 + (hook_gap - 2) * n - hook_wall * u, P0 + (hook_gap - 2) * n - 0.01 * u,
         P0 + (hook_gap + finger_t) * n - 0.01 * u, P0 + (hook_gap + finger_t) * n - hook_wall * u);
    // underside: wedge from gap_min at the end stop up to hook_gap, then flat for finger_l
    polygon([P0 + gap_min * n - 1 * u, P0 + gap_min * n, P0 + hook_gap * n + wedge_l * u,
             P0 + hook_gap * n + (wedge_l + finger_l) * u, P0 + (hook_gap + finger_t) * n + (wedge_l + finger_l) * u,
             P0 + (hook_gap + finger_t) * n - 1 * u]);
}

module cradle() {
    difference() {
        union() {
            // finger only on the outer part: extrude the outline with it, then the rest without
            linear_extrude(finger_w) smooth2d() union() { profile2d(); finger2d(); }
            translate([0, 0, finger_w]) linear_extrude(width - finger_w) smooth2d() profile2d();
            for (b = web) ridge(b[0], b[1]);
            linear_extrude(foot_w) translate([block_x, 0]) square([block_l, block_h]);
            gussets();
        }
        // pocket: open at the bottom (wood sits on the desk) and on the inner face
        translate([block_x + wall, -1, end_wall]) cube([pocket, pocket + 1, foot_w]);
        // roof screw, inboard of the frame so the driver has a clear path
        translate([hole_x, block_h + 0.01, (width + foot_w) / 2]) rotate([90, 0, 0]) countersunk(wall);
        // end screw through the outer face into the centre of the wood
        translate([hole_x, pocket / 2, -0.01]) countersunk(end_wall);
        // front and rear wall screws, driven along the foot from outside the block
        translate([block_x - 0.01, side_y, side_z[0]]) rotate([0, 90, 0]) countersunk(wall);
        translate([block_x + block_l + 0.01, side_y, side_z[1]]) rotate([0, -90, 0]) countersunk(wall);
        // round every edge the laptop touches: incline, hook end stop, underside of the tab
        frame(P0, u, n) edge_round(fillet_r, support_l + beam, width);
        frame(P0, n, u) edge_round(fillet_r, gap_min - fillet_r, finger_w);
        frame(P0, n, u) translate([0, 0, finger_w]) edge_round(fillet_r, hook_gap - fillet_r, width - finger_w);
        frame(P0 + gap_min * n, wh, [wh.y, -wh.x]) edge_round(fillet_r, wedge_len, finger_w);
        frame(P0 + hook_gap * n + wedge_l * u, u, -n) edge_round(0, finger_l + 1, finger_w);
    }
}

module countersunk(t) {
    translate([0, 0, -1]) cylinder(d = screw_d, h = t + 2);
    cylinder(d1 = screw_hd, d2 = screw_d, h = (screw_hd - screw_d) / 2);
}

echo(str("cradle outer faces sit ", outer_in, " mm in from each laptop side; finger width ", finger_w, " mm"));
echo(str("wedge: pinches laptops from ", min_t, " mm (at the end stop) to ", laptop_t, " mm, ",
          atan((hook_gap - gap_min) / wedge_l), " deg; default laptop seats ", wedge_l, " mm up the incline"));
echo(str("hook opening ", hook_gap, " mm (", laptop_t, " laptop + 2x ", tape_t, " tape + ", hook_play, " play)"));
echo(str("pocket starts at x = ", block_x + wall, ", foot_front = ", foot_front));
echo(str("cut the wood block to ", wood_len, " mm"));

if (mirror_it) mirror([1, 0, 0]) cradle(); else cradle();
