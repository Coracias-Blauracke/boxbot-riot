// Sledgehammer. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, line, S, B, R, haft, make} = require('../parts.cjs');

function paint() {
 haft(-88,130,wood,22,'#5a3820');S('M112 -62L176 -62L192 -48L192 48L176 62L112 62L96 48L96 -48Z','#707a8a',-40,38);B(90,-20,198,20,'#c23a32',5);line('M108 -46L180 -46M108 46L180 46',5);R(144,0);B(-94,-15,-78,15,dark,4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[192,0], hand:'handle'});
