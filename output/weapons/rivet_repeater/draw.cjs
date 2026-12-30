// Rivet Repeater. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, brass, disc, grip, S, B, R, V, make} = require('../parts.cjs');

function paint() {
 grip();
 B(86,-64,150,-44,steel,3);B(-4,-122,36,-80,dark,5);V(6,-112,3,11,26,4);
 S('M-46 -84L70 -84L92 -72L92 -28L-40 -28L-52 -42Z','#4f7fa8',-73,-42);
 R(-34,-70,-34,-44,76,-68,76,-42);B(4,-68,58,-46,brass,4,5);disc(17,-57,5,ink,0);disc(31,-57,5,ink,0);disc(45,-57,5,ink,0);
 B(118,-70,132,-38,dark,3,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[150,-54], hand:'trigger'});
