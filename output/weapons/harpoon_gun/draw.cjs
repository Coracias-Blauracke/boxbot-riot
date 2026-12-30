// Harpoon Gun. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, B, C, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#c78a34',84);grip();line('M88 -58L252 -58',14);line('M88 -58L252 -58',6,'#ccd4de');S('M246 -78L302 -58L246 -38L258 -58Z','#dfe5ec',-60,-54,5);
 B(70,-80,176,-36,'#4e6b86',7);C(56,-2,27,'#d8b478');line('M40 -10L72 -10M38 0L74 0M42 10L70 10',4,'#8a6a3a');line('M80 -6C110 6 128 -10 150 -36',8);line('M80 -6C110 6 128 -10 150 -36',4,'#d8b478');
 S('M-48 -90L78 -90L90 -78L90 -36L78 -26L-40 -26L-54 -42Z','#d8983a',-79,-41);R(-36,-72,-36,-42,70,-76,70,-42);V(104,-72,3,22,28,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[302,-58], hand:'trigger'});
