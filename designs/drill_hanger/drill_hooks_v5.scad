// Two side hooks v5 for Black+Decker LD120 (under a deep wood shelf).
//
// Each hook drops from the shelf on the WALL side of the drill and reaches toward you,
// under the drill and across its axis, like a coat hook. The drill hangs side-on, chuck
// end up by `tilt`.
//  - REAR hook: its bar crosses under the rear dome just behind the handle. The tilt slides the
//    drill back until the handle rests against the bar.
//  - FRONT hook: carries the chuck collar. Its lower "toe" half sits `trig_gap` in front of
//    the trigger, so a forward bump is stopped by the trigger.
//  - Each bar has a cradle (an arc slightly larger than the housing), so the drill self-centres
//    and can't slide off toward you. To remove it, lift ~8 mm and pull toward you.
// The hooks are separate parts; a thin drilling template sets their spacing.
//
// Frames: drill frame X = axis (0 = rear of housing, +X toward chuck), Z = up from the axis,
// Y = 0 on the drill centre line (+Y = wall side). World = drill frame rotated by `tilt` (chuck up).
// The shelf is the plane z = Zs.
//
// Export: -D part="rear" | "front" | "template".
// PRINT the hooks on their side (YZ profile flat on the bed). For the FRONT hook, put the
// high-X (seat) end down so the lower toe prints on top of it with no overhang. Print the template flat.

/* [Drill - measured / confirmed] */
hous_r      = 29;
handle_rear = 18;
trigger_fr  = 106;
ring_x      = 121;
chuck_tip   = 210;
collar_r    = 25;
chuck_tip_r = 17;
rear_seat_z = -28.5;
dome_c      = hous_r * 0.6;

/* [Hanger] */
tilt      = 15;
trig_gap  = 5;     // toe-to-trigger gap: max forward travel when bumped
rear_x0   = 2;     // rear bar span along the drill axis (ends 2 mm before the handle)
rear_x1   = handle_rear - 2;
seat_len  = 14;    // front seat length (under the collar)
toe_drop  = 2;     // toe cradle clearance below the housing
cradle_r  = 31;    // cradle radius (just larger than the housing)
reach     = 22;    // how far the bar reaches past the centre line toward you
bar_t     = 8;     // bar thickness below the cradle bottom
arm_y0    = hous_r + 4;   // arm inner face (wall side of the drill)
arm_t     = 8;
pad_t     = 6;
pad_front = 21;    // pad reaches this far in front of the arm (over the drill: tension side)
pad_back  = 18;    // ...and this far behind it
top_gap   = 12;    // must exceed the cradle depth so the drill can be lifted out
round_r   = 2;
fillet_r  = 6;
edge_r    = 1.2;
screw_d   = 4.5; head_d = 9;
tpl_t     = 1.2;
pilot_d   = 2.5;

show_drill = false;
part = "both";

$fn = 64;
k = tan(tilt);

function W(p) = [p[0] * cos(tilt) - p[1] * sin(tilt), p[0] * sin(tilt) + p[1] * cos(tilt)];

Zs = max(W([ring_x, hous_r])[1], W([chuck_tip, chuck_tip_r])[1]) + top_gap + pad_t;
zt = Zs - pad_t;
sag = cradle_r - sqrt(cradle_r * cradle_r - reach * reach);   // cradle depth at the tip
arm_y1 = arm_y0 + arm_t;
pad_y0 = arm_y0 - pad_front;
pad_y1 = arm_y1 + pad_back;
screw_ys = [pad_y0 + 9, pad_y1 - 9];

// a bar piece: drill-frame span [a,b] along the axis, cradle bottom at drill-frame z = c
function piece_xc(a, b, c) = W([(a + b) / 2, c])[0];
function piece_zc(a, b, c) = W([(a + b) / 2, c])[1];
function piece_w(a, b) = (b - a) * cos(tilt);

toe_a  = trigger_fr + trig_gap;  toe_b  = ring_x + 1;   toe_c  = -hous_r - toe_drop;
seat_a = ring_x + 1;             seat_b = ring_x + 1 + seat_len; seat_c = -collar_r;

module rounded2d() {
    offset(r = round_r) offset(delta = -round_r)
    offset(r = -fillet_r) offset(delta = fillet_r) children();
}

// YZ profile -> solid along X (0..w) with softened edges
module soft_x(w) {
    minkowski() {
        translate([edge_r, 0, 0]) rotate([90, 0, 90])
            linear_extrude(w - 2 * edge_r) offset(delta = -edge_r) children();
        sphere(r = edge_r, $fn = 10);
    }
}

// bar profile in YZ, local z = 0 at the cradle bottom; includes a stub up into the arm for the fillet
module bar_profile(t = bar_t) {
    rounded2d() difference() {
        union() {
            translate([-reach, -t]) square([arm_y1 + reach, t + sag]);
            translate([arm_y0, -t]) square([arm_t, t + sag + 12]);
        }
        scale([1, 1 / cos(tilt)]) translate([0, cradle_r]) circle(r = cradle_r, $fn = 128);
    }
}

