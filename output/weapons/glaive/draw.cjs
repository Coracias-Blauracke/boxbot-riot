// Glaive. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, S, B, C, haft, make} = require('../parts.cjs');

function paint() {
 haft(-120,104,'#5a2f3a',20,brass);C(-120,0,13,brass,5);S('M100 -16L126 -34L160 -26L214 -34L240 -14C224 26 170 50 118 34L100 16Z','#b4becb',-18,18);S('M240 -14C224 26 170 50 118 34L122 24C168 34 208 16 240 -14Z','#f0f4f8',null,0,4);B(90,-18,110,18,dark,4,5);S('M90 14L76 46L92 40L100 52L106 16Z','#d8463c',null,0,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[240,-12], hand:'handle'});
