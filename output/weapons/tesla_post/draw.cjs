// Tesla Post. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, copper, grip, S, B, bar, C, zap, make} = require('../parts.cjs');

function paint(c) {
 grip();c.save();c.translate(6,-110);c.scale(.62,.62);machine(c);c.restore();
}

function machine(c) {
 B(-58,82,58,108,dark,8);S('M-40 60L40 60L50 86L-50 86Z','#e2b02f',68,80);bar(-12,12,40,56,steel,3);for(const [y,w] of [[62,34],[46,30],[30,26]])B(-w,y-7,w,y+5,copper,5,5);C(0,0,36,'#8fd0ff');zap(0,0,1.5,'#fff3a8');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[2,8], muzzle:[60,-120], hand:'trigger'}, {machine: [machine, {hold:[0,0], muzzle:[40,0]}]});
