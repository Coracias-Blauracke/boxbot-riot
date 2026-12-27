// Plasma Cutter. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, R, V, tank, make} = require('../parts.cjs');

function paint() {
 grip();S('M76 -70L142 -62L142 -42L76 -34Z','#8d97a8',-60,-44);S('M140 -62L176 -52L140 -42Z','#ffb0f0',-54,-49,5);S('M-48 -88L60 -88L86 -72L86 -34L60 -26L-40 -26L-54 -42Z','#8b3f7c',-77,-41);tank(-20,-74,48,-42,'#ff8be0',.75,6);B(-8,-116,52,-84,dark,6);V(6,-108,3,16,16,5);R(68,-66,68,-40);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[176,-52], hand:'trigger'});
