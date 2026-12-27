// Mortar Nest. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, C, pts, round, make} = require('../parts.cjs');

function paint(c) {
 grip();c.save();c.translate(10,-68);c.scale(.62,.62);machine(c);gun(c);c.restore();
}

function machine(c) {
 // What the gun turns on; it covers this.
 B(-16,-12,16,44,dark,4);
 for(const [x,y] of [[-66,74],[0,80],[66,74],[-36,50],[36,50]]){S(pts(round(x,y,10,i=>[(i%5==0||i%5==4)?38:32,i*Math.PI/5])).replace(/Z$/,'Z'),'#a8925e',y-10,y+14,6)}
}

function gun(c) {
 S('M-44 -34L96 -40L96 28L-44 24L-58 -4Z','#6f7e4c',-20,10);B(88,-48,120,36,dark,6);line('M4 -36L4 26M40 -38L40 27',6);C(-24,-4,14,'#d8902c',5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[2,8], muzzle:[78,-70], hand:'trigger'}, {machine: [machine, {hold:[0,0], muzzle:[60,0]}], gun: [gun, {hold:[0,0], muzzle:[120,-6]}]});
