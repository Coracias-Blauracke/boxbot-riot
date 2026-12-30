// Coil Lance. Run from the project root; what it writes is in ../parts.cjs.
const {dark, copper, grip, S, B, R, tank, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3a4358',84);grip();
 B(80,-70,290,-42,'#5c677b',5);for(const x of [108,142,176,210,244])B(x,-86,x+18,-26,copper,5,5);S('M282 -84L306 -72L306 -40L282 -28Z',dark,null,0,6);
 S('M-48 -92L76 -92L94 -78L94 -34L76 -22L-40 -24L-54 -42Z','#4d5f86',-80,-40);
 tank(4,-78,60,-40,'#58c6ef',.8,6);R(-36,-74,-36,-44,78,-56);B(-2,-108,48,-90,dark,4,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[306,-56], hand:'trigger'});
