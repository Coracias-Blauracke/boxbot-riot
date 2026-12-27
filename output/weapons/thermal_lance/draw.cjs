// Thermal Lance. Run from the project root; what it writes is in ../parts.cjs.
const {S, B, bar, H, haft, make} = require('../parts.cjs');

function paint() {
 haft(-88,60,'#5d6270',24,'#d8902c');bar(56,200,0,18,'#8a93a3');for(const x of [80,110,140])B(x,-16,x+12,16,'#d8902c',3,5);S('M196 -20L246 0L196 20L206 0Z','#ffb04a',-7,7);S('M196 -8L226 0L196 8Z','#fff0b0',null,0,.01);H('M-70 14C-50 50 10 48 40 16',8,'#c8482f');
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[246,0], hand:'handle'});
