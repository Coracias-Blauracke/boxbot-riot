// Carom Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {cream, line, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 grip();bar(80,162,-56,20);B(142,-74,162,-38,'#d8903a',4,5);
 S('M-46 -86L78 -86L96 -72L96 -40L78 -26L-40 -26L-54 -42Z','#b5503f',-75,-41);
 line('M-26 -44L4 -72L34 -44L70 -74',14);line('M-26 -44L4 -72L34 -44L68 -72',6,cream);S('M58 -82L82 -80L74 -60Z',cream,null,0,4);R(-38,-70,84,-42);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[162,-56], hand:'trigger'});
