// Crowbar. Run from the project root; what it writes is in ../parts.cjs.
const {line, S, make} = require('../parts.cjs');

function paint() {
 S('M-92 -10L-60 -12L140 -11L166 -24L176 -52L204 -44L194 -8L160 12L-60 12L-92 22L-100 6Z','#c23a32',-5,6);S('M176 -52L204 -44L198 -26L170 -34Z','#aab3c1',null,0,5);line('M190 -48L186 -32',4);S('M-92 -10L-74 -11L-74 16L-92 22L-100 6Z','#aab3c1',null,0,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[204,0], hand:'handle'});
