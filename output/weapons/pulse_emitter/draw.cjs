// Pulse Emitter. Run from the project root; what it writes is in ../parts.cjs.
const {grip, S, B, C, R, disc, line, make} = require('../parts.cjs');

function paint() {
 grip();B(-34,-52,34,-26,'#474d5a',6);B(-14,-72,14,-48,'#8b93a6',4);
 // two bowls back to back throw the wave out on both sides
 S('M-14 -128L-52 -152Q-74 -108 -52 -64L-14 -88Z','#f4a53a',-136,-86);S('M14 -128L52 -152Q74 -108 52 -64L14 -88Z','#f4a53a',-136,-86);
 B(-18,-136,18,-80,'#5a6fae',6);C(0,-108,24,'#ff7f9c');disc(0,-108,10,'#ffe3ea',4);
 B(-8,-168,8,-136,'#8b93a6',3,5);C(0,-172,9,'#ff7f9c',5);line('M-60 -128Q-68 -108 -60 -88M60 -128Q68 -108 60 -88',5,'#ffe0a8');R(-24,-39,24,-39);
}
// The middle of the fist and where the wave starts, in drawing pixels.
make(__dirname, paint, {hold:[-4,10], muzzle:[56,-108], hand:'trigger'});
