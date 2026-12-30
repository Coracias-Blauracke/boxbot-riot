// Last Word. Run from the project root; what it writes is in ../parts.cjs.
const {brass, S, B, bar, R, V, bug, make} = require('../parts.cjs');

function paint() {
 S('M-24 -32L22 -32L14 46L-34 46L-38 34Z','#e2d3ad',-8,24);bug(-8,8,1.3,'#5a4a30');
 bar(70,186,-60,26,'#474d5a');bar(74,150,-84,10,brass,2);
 S('M-48 -84L38 -92L84 -78L88 -36L-38 -26L-54 -42Z','#343946',-76,-42);
 B(8,-96,64,-26,'#5b6272',12);V(24,-88,3,12,54,5);S('M-46 -82L-64 -104L-42 -110L-24 -86Z',brass,null,0,5);B(166,-76,186,-44,brass,4,5);R(-30,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[186,-60], hand:'trigger'});
