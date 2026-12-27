// Claw Hammer. Run from the project root; what it writes is in ../parts.cjs.
const {blue, S, B, R, haft, make} = require('../parts.cjs');

function paint() {
 haft(-78,120,'#d9a14e',20,blue);S('M112 -12L144 -12C146 -38 160 -56 188 -66L176 -78C140 -72 116 -52 112 -12Z','#9aa5b4',-52,-20,5);B(106,-16,150,20,'#8792a2',4);B(98,18,158,46,'#aab3c1',4);R(128,2);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[158,24], hand:'handle'});
