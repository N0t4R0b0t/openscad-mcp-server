// v2: back engraved 0.8 mm deep (v1: 0.4) so it survives first-layer squish
// Play-money coins, same size as the toy's originals (50.3 x 4.6 mm)
include <v3.scad>
include <europe_map.scad>
part = "none";          // silence the gem file
/* [Output] */
coin_id = "dollar";     // dollar, euro, euro2, centavos, sun (the v3.scad coin),
                        // esc50, esc100, esc200, quarter, nickel, dime
out     = "coin";       // coin (one piece), front_half, back_half, front2d, back2d

engrave = 0.8;          // back engraving depth; 0.8 = 6 layers at 0.2 first + 0.12
RF = coin_d/2 - rim_w;  // radius of the recessed field
BF = "DejaVu Sans:style=Bold";
module T(s,size,f=BF) text(s,size=size,font=f,halign="center",valign="center");

// ---- lettering along a circle ----
function cw(c) = c==" " ? 0.6 : c=="I" ? 0.55 : c=="1" ? 0.85 : (c=="M"||c=="W") ? 1.25 : 1;
function upto(s,i) = i<=0 ? 0 : cw(s[i-1]) + upto(s,i-1);
module arc_text(s,r,size,span,bottom=false) {
  tot = upto(s,len(s));
  for(i=[0:len(s)-1]) {
    a = ((upto(s,i)+cw(s[i])/2)/tot - 0.5)*span;
    if(bottom) rotate(a)  translate([0,-r]) T(s[i],size);
    else       rotate(-a) translate([0,r])  T(s[i],size);
  }
}
module star(r) polygon([for(i=[0:9]) let(q=i%2?r*0.45:r) [q*sin(i*36), q*cos(i*36)]]);

// ---- Portuguese shield with the five dots ----
module shield(w=7,h=8) difference(){
  hull(){ translate([-w/2,h/2-1]) square([w,1]); translate([0,-h/2+w/2]) circle(w/2,$fn=40); }
  for(p=[[0,0],[-1.8,1.9],[1.8,1.9],[-1.8,-1.9],[1.8,-1.9]]) translate([p[0]*w/7,p[1]*h/8+0.2]) circle(d=1.5*w/7,$fn=24);
}
module castle(w=4) scale(w/4) difference(){
  union(){ translate([-2,-2]) square([4,2.7]);
    for(x=[-2,1.1]) translate([x,0]) square([0.9,1.5]);
    translate([-0.65,0]) square([1.3,2.6]); }
  translate([0,-1.4]) { circle(0.45,$fn=20); translate([-0.45,-1]) square([0.9,1]); }
}

// ==== 50 centavos, bronze type of 1969-1979 ====
module cent_front() {   // value above five ears of wheat
  translate([0,12]) T("50",11);
  translate([0,2.6]) T("CENTAVOS",4.4);
  for(x=[-12.8,-6.4,0,6.4,12.8]) let(b=-sqrt(441-x*x)) translate([x,b]) ear(-2.6-b);
}
module ear(h) {
  n = floor((h-5.5)/2.5);
  translate([-0.45,0]) square([0.9,h-3]);
  for(i=[0:n]) for(m=[-1,1]) translate([0,h-3.6-i*2.5]) rotate(-m*28) translate([0,0]) translate([m*1.0,0]) scale([0.62,1.45]) circle(1,$fn=24);
  translate([0,h-1.4]) scale([0.65,1.4]) circle(1,$fn=24);
}
module cent_back() {    // cross of five shields
  for(p=[[0,0],[8.3,0],[-8.3,0],[0,9.1],[0,-9.1]]) translate(p) shield();
  arc_text("REPVBLICA PORTVGVESA",19.2,3.9,285);
  arc_text("1974",19.2,3.9,44,true);
}

