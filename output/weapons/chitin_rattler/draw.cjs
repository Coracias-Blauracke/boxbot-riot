// Chitin Rattler. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, S, B, V, make} = require('../parts.cjs');

function paint() {
 B(-70,-13,-34,13,dark,5);line('M-52 -34L-52 34',18);line('M-52 -34L-52 34',9,steel);B(-34,-32,70,32,'#e2b02f',9);line('M-14 -28L2 28M12 -28L28 28M38 -28L54 28',8);B(66,-18,110,18,steel,4);V(78,-16,3,11,32,4);S('M108 -13L160 -11L190 0L160 11L108 13Z','#aab3c1',-4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[190,0], hand:'handle'});
