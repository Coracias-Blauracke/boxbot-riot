// Molotov. Run from the project root; what it writes is in ../parts.cjs.
const {cream, line, S, B, flame, make} = require('../parts.cjs');

function paint() {
 S('M-30 30L30 30L34 22L34 -44L14 -74L14 -106L-14 -106L-14 -74L-34 -44L-34 22Z','#5c8f4c',-92,10);S('M-31 28L31 28L33 -26L-33 -26Z','#d8912e',-20,14,4);B(-18,-112,18,-98,'#4a6f3c',3,5);
 S('M-12 -110L-20 -132L4 -128L22 -136L14 -110Z',cream,null,0,5);flame(4,-146,1.7);line('M-22 -36L-22 6',6,'#ffffff');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[34,-60], hand:'side'});
