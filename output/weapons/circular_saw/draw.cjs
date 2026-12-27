// Circular Saw. Run from the project root; what it writes is in ../parts.cjs.
const {ink, cream, line, S, R, saw, make} = require('../parts.cjs');

function paint() {
 saw(142,14,68,16);S('M44 -32L78 -60L150 -64L200 -34L214 4L64 4L44 18Z','#e08a2a',-46,-10);S('M-52 -30L44 -40L62 -24L62 10L44 26L-40 26L-58 10Z','#c06f1f',-28,14);S('M-32 -10L22 -14L22 8L-32 10Z',ink,null,0,2);line('M96 -44L140 -48',6,cream);R(182,-20,54,-14);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[210,0], hand:'handle'});
