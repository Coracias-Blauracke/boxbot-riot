// Slug Gun. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, grip, S, B, bar, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-42,-64,'#7b4a35',92);grip('#6b3f2c');
 bar(80,226,-64,38,'#7d8696',5);bar(80,200,-34,18,dark);B(110,-46,172,-20,'#7b4a35',6);V(124,-40,4,11,14,4);
 S('M-48 -92L86 -92L98 -80L98 -30L-42 -28L-54 -42Z','#59606e',-80,-44);B(6,-76,62,-52,'#b63c33',4,5);B(48,-76,62,-52,brass,3,4);
 B(204,-90,226,-38,dark,5);R(-36,-74,-36,-46,82,-60);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[226,-60], hand:'trigger'});
