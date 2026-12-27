// Katana. Run from the project root; what it writes is in ../parts.cjs.
const {brass, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-92,2,'#2f3444',20,'#d8463c');B(-102,-12,-88,12,brass,3,5);S('M10 -10C90 -8 166 -18 238 -42L250 -34C180 4 96 14 10 11Z','#b9c3cf',-24,14);S('M10 3C96 5 172 -8 250 -34C182 4 96 14 10 11Z','#f3f6fa',null,0,4);B(0,-24,13,24,brass,4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-40,0], muzzle:[249,-32], hand:'handle'});
