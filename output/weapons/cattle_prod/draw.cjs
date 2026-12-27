// Cattle Prod. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, copper, line, disc, B, bar, zap, haft, make} = require('../parts.cjs');

function paint() {
 haft(-56,60,'#d8902c',26,ink);B(50,-20,82,20,dark,5);bar(80,150,0,18,'#d8463c');B(140,-26,158,26,dark,4,5);
 for(const k of [-1,1]){line(`M156 ${k*14}L196 ${k*14}`,13);line(`M156 ${k*14}L194 ${k*14}`,5,copper)}zap(204,0,1);disc(66,0,6,'#ff6a57',4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[196,0], hand:'handle'});
