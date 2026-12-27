// Garden Fork. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-90,108,wood,20);B(-104,-24,-86,24,dark,6);B(100,-13,122,13,'#5f9a45',4);S('M116 -48L134 -48L134 48L116 48Z','#7b8696',-24,24);for(const y of [-42,-14,14,42])S(`M130 ${y-7}L192 ${y-6}L214 ${y}L192 ${y+6}L130 ${y+7}Z`,'#a4aebc',y-2,y+3,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[214,0], hand:'handle'});