// one sheared bar piece placed in the world
module bar_piece(a, b, c, t = bar_t) {
    w = piece_w(a, b);
    translate([piece_xc(a, b, c), 0, piece_zc(a, b, c)])
        multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [k, 0, 1, 0], [0, 0, 0, 1]])
            translate([-w / 2, 0, 0]) soft_x(w) bar_profile(t);
}

// arm + pad (not sheared), spanning world x0..x1, down to z_bot
module arm_pad(x0, x1, z_bot) {
    translate([x0, 0, 0]) soft_x(x1 - x0) rounded2d() union() {
        translate([arm_y0, z_bot]) square([arm_t, zt - z_bot + 0.01]);
        translate([pad_y0, zt]) square([pad_y1 - pad_y0, pad_t]);
    }
}

module screw_holes(x) {
    for (y = screw_ys) translate([x, y, zt - 1]) {
        cylinder(d = screw_d, h = pad_t + 2, $fn = 24);
        cylinder(d1 = head_d, d2 = screw_d, h = (head_d - screw_d) / 2 + 1, $fn = 24);
    }
}

// hook extents in world X
rear_xc = piece_xc(rear_x0, rear_x1, rear_seat_z);
rear_w  = piece_w(rear_x0, rear_x1);
front_x0 = piece_xc(toe_a, toe_b, toe_c) - piece_w(toe_a, toe_b) / 2;
front_x1 = piece_xc(seat_a, seat_b, seat_c) + piece_w(seat_a, seat_b) / 2;
front_xc = (front_x0 + front_x1) / 2;
// seat thickness that puts its underside on the same sheared plane as the toe's underside
seat_t = bar_t + (piece_zc(seat_a, seat_b, seat_c) - piece_zc(toe_a, toe_b, toe_c))
               - k * (piece_xc(seat_a, seat_b, seat_c) - piece_xc(toe_a, toe_b, toe_c));

module rear_hook() {
    difference() {
        union() {
            bar_piece(rear_x0, rear_x1, rear_seat_z);
            arm_pad(rear_xc - rear_w / 2, rear_xc + rear_w / 2,
                    piece_zc(rear_x0, rear_x1, rear_seat_z) + k * rear_w / 2 + 1);
        }
        screw_holes(rear_xc);
    }
}

module front_hook() {
    difference() {
        union() {
            bar_piece(toe_a, toe_b, toe_c);
            bar_piece(seat_a, seat_b, seat_c, seat_t);   // underside flush with the toe: prints seat-down, no overhang
            arm_pad(front_x0, front_x1, piece_zc(seat_a, seat_b, seat_c) + 2);
        }
        screw_holes(front_xc);
    }
}

module template() {
    x0 = rear_xc - 14; x1 = front_xc + 14;
    y0 = pad_y0 - 2;   y1 = pad_y1 + 2;
    difference() {
        hull() for (x = [x0 + 4, x1 - 4], y = [y0 + 4, y1 - 4]) translate([x, y, 0]) cylinder(r = 4, h = tpl_t);
        for (x = [rear_xc, front_xc], y = screw_ys) translate([x, y, -1]) cylinder(d = pilot_d, h = tpl_t + 2, $fn = 16);
        translate([(x0 + x1) / 2, (screw_ys[0] + screw_ys[1]) / 2, tpl_t - 0.6]) linear_extrude(1)
            text("REAR < > CHUCK", size = 5, halign = "center", valign = "center");
        translate([(x0 + x1) / 2, y0, -1]) cylinder(r = 3, h = tpl_t + 2, $fn = 3);   // notch = your side
    }
}

module drill_proxy() {
    color("orangered", 0.5) rotate([0, -tilt, 0]) {
        hull() {
            translate([dome_c, 0, 0]) sphere(r = hous_r);
            translate([dome_c, 0, 0]) rotate([0, 90, 0]) cylinder(r = hous_r, h = ring_x - dome_c);
        }
        rotate([0, 90, 0]) translate([0, 0, ring_x]) cylinder(r = collar_r, h = 20);
        rotate([0, 90, 0]) translate([0, 0, ring_x + 20]) cylinder(r1 = 22, r2 = chuck_tip_r, h = chuck_tip - ring_x - 20);
        hull() {
            translate([handle_rear, -19, -hous_r - 120]) cube([60, 38, 1]);
            translate([handle_rear, -19, -hous_r + 2]) cube([70, 38, 1]);
        }
        translate([trigger_fr - 22, -10, -hous_r - 40]) cube([22, 20, 42]);
        translate([7, -32, -hous_r - 185]) cube([113, 64, 65]);
    }
}

if (part == "template") template();
else {
    if (part != "front") color("steelblue") rear_hook();
    if (part != "rear")  color("darkorange") front_hook();
    if (part == "both") color("khaki") translate([0, 0, Zs]) template();
    if (show_drill) drill_proxy();
}
echo(seat_t = seat_t, Zs = Zs, sag = sag, rear_xc = rear_xc, front_xc = front_xc, hole_spacing_x = front_xc - rear_xc);