// ==== 1 euro ====
module euro_map() offset(r=0.4) offset(delta=-0.4) intersection(){
  translate([8.2,3.6]) scale(0.62) offset(r=0.5) offset(delta=-0.1) for(p=europe) polygon(p);
  translate([-0.6,-5.6]) square([17.6,20.5]);
  circle(16.4,$fn=100);
}
// [x, where the upper line stops, draw a lower line?]
e_lines = [[-2,-6.6,1],[1.4,9.4,1],[4.8,14.2,1],[8.2,99,1],[11.6,99,0],[15,8,0]];
module euro_front(v="1",x=-12.4,size=23) {
  translate([x,0]) T(v,size);
  for(l=e_lines) let(x=l[0], y=sqrt(20.2*20.2-x*x)) {
    for(m=[-1,1]) translate([x,m*y]) star(1.65);
    if(l[1]<y-2.4) translate([x-0.4,l[1]]) square([0.8,y-2.4-l[1]]);
    if(l[2]) translate([x-0.4,-y+2.4]) square([0.8,y-2.4-12.8]);
  }
  euro_map();
  translate([5.6,-9.6]) T("EURO",4.2);
}
module euro_back() {    // simplified Portuguese side: stars, castles and shields
  for(i=[0:11]) rotate(i*30) translate([0,20.3]) rotate(-i*30) star(2.2);
  for(i=[0:11]) rotate(-i*30-15) translate([0,14]) if(i%2) castle(4.6); else shield(4.9,5.6);
  ring(9.6,0.9);
  translate([0,1.8]) shield(7,8);
  translate([0,-5]) T("PT",3.6);
}

// ==== 1 dollar ====
module dollar_front() {
  arc_text("UNITED STATES OF AMERICA",19.2,3.9,318);
  translate([0,-19.4]) star(2.2);
  translate([0,0.3]) T("$1",16.5);
}
module dollar_back() {  // Liberty's torch
  arc_text("LIBERTY",19,4.3,112);
  arc_text("ONE DOLLAR",19,4.3,140,true);
  for(m=[-1,1],i=[0:1]) rotate(m*(76+i*17-0)) translate([0,19.4]) star(1.9);
  difference(){                                       // flame
    translate([0,5.4]) hull(){ circle(4,$fn=48); translate([0.6,7.6]) circle(0.5); }
    translate([0.3,4.2]) hull(){ circle(1.7,$fn=30); translate([0.5,3.8]) circle(0.4); }
  }
  translate([-5,-0.6]) square([10,1.5]);              // cup and handle
  polygon([[-4,-1.4],[4,-1.4],[2,-4.6],[-2,-4.6]]);
  polygon([[-1.8,-5.4],[1.8,-5.4],[1.1,-13],[-1.1,-13]]);
  for(a=[-80,-56,56,80]) translate([0,5]) rotate(a) translate([-0.5,6.2]) square([1,4]);
}

// ---- shared pieces for the escudos and US coins ----
module ell(a,b,w) difference(){ offset(r=w/2) scale([a,b]) circle(1,$fn=80); offset(delta=-w/2) scale([a,b]) circle(1,$fn=80); }
module wave(x0,x1,amp=0.8,len=5,w=0.9) for(x=[x0:0.5:x1-0.5])
  hull() for(q=[x,x+0.5]) translate([q,amp*sin(q*360/len)]) circle(d=w,$fn=12);
module leaf(l,w) scale([w/l,1]) intersection(){ translate([-l*0.375,l/2]) circle(l*0.625,$fn=60); translate([l*0.375,l/2]) circle(l*0.625,$fn=60); }
module fish() { scale([1,0.5]) circle(3,$fn=40); polygon([[-2.2,0],[-4.6,1.7],[-4.6,-1.7]]); }
module portugal(year) { arc_text("REPUBLICA PORTUGUESA",19.2,3.9,285); arc_text(year,19.2,3.9,44,true); }

