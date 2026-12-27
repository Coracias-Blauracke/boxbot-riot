// Steel Pipe. Run from the project root; what it writes is in ../parts.cjs.
const {line, B, bar, R, make} = require('../parts.cjs');

function paint() {
 bar(-104,196,0,24,'#8d98a8');B(-112,-18,-88,18,'#6c7686',4);B(150,-22,196,22,'#b0623a',5);B(188,-28,214,28,'#6c7686',5);line('M-60 -5L40 -5',5,'#dbe1e9');R(201,-15,201,15);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-20,0], muzzle:[214,0], hand:'handle'});
