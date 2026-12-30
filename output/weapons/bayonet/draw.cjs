// Bayonet. Run from the project root; what it writes is in ../parts.cjs.
const {dark, olive, line, disc, S, B, R, haft, make} = require('../parts.cjs');

function paint() {
 haft(-76,0,olive,26);R(-54,0,-18,0);S('M14 -16L156 -16L210 4L156 15L14 15Z','#aab4c2',-7,6);S('M14 8L160 7L210 4L156 15L14 15Z','#eef2f6',null,0,4);line('M30 -4L142 -4',6,'#6c7686');disc(8,-32,12,dark,6);disc(8,-32,5,'#59606b',4);B(0,-24,16,24,dark,4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-34,0], muzzle:[210,4], hand:'handle'});