// ==== 50 escudos (1986): fish and sea / caravel ====
module esc50_front() {
  translate([0,8.6]) T("50",13.5);
  translate([0,-2.4]) T("ESCUDOS",4.4);
  for(m=[-1,1]) translate([m*6.5,-8.6]) scale([-m,1]) fish();
  translate([0,-13]) wave(-14,14);
  translate([0,-16.6]) wave(-10,10);
}
module esc50_back() {
  portugal("1986");
  polygon([[-11.5,-2.6],[-6.5,-4],[6.5,-4],[11,-2.6],[8.5,-8.4],[-8.5,-8.4]]);      // hull
  difference(){ polygon([[-3.4,-1.4],[4,-1.4],[3.4,8.6],[-2.8,8.6]]);                 // main sail and cross
    translate([0.3,3.6]) { square([1.1,6.4],center=true); square([4.4,1.1],center=true); } }
  polygon([[5.2,-1.4],[10.6,-1.4],[9.4,5.4],[4.9,5.4]]);
  polygon([[-4.7,-1.4],[-11.6,-1.4],[-4.1,6.6]]);
  for(x=[-7,0.3,7.3]) translate([x-0.5,-4.5]) square([1,3.4]);
  translate([-0.2,8.4]) square([1,5]);  translate([0.3,11.4]) polygon([[0,0],[4.4,1],[0,2]]);
  translate([0,-10.8]) wave(-9,9);
  translate([0,-13.8]) wave(-6.5,6.5);
}
// ==== 100 escudos (1989): two-metal ring / armillary sphere ====
module esc100_front() {
  ring(16,0.9);
  T("100",9.2);
  arc_text("ESCUDOS",19.3,4,125,true);
  for(a=[-90:18:90]) rotate(a) translate([0,19.4]) circle(1.2,$fn=30);
}
module esc100_back() {
  portugal("1989"); ring(16,0.9);
  translate([0,1.6]) {
    ring(9.4,1.2); ell(4,9.4,0.9);
    intersection(){ circle(9.4,$fn=80); union(){ rotate(24) square([30,2.4],center=true); for(y=[-5.4,5.4]) translate([0,y]) square([30,0.9],center=true); } }
    translate([0,11.3]) circle(1.3,$fn=30); translate([-0.6,9]) square([1.2,2]);
  }
  translate([-0.7,-11.5]) square([1.4,4]);
  hull(){ translate([-3.6,-12.9]) square([7.2,0.8]); translate([-1.5,-11.4]) square([3,0.8]); }
}
// ==== 200 escudos (1991): two-metal ring / Garcia de Orta's herbs ====
module esc200_front() {
  ring(16,0.9);
  T("200",9.2);
  arc_text("ESCUDOS",19.3,4,125,true);
  for(a=[-84:24:84]) rotate(a) translate([-2.6,19.4]) rotate(-90) leaf(5.4,3.2);
}
module esc200_back() {
  portugal("1991"); ring(16,0.9);
  translate([-0.55,-13.4]) square([1.1,17]);
  for(i=[0:2],m=[-1,1]) translate([0,-10.6+i*4.6]) rotate(-m*62) translate([0,0.4]) leaf(9.4-i*1.4,3.7);
  translate([0,8]) { for(a=[0:60:300]) rotate(a) translate([0,2]) leaf(4.3,2.7); circle(1.2,$fn=30); }
}
// ==== US small change ====
module us_front(v,size) {
  arc_text("UNITED STATES OF AMERICA",19.2,3.9,318);
  translate([0,-19.4]) star(2.2);
  translate([0,0.3]) T(v,size);
}
module quarter_back() {  // eagle
  arc_text("LIBERTY",19,4.3,112);
  arc_text("QUARTER DOLLAR",19,4.1,190,true);
  hull(){ translate([0,3]) circle(2.5,$fn=40); translate([0,-4.5]) circle(1.6,$fn=40); }
  hull(){ translate([0,4]) circle(1.7,$fn=40); translate([0,8.4]) circle(1.7,$fn=40); }
  polygon([[0.6,9.8],[3.8,8.1],[3.5,7],[0.8,7.4]]);                                   // beak
  for(m=[-1,1]) scale([m,1]) {
    hull(){ translate([1.6,3.6]) circle(1.3,$fn=30); translate([12.4,8]) circle(1.2,$fn=30); }
    for(i=[0:4]) let(x=3.9+i*2.15) hull(){ translate([x,3.6+(x-1.6)*0.407]) circle(0.72,$fn=20); translate([x+i*0.12,-3.4+i*0.9]) circle(0.65,$fn=20); }
  }
  for(a=[-24,0,24]) translate([0,-5]) rotate(a) hull(){ circle(0.7,$fn=20); translate([0,-6]) circle(1.05,$fn=20); }
}
module nickel_back() {   // Monticello
  arc_text("MONTICELLO",19,4.1,165);
  arc_text("FIVE CENTS",19,4.1,135,true);
  translate([-14,-8]) square([28,1.3]);  translate([-12.8,-5.8]) square([25.6,1.1]);
  for(m=[-1,1]) scale([m,1]) {
    difference(){ translate([6.6,-3.9]) square([6,5.4]); translate([8.7,-2.9]) square([1.8,3.2]); }
    translate([6.6,2.3]) square([6.6,1.1]);
    for(x=[0.9,3.7]) translate([x,-4.8]) square([1.5,6.4]);
  }
  translate([-5.8,1.4]) square([11.6,1]);
  polygon([[-5.8,3.2],[5.8,3.2],[0,6.4]]);
  difference(){ translate([0,4.6]) circle(5.4,$fn=80); offset(delta=0.9) polygon([[-5.8,3.2],[5.8,3.2],[0,6.4]]); translate([-9,-5]) square([18,9.2]); }
  translate([-0.5,9.6]) square([1,2.4]);
}
module dime_back() {     // torch between olive and oak
  arc_text("E PLURIBUS UNUM",19,3.9,215);
  arc_text("ONE DIME",19,4.1,100,true);
  difference(){
    translate([0,5.6]) hull(){ circle(3.4,$fn=48); translate([0.5,6.4]) circle(0.5); }
    translate([0.2,4.7]) hull(){ circle(1.4,$fn=30); translate([0.4,3]) circle(0.4); }
  }
  translate([-3.8,0]) square([7.6,1.4]);
  polygon([[-2.2,-0.8],[2.2,-0.8],[1.2,-13],[-1.2,-13]]);
  for(m=[-1,1]) scale([m,1]) {
    translate([7.9,-10.5]) square([0.9,15]);
    for(i=[0:3],k=[-1,1]) translate([8.35,-9+i*3.7]) rotate(-k*48) translate([0,0.3])
      if(m<0) leaf(4.6,2.5); else hull(){ translate([0,0.8]) circle(0.6,$fn=20); translate([0,3.1]) circle(1.25,$fn=24); }
    translate([8.35,3.6]) leaf(5,2.2);
  }
}

