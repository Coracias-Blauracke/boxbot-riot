// Grudge Hammer. Run from the project root; what it writes is in ../parts.cjs.
const {line, haft, S, B, R, pts, make} = require('../parts.cjs');

function paint() {
 haft(-96,156,'#4a4f66',22,'#c23a3a');B(-110,-15,-90,15,'#c23a3a',5);
 // an iron head, dented and mended with straps, a face of blunt teeth under it
 S('M128 -74L206 -74L218 -60L218 46L116 46L116 -60Z','#6b5a86',-50,18);
 for(let i=0;i<4;i++)S(pts([[118+i*25,44],[142+i*25,44],[137+i*25,68],[123+i*25,68]]),'#c6ced9',null,0,5);
 B(110,-30,224,-12,'#c23a3a',3,5);B(110,16,224,34,'#c23a3a',3,5);
 line('M152 -72L160 -56L150 -44L162 -32',4);R(124,-21,210,-21,124,25,210,25);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[222,0], hand:'handle'});
