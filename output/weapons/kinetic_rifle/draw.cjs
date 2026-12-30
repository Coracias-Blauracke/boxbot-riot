// Kinetic Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, line, disc, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3c4658',86);grip();bar(90,250,-56,22,'#7a8494');for(const x of [116,150,184,218])S(`M${x} -76L${x+20} -56L${x} -36L${x-10} -36L${x+8} -56L${x-10} -76Z`,'#4fc0a0',null,0,5);B(244,-72,262,-40,dark,4,5);S('M-48 -90L72 -90L94 -74L94 -38L72 -26L-40 -26L-54 -42Z','#4a6472',-79,-41);disc(18,-58,23,'#e9e3d2',5);line('M18 -58L32 -70',5,red);line('M2 -52L6 -54M18 -76L18 -72M34 -52L30 -54',4);R(-36,-72,-36,-42,74,-58);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[262,-56], hand:'trigger'});
