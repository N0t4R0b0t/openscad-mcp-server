// Assembled view of v17: hook cradles + 33x33 wood block + laptop ghost (MacBook Pro 16" size) (not for printing)
use <v17.scad>

base_angle = 40; front_clr = 15; opening = 130;
width = 15; foot_back = 185; end_wall = 5; wood = 32;
laptop = [355.7, 248.1, 12.7];   // base only
trackpad = [160, 100];       // centred, ~10 mm from the front edge
outer_in = laptop[0] / 4 - width / 2;
block_l = wood + 0.6 + 8;
wood_y = 109.623;   // pocket start + half the play, see echo in v17.scad
wood_len = laptop[0] - 2 * outer_in - 2 * end_wall - 2;

module place() multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) children();

color("SteelBlue") translate([outer_in, 0, 0]) place() cradle();
color("SteelBlue") translate([laptop[0] - outer_in, 0, 0]) mirror([1, 0, 0]) place() cradle();
color("Sienna") translate([outer_in + end_wall + 1, wood_y, 0]) cube([wood_len, wood, wood]);

translate([0, 0, front_clr]) rotate([base_angle, 0, 0]) translate([0, 15, 0]) {   // default laptop seats wedge_l up the incline
    color("Silver", 0.6) cube(laptop);
    color("Red") translate([(laptop[0] - trackpad[0]) / 2, 10, laptop[2]]) cube([trackpad[0], trackpad[1], 0.5]);
    color("Silver", 0.6) translate([0, laptop[1], laptop[2]]) rotate([180 - opening, 0, 0]) cube([laptop[0], 235, 6]);
}
%translate([-40, -60, -2]) cube([laptop[0] + 80, 330, 2]);
