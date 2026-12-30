// Trick Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {red, yellow, S, B, R, make} = require('../parts.cjs');

function paint() {
 S('M-22 -32L22 -32L16 44L-28 46L-34 34Z','#3b2f5e',-6,24);
 S('M76 -72L128 -72L140 -96L156 -88L146 -62L172 -62L172 -44L76 -44Z','#8a93a3',-62,-50);
 S('M-46 -84L70 -88L90 -74L90 -38L70 -26L-40 -26L-54 -42Z','#66499c',-75,-41);
 S('M-10 -40L-10 -62L-2 -78L6 -66L16 -80L24 -66L34 -78L40 -62L40 -40Z',yellow,-58,-46,5);B(-14,-44,44,-32,red,3,4);R(-38,-62,76,-58);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[172,-58], hand:'trigger'});
