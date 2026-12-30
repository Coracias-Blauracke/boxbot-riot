// Machete. Run from the project root; what it writes is in ../parts.cjs.
const {dark, S, B, R, haft, make} = require('../parts.cjs');

function paint() {
 haft(-66,20,'#3f342e',24);R(-46,0,-20,0);S('M18 -20L150 -26L196 -20L212 6L194 34L120 32L18 16Z','#b9c3cf',-10,16);S('M20 12L120 26L196 26L194 34L120 34L18 18Z','#eef2f6',null,0,4);B(8,-24,22,24,dark,3,5);S('M-66 -12L-82 -8L-82 18L-66 12Z','#3f342e',null,0,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-22,0], muzzle:[212,6], hand:'handle'});
