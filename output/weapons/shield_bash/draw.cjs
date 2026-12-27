// Shield Bash. Run from the project root; what it writes is in ../parts.cjs.
const {dark, S, B, R, star, make} = require('../parts.cjs');

function paint() {
 B(-34,-12,34,12,dark,5);S('M26 -98L78 -88L112 -44L118 0L112 44L78 88L26 98Z','#5a7fae',-56,48);S('M42 -70L72 -62L92 -30L96 0L92 30L72 62L42 70Z','#3f5f8a',null,0,5);star(66,0,30,'#e2b02f');R(38,-84,38,84,100,-40,100,40);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[118,0], hand:'side'});
