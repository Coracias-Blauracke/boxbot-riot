// Double Barrel. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-60,'#8a4f2c',96);grip('#8a4f2c');bar(50,232,-74,24,'#7c8696');bar(50,232,-50,24,'#66707f');B(224,-90,238,-34,dark,3,5);S('M58 -40L150 -40L142 -18L58 -18Z','#8a4f2c',-34,-22,5);
 S('M-48 -90L48 -90L62 -78L62 -30L-40 -26L-54 -42Z','#a9803e',-79,-41);line('M-30 -88L-44 -108M-6 -88L-20 -108',9);line('M-24 -58C-8 -74 12 -74 26 -58C12 -46 -8 -46 -24 -58',4,'#5f431c');R(-36,-40,46,-76);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[238,-62], hand:'trigger'});
