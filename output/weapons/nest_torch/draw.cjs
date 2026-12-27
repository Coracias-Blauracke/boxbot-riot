// Nest Torch. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, yellow, line, grip, S, B, bar, R, flame, make} = require('../parts.cjs');

function paint() {
 grip();line('M60 -20C70 20 50 24 42 20',10);bar(80,196,-60,18);S('M172 -80L210 -86L220 -74L220 -46L210 -34L172 -40Z',dark,-70,-48);bar(100,176,-36,14,brass,3);flame(222,-60,1.1);
 S('M-48 -90L70 -90L90 -76L90 -36L70 -26L-40 -26L-54 -42Z','#d2672a',-79,-41);B(44,-24,104,34,'#c8482f',12);line('M50 4L98 4',6,yellow);flame(12,-58,1.4);R(-36,-72,-36,-42,72,-74);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[220,-56], hand:'trigger'});
