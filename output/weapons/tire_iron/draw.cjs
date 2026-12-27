// Tire Iron. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, line, disc, B, C, make} = require('../parts.cjs');

function paint() {
 line('M0 0L148 0M148 -58L148 58',30);line('M0 0L148 0M148 -58L148 58',18,'#8a93a3');line('M-60 0L20 0',30);line('M-60 0L20 0',18,'#c0603a');line('M4 -4L140 -4M144 -54L144 54',4,'#c6ced9');for(const [x,y] of [[148,-62],[148,62]])C(x,y,15,dark,5);B(144,-15,184,15,dark,5);disc(178,0,5,ink,0);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[184,0], hand:'handle'});
