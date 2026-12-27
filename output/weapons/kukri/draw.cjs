// Kukri. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, line, S, B, C, drop, haft, make} = require('../parts.cjs');

function paint() {
 haft(-70,4,'#7a4a2c',24);C(-72,0,15,'#5a3820',5);S('M10 -15L74 -24L126 -12L182 24L176 44C140 56 100 48 70 20L10 14Z','#aeb8c6',-10,24);S('M68 12C100 34 136 40 182 26L176 44C140 56 100 48 66 20Z','#eef2f6',null,0,4);line('M24 -6L84 -10',5,'#737b8b');drop(140,58,.75,red);B(2,-21,16,21,dark,3,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-28,0], muzzle:[182,26], hand:'handle'});
