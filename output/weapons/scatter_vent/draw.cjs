// Scatter Vent. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-60,'#c08a3c',70);grip();
 S('M88 -82L186 -108L210 -104L210 -8L186 -4L88 -30Z','#6a7484',-84,-28);for(const [x,h] of [[112,30],[136,38],[160,46],[184,54]])line(`M${x} ${-56-h*.62}L${x} ${-56+h*.62}`,7);
 S('M-48 -88L84 -88L98 -76L98 -34L84 -26L-40 -26L-54 -42Z','#d0913a',-76,-42);
 B(8,-72,60,-44,dark,4,5);V(20,-66,4,10,16,4);R(-34,-70,-34,-44,82,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[210,-56], hand:'trigger'});
