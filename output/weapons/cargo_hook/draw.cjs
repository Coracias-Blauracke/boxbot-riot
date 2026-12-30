// Cargo Hook. Run from the project root; what it writes is in ../parts.cjs.
const {dark, yellow, line, S, B, haft, make} = require('../parts.cjs');

function paint() {
 line('M20 0L104 0C158 2 172 -40 142 -66',28);line('M20 0L104 0C158 2 172 -40 142 -66',16,'#9aa5b4');line('M22 -4L104 -4C146 -4 162 -36 138 -60',5,'#dbe1e9');S('M156 -80L106 -72L136 -46Z','#dbe1e9',null,0,5);haft(-72,24,'#3f6a8c',26,yellow);B(18,-19,36,19,dark,4,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-24,0], muzzle:[162,-26], hand:'handle'});
