// Poison Dagger. Run from the project root; what it writes is in ../parts.cjs.
const {brass, line, S, C, drop, haft, make} = require('../parts.cjs');

function paint() {
 haft(-62,0,'#4c3a6a',20,'#8fcf4a');C(-68,0,14,'#7ec242',5);S('M4 -34L18 -34L18 34L4 34Z',brass,-14,14,5);S('M18 -17L132 -13L178 4L132 17L18 17Z','#c9d2dc',-5,7);line('M34 0L132 2',5,'#6dbb3a');S('M96 17L132 17L178 4L140 0L118 6Z','#7ed04a',null,0,4);drop(138,32,.8,'#8fe050');
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-26,0], muzzle:[178,3], hand:'handle'});
