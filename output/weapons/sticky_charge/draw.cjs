// Sticky Charge. Run from the project root; what it writes is in ../parts.cjs.
const {dark, yellow, line, S, B, C, drop, make} = require('../parts.cjs');

function paint() {
 S('M-60 -92L70 -92L80 -80L80 -6L70 6L-60 6L-70 -6L-70 -80Z','#b8463a',-76,-12);for(const x of [-46,-12,22])B(x,-84,x+28,-2,'#d9a35a',6,5);B(-70,-58,80,-34,dark,4);B(-14,-72,40,-18,'#2e3a35',6);line('M-2 -52L28 -52M-2 -38L16 -38',5,'#6fe08a');
 line('M40 -44C70 -20 96 -70 88 -96',9);line('M40 -44C70 -20 96 -70 88 -96',4,yellow);C(94,-96,10,'#ff5a4a',5);for(const x of [-50,-8,40])drop(x,14,1,'#7fc04a');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-4,14], muzzle:[104,-40], hand:'support', hand_at:[4,34]});
