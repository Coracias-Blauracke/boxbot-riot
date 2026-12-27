// Fire Axe. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-96,176,'#c98a45',20,red);S('M118 -44L176 -40L176 -10L188 8L198 54C170 80 134 78 108 60L122 6L118 -10Z','#c8332f',-24,24);S('M110 52L198 48L198 54C170 80 134 78 108 60Z','#e3e8ef',null,0,5);S('M120 -42L128 -66L150 -42Z','#aab3c1',null,0,5);B(110,-14,184,14,dark,4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[198,0], hand:'handle'});
