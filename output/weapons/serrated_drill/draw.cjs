// Serrated Drill. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, S, B, R, make} = require('../parts.cjs');

function paint() {
 B(-54,-34,54,30,'#b63c33',10);B(-36,-20,30,16,dark,5,5);B(50,-24,76,24,steel,5);S('M74 -28L190 0L74 28Z','#aab3c1',-10,10);line('M84 -22L102 18M110 -18L126 12M134 -12L148 7',7);S('M94 -23L106 -36L116 -18ZM128 -15L140 -26L148 -10Z','#c9d0da',null,0,4);R(-44,-24,-44,20,42,-24,42,20);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[190,0], hand:'handle'});
