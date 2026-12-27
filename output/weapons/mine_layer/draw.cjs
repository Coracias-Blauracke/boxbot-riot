// Mine Layer. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, C, R, make} = require('../parts.cjs');

function paint() {
 grip();S('M-50 -98L82 -98L100 -76L100 -26L-40 -24L-56 -42Z','#66724f',-84,-42);S('M88 -76L160 -44L160 -22L88 -26Z',dark,-60,-34);
 B(100,-34,176,-14,'#8a9470',5);S('M112 -52L122 -66L156 -66L166 -52L166 -36L112 -36Z','#4c5644',-60,-42);C(139,-66,8,'#ff5a4a',4);
 S('M-28 -98L-16 -116L54 -116L64 -98Z',dark,null,0,5);C(18,-62,22,'#4c5644');C(18,-62,8,'#ff5a4a',4);R(-38,-78,-38,-44,78,-78);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[176,-42], hand:'trigger'});
