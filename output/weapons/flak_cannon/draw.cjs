// Flak Cannon. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, grip, S, B, bar, R, V, star, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-64,'#4e5868',74);grip();for(const y of [-84,-44]){bar(80,212,y,26,'#7e8898');B(196,y-19,226,y+19,dark,4,5);V(150,y-9,3,14,18,5)}
 S('M-48 -104L62 -108L88 -94L88 -34L64 -22L-40 -24L-54 -42Z','#5a7189',-90,-40);B(-6,-138,44,-104,brass,5);V(6,-132,3,13,22,4);star(16,-64,23,'#f0c453',8,.5);R(-36,-82,-36,-42,72,-86,72,-40);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[226,-62], hand:'trigger'});
