// Combo Gloves. Run from the project root; what it writes is in ../parts.cjs.
const {yellow, line, S, star, make} = require('../parts.cjs');

function paint() {
 S('M-20 -26L20 -30L20 30L-20 26Z','#e8e0cc',-14,14);line('M-6 -22L6 22M6 -24L14 6',4,'#a89f86');S('M14 -34L46 -52L104 -54L142 -38L154 -10L150 22L126 44L52 44L14 32Z','#d23b41',-32,22);S('M44 4L92 -2L112 10L104 28L60 34L44 24Z','#e4525a',6,24,5);S('M-40 -18L-20 -22L-20 22L-40 18Z','#7e2630',-8,8);star(100,-20,17,yellow);
}
// Its middle and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[154,0], hand:'none'});
