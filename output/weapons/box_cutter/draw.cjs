// Box Cutter. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, line, S, B, make} = require('../parts.cjs');

function paint() {
 S('M88 -16L140 -20L168 14L88 16Z','#dbe1e9',-8,8);line('M112 -18L120 14M132 -19L142 12',4);S('M-62 -18L-46 -27L84 -24L96 -14L96 16L84 25L-46 26L-62 18Z','#e2b02f',-13,13);B(-20,-12,70,4,dark,3,4);B(26,-17,50,9,red,3,4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[168,0], hand:'handle'});
