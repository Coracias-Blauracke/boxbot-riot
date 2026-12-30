// Anti Tank Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 S('M-44 -76L-150 -72L-156 -58L-156 14L-132 14L-120 -8L-44 -24Z','#66703f',-60,-10);B(-170,-68,-150,18,dark,6);grip();line('M150 -36L128 48M156 -36L178 48',17);line('M150 -36L128 48M156 -36L178 48',7,steel);
 bar(108,312,-58,22,'#6f7887');S('M298 -86L346 -92L346 -24L298 -30Z',dark,-76,-40);line('M316 -80L316 -36M332 -82L332 -34',6);
 S('M-48 -92L112 -92L140 -78L140 -36L112 -24L-40 -26L-54 -42Z','#7f8b4c',-80,-40);B(26,-24,72,16,dark,6);B(-10,-124,84,-100,dark,7);B(78,-130,98,-94,'#5fd0d8',4,5);B(8,-102,20,-88,dark,2,4);B(56,-102,68,-88,dark,2,4);R(-36,-74,-36,-42,96,-76,96,-40);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[346,-58], hand:'trigger'});
