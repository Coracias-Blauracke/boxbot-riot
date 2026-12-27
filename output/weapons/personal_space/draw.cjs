// Personal Space. Run from the project root; what it writes is in ../parts.cjs.
const {ink, line, grip, S, R, make} = require('../parts.cjs');

function paint() {
 grip();S('M66 -88L154 -124L170 -116L170 0L154 8L66 -28Z','#5a6474',-90,-26);S('M170 -100L158 -100L158 -16L170 -16Z',ink,null,0,2);S('M-46 -88L60 -88L74 -74L74 -42L60 -28L-40 -26L-54 -42Z','#e2b02f',-77,-42);S('M-4 -74L30 -74L44 -58L30 -42L-4 -42L-16 -58Z','#c8332f',null,0,5);line('M0 -58L28 -58',7,'#ffffff');R(-36,-70,-36,-42,60,-58);line('M96 -98L96 -18M126 -110L126 -6',6);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[170,-58], hand:'trigger'});
