// Pocket Turret. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, disc, grip, S, B, R, make} = require('../parts.cjs');

function paint(c) {
 grip();c.save();c.translate(10,-68);c.scale(.62,.62);machine(c);gun(c);c.restore();
}

function machine(c) {
 // What the gun turns on; it covers this.
 B(-16,-12,16,44,dark,4);
 for(const [x,y] of [[-76,84],[76,84],[0,100]]){line(`M0 30L${x} ${y}`,26);line(`M0 30L${x} ${y}`,14,'#7a8494');B(x-20,y-8,x+20,y+12,dark,5,5)}S('M-34 10L34 10L44 46L-44 46Z','#d8902c',18,36);R(-26,30,26,30);
}

function gun(c) {
 B(60,-20,122,8,steel,4);B(112,-26,132,14,dark,4,5);B(-56,-34,68,30,'#8da0b4',12);B(-40,-54,16,-30,'#d8902c',5,5);disc(24,-2,14,'#ff6a57',5);R(-42,-18,-42,14,54,-20,54,16);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[2,8], muzzle:[88,-70], hand:'trigger'}, {machine: [machine, {hold:[0,0], muzzle:[60,0]}], gun: [gun, {hold:[0,0], muzzle:[132,-6]}]});
