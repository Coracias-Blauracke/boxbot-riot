// Chainsaw. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, cream, line, S, B, R, make} = require('../parts.cjs');

function paint() {
 S('M70 -24L214 -24L232 -8L232 10L214 26L70 26Z','#c6ced9',-10,14);for(let x=84;x<224;x+=18){S(`M${x} -24L${x+4} -35L${x+12} -24Z`,dark,null,0,3);S(`M${x} 26L${x+8} 37L${x+12} 26Z`,dark,null,0,3)}line('M88 1L206 1',7,'#8590a1');
 S('M-50 -34L62 -44L82 -28L82 30L60 40L-40 36L-60 18Z','#e2622a',-26,18);S('M-34 -16L24 -20L24 6L-34 8Z',ink,null,0,2);line('M-30 -34C-20 -76 50 -80 58 -42',18);line('M-30 -34C-20 -76 50 -80 58 -42',8,dark);B(38,8,72,24,cream,3,4);R(66,-26);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[232,0], hand:'handle'});
