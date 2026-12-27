// Dragon Breath. Run from the project root; what it writes is in ../parts.cjs.
const {orange, grip, S, B, bar, R, V, flame, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#5a2e24',80);grip('#5a2e24');bar(84,190,-62,34,'#5c6370',5);S('M180 -88L224 -98L214 -78L230 -62L214 -46L224 -26L180 -36Z',orange,-78,-44);B(100,-46,160,-22,'#5a2e24',7);
 S('M-48 -90L78 -90L92 -78L92 -34L-40 -26L-54 -42Z','#c9472c',-79,-41);flame(18,-58,1.5);V(112,-74,4,16,20,4);R(-36,-72,-36,-42,76,-74,76,-44);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[226,-62], hand:'trigger'});
