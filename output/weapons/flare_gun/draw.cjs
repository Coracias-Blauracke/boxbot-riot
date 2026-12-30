// Flare Gun. Run from the project root; what it writes is in ../parts.cjs.
const {dark, yellow, grip, S, B, R, star, make} = require('../parts.cjs');

function paint() {
 grip('#8d2f37');S('M56 -86L152 -86L166 -76L166 -40L152 -30L56 -30Z','#d8463c',-76,-42);B(146,-94,166,-22,'#f0a93a',5,5);S('M-48 -80L56 -84L70 -70L70 -40L56 -26L-40 -26L-54 -42Z','#e87832',-72,-41);S('M-40 -78L-56 -100L-34 -102L-20 -80Z',dark,null,0,5);star(100,-58,18,yellow,8,.45);R(-30,-56,50,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[166,-58], hand:'trigger'});
