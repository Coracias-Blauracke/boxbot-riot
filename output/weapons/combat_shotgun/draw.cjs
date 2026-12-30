// Combat Shotgun. Run from the project root; what it writes is in ../parts.cjs.
const {dark, deep, grip, S, B, bar, R, V, drop, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#2f3440',84);grip();bar(84,218,-72,24,'#6b7382');bar(84,196,-44,20,'#525a68');B(104,-58,168,-28,'#a5303a',7);V(118,-52,4,13,18,4);B(204,-90,222,-54,dark,4,5);
 S('M-48 -92L78 -92L92 -80L92 -32L-40 -26L-54 -42Z','#b23a40',-80,-41);B(8,-76,58,-56,deep,3,4);B(-24,-108,62,-92,dark,4,5);R(-36,-72,-36,-42,78,-44);drop(-8,-52,.8,'#ffb3b3');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[222,-72], hand:'trigger'});
