// Feedback Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, B, bar, H, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3a5a56',88);grip();bar(84,236,-58,22,'#8b93a6');B(206,-76,238,-40,'#474d5a',5);
 // a hose that leads from the muzzle back into the body
 H('M196 -40C184 -6 110 -4 82 -28',8,'#f08a5a');
 S('M-48 -92L70 -92L94 -76L94 -40L72 -26L-40 -26L-54 -42Z','#2fb0a0',-80,-41);
 B(-28,-80,50,-40,'#17323a',6,5);line('M-20 -60L-6 -60L2 -72L14 -48L22 -60L42 -60',5,'#ff8fa8');
 B(-10,-114,56,-92,'#474d5a',4,5);V(6,-108,4,12,10);R(70,-72,70,-44,-41,-60);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[238,-58], hand:'trigger'});
