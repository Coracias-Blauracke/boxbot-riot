// Tesla Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {steel, copper, grip, S, bar, C, H, R, tank, coil, zap, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3a4358',78);grip();bar(84,200,-58,16,steel);coil(96,176,-58,54,5);C(208,-58,20,'#8fd0ff');
 S('M-48 -94L78 -94L92 -80L92 -36L78 -24L-40 -26L-54 -42Z','#4f6488',-82,-40);tank(-6,-126,56,-78,'#6fc4ff',.8,9);zap(26,-52,1.1);R(-36,-74,-36,-42,78,-78,78,-40);H('M56 -106C82 -112 88 -100 96 -86',7,copper);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[228,-58], hand:'trigger'});
