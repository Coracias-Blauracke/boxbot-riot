// Twin Pistols. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, teal, line, grip, S, B, R, make} = require('../parts.cjs');

function paint() {
 B(84,-88,160,-70,steel,3);B(84,-46,160,-28,steel,3);grip();
 B(146,-94,168,-64,dark,4,5);B(146,-52,168,-22,dark,4,5);
 S('M-46 -94L80 -94L94 -84L94 -66L70 -58L94 -50L94 -30L80 -20L-38 -20L-54 -38L-54 -78Z',teal,-82,-36);
 line('M-34 -57L66 -57',5);R(-38,-78,-38,-38,72,-78,72,-38);B(0,-86,50,-70,'#d9efe9',3,4);B(0,-44,50,-28,'#d9efe9',3,4);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[168,-56], hand:'trigger'});
