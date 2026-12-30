// Cornered Rat. Run from the project root; what it writes is in ../parts.cjs.
const {line, disc, grip, S, C, H, R, make} = require('../parts.cjs');

function paint() {
 grip();H('M-46 -46C-90 -60 -90 10 -60 24',7,'#d98a9a');S('M-46 -74L-20 -94L50 -94L110 -76L162 -56L150 -42L104 -30L-36 -26L-54 -44Z','#7b7480',-80,-42);C(36,-98,20,'#7b7480');disc(38,-97,10,'#d98a9a',4);disc(92,-66,9,'#ff5a4a',4);S('M118 -40L126 -22L132 -40ZM134 -42L142 -26L148 -46Z','#ffffff',null,0,4);disc(158,-56,8,'#d98a9a',4);line('M126 -56L150 -66M126 -52L152 -50',4);R(-32,-62,-32,-42);line('M0 -84L8 -66M16 -86L22 -70',5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[162,-54], hand:'trigger'});
