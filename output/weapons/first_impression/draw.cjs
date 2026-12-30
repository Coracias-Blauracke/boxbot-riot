// First Impression. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, line, S, B, bar, make} = require('../parts.cjs');

function paint() {
 S('M-22 -32L22 -32L16 44L-28 46L-34 34Z','#5c2f3a',-6,24);
 bar(80,186,-54,22,'#c9a24a');S('M-46 -82L88 -82L108 -68L108 -36L-40 -26L-54 -42Z','#7f3348',-71,-41);
 S('M-36 -72L-10 -72L2 -60L-10 -42L-36 -42Z',brass,null,0,5);S('M16 -70L84 -70L84 -44L16 -44Z','#f0dfb6',-62,-48,5);line('M26 -57L74 -57',5,'#7f3348');
 B(166,-70,186,-38,brass,5,5);S('M20 -82L30 -98L64 -98L74 -82Z',dark,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[186,-54], hand:'trigger'});
