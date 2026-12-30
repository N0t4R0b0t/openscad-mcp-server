// Replacement gems + coins for Learning Resources "Gem Surprise Treasure Chest"
// Sizes measured from the original parts.
/* [Measured from originals] */
gem_d   = 65;    // widest diameter of the gem
gem_h   = 42;  // table (numbered face) to blunt back tip
coin_d  = 50.3;
coin_t  = 4.6;
/* [Fit] */
clear   = 0.20;  // gap per side between lip and socket; raise if halves won't close
snap    = 0.40;  // bump height; raise = harder to crack open
/* [Output] */
part    = "plate"; // plate, number, dots, coin, coin_half, assembly, section
n       = 4;       // 1..5
/* [Construction] */
wall = 2.4;  sock = 1.6;  lip_t = 1.5;  lip_l = 3;  shoulder = 0.5;
engrave = 0.6;
$fn = 64;

s = gem_d/65;  sz = gem_h/42;
R = gem_d/2;  g = 0.6*sz;  zt = 15*sz;  zc = -27*sz;  rt = 19.3*s;
rc = 7*s;  zb = zc+2.2*sz;  rc2 = 4*s;   // blunt, rounded-off back tip
B = 200;

// ---- brilliant cut as half-spaces [polar angle, azimuth, distance] ----
function thru(r1,z1,r2,z2) = atan2(z1-z2, r2-r1);          // facet through two (r,z) points, crown side
function pl(th,az,r,z) = [th, az, r*sin(th)+z*cos(th)];
th_m = thru(rt,zt,R,g);
th_p = 180 - atan2(-g-zb, R-rc);
rg = R*cos(11.25);
planes = concat(
  [[0,0,zt],[180,0,-zc]],
  [for(k=[0:7])  pl(th_m, k*45, R, g)],
  [for(k=[0:7])  pl(27, 22.5+k*45, rt*cos(22.5), zt)],
  [for(k=[0:15]) pl(th_m+7, 11.25+k*22.5, rg, g)],
  [for(k=[0:15]) pl(90, 11.25+k*22.5, rg, 0)],
  [for(k=[0:15]) pl(th_p-5, 11.25+k*22.5, rg, -g)],
  [for(k=[0:7])  pl(th_p, k*45, R, -g)],
  [for(k=[0:7])  pl(180-atan2(zb-zc, rc-rc2), k*45, rc, zb)]);
module gem(off=0) intersection_for(p=planes)
  rotate([0,p[0],p[1]]) translate([-B/2,-B/2,p[2]-off-B]) cube(B);

// ---- print frame: split plane at z=0, half above it ----
module orient(num) rotate([0,num?90:-90,0]) children();
module sec(o=0) offset(delta=-o) projection(cut=true) orient(true) gem();
module slab(z,o,h=0.01) translate([0,0,z]) linear_extrude(h) sec(o);
module above(z=0) translate([-B/2,-B/2,z]) cube(B);
module coin_space() orient(true) cylinder(d=coin_d+1.2, h=coin_t+0.8, center=true);
module flip(num) if(num) children(); else mirror([1,0,0]) mirror([0,0,0]) children();

// bumps sit on the four long slopes of the lip
module windows(w) for(y=[-1,1]) translate([0,y*17*s,-lip_l/2]) cube([B,w,lip_l*2],center=true);
module ridge(o,h,z,ex=0) hull(){ slab(z-h-ex,o); slab(z-ex,o-h,0.2+2*ex); slab(z+h+ex,o); }

lo = sock+clear;  li = lo+lip_t;
module number_half() difference(){
  union(){
    intersection(){
      orient(true) gem();
      above(0);
      union(){ hull(){ slab(0,lo-shoulder); slab(lo-shoulder,0); } above(lo-shoulder); }
    }
    translate([0,0,-lip_l+0.5]) linear_extrude(lip_l) sec(lo);
    hull(){ slab(-lip_l,lo+0.5); slab(-lip_l+0.5,lo); }
    intersection(){ ridge(lo,snap,-1.6); windows(10*s); }
  }
  intersection(){
    orient(true) gem(wall);
    union(){ above(4); translate([0,0,-B/2]) linear_extrude(B) sec(li); }
  }
  // open the lip below the split plane
  translate([0,0,-lip_l-1]) linear_extrude(lip_l+1.5) sec(li);
  coin_space();
  orient(true) translate([0,0,zt-engrave]) linear_extrude(2) translate([-9*s,0]) scale(1.12*s) digit(n);
}
module dots_half() difference(){
  intersection(){ orient(false) gem(); above(0); }
  orient(false) gem(wall);
  socket_mirror() {
    translate([0,0,-1]) linear_extrude(lip_l+1.4) sec(sock);
    intersection(){ translate([0,0,3.2]) ridge(sock,snap-0.05,-1.6,0.3); translate([0,0,3]) windows(11*s); }
  }
  coin_space();
  orient(false) translate([0,0,zt-engrave]) linear_extrude(2) translate([9*s,0]) scale(s) dots(n);
}
// section of the dots half is the number half's section mirrored in X
module socket_mirror() mirror([1,0,0]) children();