module front() {
  if(coin_id=="sun") pattern();   // used by the 2D preview only
  if(coin_id=="dollar") dollar_front();   if(coin_id=="euro") euro_front();
  if(coin_id=="euro2") euro_front("2",-11,19);     if(coin_id=="centavos") cent_front();
  if(coin_id=="esc50") esc50_front();     if(coin_id=="esc100") esc100_front(); if(coin_id=="esc200") esc200_front();
  if(coin_id=="quarter") us_front("25¢",10.6); if(coin_id=="nickel") us_front("5¢",15); if(coin_id=="dime") us_front("10¢",10.6);
}
module back() {
  if(coin_id=="sun") pattern();
  if(coin_id=="dollar") dollar_back();    if(coin_id=="euro"||coin_id=="euro2") euro_back();      if(coin_id=="centavos") cent_back();
  if(coin_id=="esc50") esc50_back();      if(coin_id=="esc100") esc100_back();  if(coin_id=="esc200") esc200_back();
  if(coin_id=="quarter") quarter_back();  if(coin_id=="nickel") nickel_back();  if(coin_id=="dime") dime_back();
}
module inside() intersection(){ children(); circle(RF-0.3,$fn=160); }

module raised(t,both) {
  difference(){ blank(t,both); translate([0,0,t-field]) cylinder(r=RF,h=5,$fn=160); }
  translate([0,0,t-field-0.2]) linear_extrude(relief+0.2) inside() children();
}
if(out=="coin" && coin_id!="sun") difference(){
  raised(coin_t,true) front();
  translate([0,0,-1]) linear_extrude(1+engrave) mirror([1,0]) inside() back();
}
if(out=="coin" && coin_id=="sun") difference(){
  face(coin_t) blank(coin_t,true);
  translate([0,0,-1]) linear_extrude(1+engrave) mirror([1,0]) intersection(){ pattern(); circle(coin_d/2-rim_w,$fn=160); }
}
if(out=="front_half") { if(coin_id=="sun") coin_half(); else raised(coin_t/2,false) front(); }
if(out=="back_half")  { if(coin_id=="sun") coin_half(); else raised(coin_t/2,false) back(); }   // both sun halves are the same
if(out=="front2d") { color("#c93") circle(coin_d/2); color("#fd7") translate([0,0,1]) circle(RF); color("#630") translate([0,0,2]) linear_extrude(0.1) inside() front(); }
if(out=="back2d")  { color("#c93") circle(coin_d/2); color("#fd7") translate([0,0,1]) circle(RF); color("#630") translate([0,0,2]) linear_extrude(0.1) inside() back(); }
