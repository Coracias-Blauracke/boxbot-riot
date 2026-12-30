// Monkey Wrench. Run from the project root; what it writes is in ../parts.cjs.
const {ink, brass, line, disc, S, B, bar, make} = require('../parts.cjs');

function paint() {
 bar(-68,120,0,28,'#c23a32',6);bar(-50,90,0,8,'#8c2824',2);S('M104 -20L132 -52L186 -56L206 -40L198 -22L162 -22L152 -6L132 20L104 18Z','#aab3c1',-40,-8);S('M120 12L150 8L162 20L200 18L206 36L186 50L134 48L116 34Z','#8590a1',20,38);B(114,-4,140,30,brass,4,5);line('M118 6L136 6M118 16L136 16',4);disc(-56,0,6,ink,0);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[206,0], hand:'handle'});
