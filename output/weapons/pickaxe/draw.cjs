// Pickaxe. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, S, B, R, haft, make} = require('../parts.cjs');

function paint() {
 haft(-98,170,wood,22,'#5a3820');S('M142 -18L178 -18C180 -56 164 -92 126 -116L118 -106C140 -82 146 -54 142 -18Z','#8b96a6',-70,-30);S('M142 18L178 18C180 56 164 92 126 116L118 106C140 82 146 54 142 18Z','#8b96a6',40,88);B(134,-22,186,22,dark,5);R(160,0);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[186,0], hand:'handle'});
