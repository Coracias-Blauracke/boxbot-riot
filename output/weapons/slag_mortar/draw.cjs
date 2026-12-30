// Slag Mortar. Run from the project root; what it writes is in ../parts.cjs.
const {ink, line, grip, S, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-42,-56,'#5a4a42',60);grip();S('M54 -112L166 -122L166 -28L54 -36Z','#6b6460',-100,-54);S('M160 -130L190 -130L190 -20L160 -20Z','#4a4644',-108,-44);S('M190 -112L178 -112L178 -38L190 -38Z','#ff9a2e',-96,-54,5);
 line('M76 -92L98 -80L90 -64L116 -58M130 -100L124 -84L144 -74',7,ink);line('M76 -92L98 -80L90 -64L116 -58M130 -100L124 -84L144 -74',4,'#ff8a2e');
 S('M-48 -92L56 -112L72 -98L72 -48L56 -34L-40 -26L-54 -42Z','#a3512f',-84,-44);R(-36,-72,-36,-44,54,-96,54,-50);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[190,-74], hand:'trigger'});
