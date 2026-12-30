// Grenade Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {dark, deep, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#5b6238',84);grip();S('M42 -30L74 -30L90 34L62 42Z',dark,null,0,5);bar(108,250,-66,16);B(238,-80,256,-52,dark,3,5);bar(100,190,-32,32,'#5c6470',5);B(182,-54,200,-10,'#d08a2c',4,5);
 S('M-48 -90L110 -90L122 -78L122 -44L-40 -28L-54 -42Z','#78824a',-79,-46);B(8,-74,60,-56,deep,3,4);B(-14,-108,70,-92,dark,4,5);B(52,-124,70,-106,dark,3,5);R(-36,-70,-36,-42,104,-60);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[256,-66], hand:'trigger'});
