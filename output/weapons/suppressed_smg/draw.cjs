// Suppressed SMG. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, deep, line, grip, S, B, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-66,'#3c4250',58);grip('#3c4250');S('M34 -30L66 -30L74 50L44 56Z',deep,null,0,5);line('M42 34L70 28',4,steel);
 B(92,-76,212,-34,'#5b6474',9);for(const x of [118,148,178])line(`M${x} -73L${x} -37`,5);
 S('M-48 -88L88 -88L98 -76L98 -30L-40 -28L-54 -42Z','#4d6b73',-77,-42);B(0,-72,50,-52,deep,3,4);B(-20,-104,14,-88,dark,4,5);B(66,-102,78,-86,dark,3,5);R(-36,-70,-36,-42,82,-44);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[212,-55], hand:'trigger'});
