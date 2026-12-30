// Port Gun. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, B, bar, C, R, V, make} = require('../parts.cjs');

function paint() {
 grip();bar(-10,150,-58,30,'#59647e');B(136,-80,156,-36,'#474d5a',4);
 S('M-50 -88L36 -88L36 -26L-40 -26L-56 -42Z','#3d8f86',-76,-41);V(-34,-74,4,11,16);R(-36,-40,20,-40);
 // the shield stands before the hand, bent back at its ends, with a port for the barrel
 S('M34 -146L70 -138L84 -112L84 4L70 30L34 38L46 4L46 -112Z','#d9a441',-96,-8);
 line('M66 -124L66 16',5,'#8a6426');C(65,-58,19,'#474d5a',5);bar(65,112,-58,24,'#8b93a6',4);
 R(60,-104,60,-6,48,-134,48,26);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[156,-58], hand:'trigger'});
