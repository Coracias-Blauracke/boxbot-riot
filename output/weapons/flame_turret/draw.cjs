// Flame Turret. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, grip, S, B, C, R, flame, make} = require('../parts.cjs');

function paint(c) {
 grip();c.save();c.translate(10,-68);c.scale(.62,.62);machine(c);gun(c);c.restore();
}

function machine(c) {
 // What the gun turns on; it covers this.
 B(-16,-12,16,44,dark,4);
 for(const [x,y] of [[-74,86],[74,86]]){line(`M0 30L${x} ${y}`,26);line(`M0 30L${x} ${y}`,14,'#7a5a4a');B(x-20,y-8,x+20,y+12,dark,5,5)}B(-46,18,46,98,'#b8402f',14);line('M-42 44L42 44M-42 76L42 76',5);flame(0,60,1);
}

function gun(c) {
 B(56,-14,112,6,steel,3);S('M104 -20L140 -30L140 22L104 12Z',dark,-18,8);C(0,0,50,'#d8782f');S('M-30 -44L30 -44L38 -26L-38 -26Z',dark,null,0,5);flame(6,2,1.3);R(-34,14,36,14);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[2,8], muzzle:[90,-70], hand:'trigger'}, {machine: [machine, {hold:[0,0], muzzle:[60,0]}], gun: [gun, {hold:[0,0], muzzle:[140,-4]}]});
