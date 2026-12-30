// Carapace Cracker. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#5b4636',72);grip();
 S('M88 -78L176 -78L214 -56L176 -34L88 -34Z','#8c95a6',-68,-46);line('M120 -76L146 -36M150 -76L172 -42',7);
 S('M-48 -92L18 -96L34 -72L28 -56L36 -40L20 -20L-40 -24L-56 -44Z','#7a5636',-80,-38);S('M26 -98L94 -92L106 -70L106 -40L92 -22L26 -18L40 -40L32 -56L40 -74Z','#a77a48',-82,-34);
 R(-36,-74,-36,-42,82,-76,82,-38);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[214,-56], hand:'trigger'});
