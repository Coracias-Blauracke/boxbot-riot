// Rear Guard. Run from the project root; what it writes is in ../parts.cjs.
const {dark, cream, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 bar(-150,-40,-56,24);B(-160,-74,-136,-38,dark,4);bar(80,140,-56,24);B(128,-74,152,-38,dark,4);
 grip();S('M-76 -80L-52 -92L52 -92L82 -80L82 -32L52 -22L-52 -22L-76 -32Z','#4b8f86',-79,-38);
 S('M-62 -57L-38 -76L-38 -64L-14 -64L-14 -50L-38 -50L-38 -38Z',cream,null,0,5);S('M66 -57L42 -76L42 -64L18 -64L18 -50L42 -50L42 -38Z',cream,null,0,5);R(2,-82,2,-32);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[152,-56], hand:'trigger'});
