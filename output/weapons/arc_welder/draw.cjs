// Arc Welder. Run from the project root; what it writes is in ../parts.cjs.
const {copper, line, grip, S, B, C, H, zap, make} = require('../parts.cjs');

function paint() {
 H('M-44 -44C-92 -40 -88 24 -60 40',11,'#3b4354');grip();S('M74 -66L136 -66L176 -48L190 -52L184 -38L150 -44L74 -44Z',copper,-58,-50);B(-4,-122,70,-82,'#2f3a48',8);B(10,-112,58,-92,'#6fd0a0',4,4);
 S('M-48 -86L66 -86L82 -72L82 -40L66 -26L-40 -26L-54 -42Z','#d8902c',-76,-41);line('M-26 -34L-6 -78M-6 -34L14 -78M14 -34L34 -78',8);C(60,-56,10,'#9fe8ff',4);zap(186,-74,.9,'#c9f2ff');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[190,-54], hand:'trigger'});
