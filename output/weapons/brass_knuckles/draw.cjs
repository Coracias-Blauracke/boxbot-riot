// Brass Knuckles. Run from the project root; what it writes is in ../parts.cjs.
const {brass, line, S, B, make} = require('../parts.cjs');

function paint() {
 S('M-22 -26L18 -30L18 30L-22 26Z','#3d4350',-14,14);line('M-8 -20L-8 20',5,'#717b8c');S('M12 -34L44 -48L98 -48L112 -36L112 36L98 46L48 44L12 32Z','#6e4a35',-28,22);S('M42 6L84 2L98 12L92 28L58 32L42 24Z','#855c43',8,24,5);B(98,-50,124,48,brass,6);for(const y of [-37,-13,12,36])S(`M120 ${y-12}L134 ${y-9}L150 ${y}L134 ${y+9}L120 ${y+12}Z`,brass,y-4,y+5,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[150,0], hand:'none'});
