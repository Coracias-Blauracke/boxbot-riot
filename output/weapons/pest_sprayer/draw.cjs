// Pest Sprayer. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, red, line, grip, S, B, bar, R, bug, make} = require('../parts.cjs');

function paint() {
 grip('#4c6a34');bar(76,196,-62,12);S('M186 -78L210 -86L210 -36L186 -46Z',dark,-68,-52);S('M-48 -86L64 -86L80 -72L80 -42L64 -28L-40 -28L-54 -42Z','#5f9a45',-76,-43);B(34,-26,92,42,'#e6d24a',12);bug(63,10,1.7);line('M-52 -58L-98 -58',11);line('M-52 -58L-98 -58',4,steel);B(-112,-78,-96,-38,red,5,5);R(-34,-70,-34,-42,62,-58);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[210,-60], hand:'trigger'});
