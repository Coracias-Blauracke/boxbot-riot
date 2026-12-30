// Defibrillator. Run from the project root; what it writes is in ../parts.cjs.
const {haft, S, B, H, R, zap, line, make} = require('../parts.cjs');

function paint() {
 // a cable coiled into the end of the handle
 H('M-46 4C-74 8 -74 34 -46 34C-22 34 -22 52 -48 52',7,'#59627c');
 haft(-44,64,'#3f86d8',26);B(-54,-17,-34,17,'#474d5a',5);
 S('M56 -34L104 -46L128 -46L128 46L104 46L56 34Z','#3f86d8',-22,20);zap(92,0,1.5);
 // the plate that gives the shock
 B(126,-58,152,58,'#dfe6f0',6);line('M139 -44L139 44',5,'#8b93a6');B(150,-26,164,26,'#ffcf3a',4,5);R(68,-22,68,22);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[164,0], hand:'handle'});
