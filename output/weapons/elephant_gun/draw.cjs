// Elephant Gun. Run from the project root; what it writes is in ../parts.cjs.
const {ink, brass, cream, disc, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-68,'#6d4230',112);B(-150,-88,-132,-18,'#aab0ba',4,5);grip('#6d4230');bar(96,280,-64,52,'#8b94a3',7);S('M270 -96L294 -102L294 -26L270 -32Z',brass,-82,-46);B(96,-46,190,-24,'#6d4230',6);S('M-48 -102L84 -102L104 -86L104 -34L84 -22L-40 -24L-54 -42Z','#8d929c',-86,-40);
 S('M-8 -84C6 -96 44 -94 54 -76L66 -64L66 -42L56 -42L56 -56L48 -60L46 -38L-2 -38L-10 -60Z','#d0d4db',null,0,5);S('M2 -78L26 -78L30 -58L14 -48L0 -62Z','#b0b6c2',null,0,4);disc(42,-72,3.5,ink,0);S('M52 -52L78 -48L56 -44Z',cream,null,0,3);R(-38,-84,-38,-42,88,-84,88,-40);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[294,-64], hand:'trigger'});
