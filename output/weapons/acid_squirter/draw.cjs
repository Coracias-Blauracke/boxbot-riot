// Acid Squirter. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, bar, C, R, make} = require('../parts.cjs');

function paint() {
 grip('#56713a');bar(76,170,-60,16,'#9aa77a');C(172,-60,13,'#d8f04a',5);S('M-48 -84L62 -84L80 -72L80 -46L62 -30L-40 -28L-54 -42Z','#e08a35',-75,-43);S('M-20 -84L-32 -112L-14 -138L44 -138L62 -112L50 -84Z','#c9dfd8',-128,-90);S('M-28 -104L58 -104L50 -86L-20 -86Z','#d8f04a',null,0,.01);line('M-20 -84L-32 -112L-14 -138L44 -138L62 -112L50 -84Z',6);line('M-16 -112L-6 -126',5,'#ffffff');B(4,-150,28,-134,dark,3,5);R(-36,-66,-36,-42,60,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[186,-60], hand:'trigger'});
