// Wide Load. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 grip();for(const y of [-114,-86,-58,-30,-2]){bar(90,176,y,20,'#7a8394');B(156,y-13,176,y+13,dark,3,5)}
 S('M-46 -86L44 -92L66 -130L104 -130L104 14L66 14L44 -22L-40 -26L-54 -44Z','#e0a030',-80,-34);
 line('M66 -128L104 -90M58 -108L104 -60M52 -84L104 -32M54 -52L104 -2M58 -20L90 14',9);R(-34,-68,-34,-44,18,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[176,-58], hand:'trigger'});
