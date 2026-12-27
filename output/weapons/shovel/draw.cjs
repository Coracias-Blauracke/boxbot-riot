// Shovel. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, line, S, B, haft, make} = require('../parts.cjs');

function paint() {
 S('M-116 -26L-92 -26L-92 26L-116 26Z','#c23a32',-10,10);haft(-94,112,wood,20);S('M112 -40L176 -44L206 -26L224 0L206 26L176 44L112 40L104 24L104 -24Z','#7d8a63',-18,20);line('M118 0L188 0',7,'#4f5940');B(94,-15,126,15,dark,4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[224,0], hand:'handle'});