// ---- markings ----
module stroke(p,w=1.9) for(i=[0:len(p)-2]) hull(){ translate(p[i]) circle(d=w,$fn=20); translate(p[i+1]) circle(d=w,$fn=20); }
function arc(cx,cy,r,a,b,k=14) = [for(i=[0:k]) [cx+r*cos(a+(b-a)*i/k), cy+r*sin(a+(b-a)*i/k)]];
module digit(n) {
  if(n==1) stroke([[-0.9,3.4],[1,6.5],[1,-6.5]]);
  if(n==2) stroke(concat(arc(0,3,3.5,165,-35),[[-3.8,-6.5],[4,-6.5]]));
  if(n==3) { stroke(arc(-0.2,3.3,3.2,150,-90)); stroke(arc(-0.2,-3.0,3.5,90,-150)); }
  if(n==4) { stroke([[1.2,6.5],[-3.8,-2.2],[4,-2.2]]); stroke([[2,1.6],[2,-6.5]]); }
  if(n==5) stroke(concat([[3.5,6.5],[-2.6,6.5],[-3.1,1]],arc(-0.2,-2.6,3.9,125,-145)));
}
dot_pos = [[[0,0]], [[0,3.2],[0,-3.2]], [[0,6],[0,0],[0,-6]],
           [[0,4.4],[4.4,0],[0,-4.4],[-4.4,0]],
           [[0,0],[4.3,4.3],[-4.3,4.3],[4.3,-4.3],[-4.3,-4.3]]];
module dots(n) for(p=dot_pos[n-1]) translate(p) circle(d=5.4,$fn=40);

// ---- coin: 16-point sun traced from a photo of the original ----
ck = coin_d/50.3;
rim_w = 2.1;  field = 1.0;  relief = 0.6;   // rim width, recess depth, height of the lines
module ring(r,w) difference(){ circle(r+w/2,$fn=120); circle(r-w/2,$fn=120); }
module sun() offset(r=-1) offset(delta=1)
  polygon([for(i=[0:31]) let(r=i%2?18.7:23.3) [r*sin(i*11.25), r*cos(i*11.25)]]);
module pattern() scale(ck) {
  difference(){ sun(); offset(delta=-0.8) sun(); }
  ring(17.7,0.8);
  for(i=[0:15]) rotate(i*22.5) {
    stroke([[-1.5,18.9],[0,20.5],[1.5,18.9]],0.8);
    rotate(11.25) stroke([[-2.3,16.4],[0,13],[2.3,16.4]],1.1);
  }
}
module blank(t,both) {
  c=0.5;
  if(both) cylinder(d1=coin_d-2*c,d2=coin_d,h=c,$fn=160); else cylinder(d=coin_d,h=c,$fn=160);
  translate([0,0,c]) cylinder(d=coin_d,h=t-2*c,$fn=160);
  translate([0,0,t-c]) cylinder(d1=coin_d,d2=coin_d-2*c,h=c,$fn=160);
}
module face(t) { // raised design on top, recessed inside the rim
  difference(){ children(); translate([0,0,t-field]) cylinder(r=coin_d/2-rim_w,h=5,$fn=160); }
  translate([0,0,t-field-0.2]) linear_extrude(relief+0.2) intersection(){ pattern(); circle(coin_d/2-rim_w+0.2,$fn=160); }
}
// one piece: raised on top, same design engraved underneath
module coin() difference(){
  face(coin_t) blank(coin_t,true);
  translate([0,0,-1]) linear_extrude(1.4) mirror([1,0]) intersection(){ pattern(); circle(coin_d/2-rim_w,$fn=160); }
}
// print two and glue flat backs together: raised on both sides like the original
module coin_half() face(coin_t/2) blank(coin_t/2,false);

module number_print() translate([0,0,lip_l]) number_half();
module assembled() { rotate([0,-90,0]) number_half(); rotate([0,90,0]) dots_half(); }
sp = gem_h/2+4;
if(part=="number") number_print();
if(part=="dots") dots_half();
if(part=="plate") { translate([-sp,0,0]) number_print(); translate([sp,0,0]) dots_half(); }
if(part=="coin") coin();
if(part=="coin_half") coin_half();
if(part=="assembly") assembled();
if(part=="section") intersection(){ assembled(); translate([-B/2,0,-B/2]) cube(B); }
if(part=="clash") intersection(){ rotate([0,-90,0]) number_half(); rotate([0,90,0]) dots_half(); }
if(part=="coinclash") intersection(){ assembled(); translate([0,0,-coin_t/2]) coin(); }
// does the coin pocket cut into the plug lip? (should be empty)
if(part=="lipcut") intersection(){ coin_space(); translate([0,0,-lip_l]) linear_extrude(lip_l) difference(){ sec(lo); sec(li); } }
