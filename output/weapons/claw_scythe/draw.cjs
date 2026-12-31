// Claw Scythe. Run from the project root; what it writes is in ../parts.cjs.
const {dark, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-90,122,'#5c4a70',20,'#a4e05a');S('M96 -26L150 -34L196 -14L214 30L208 72L190 30L150 8L104 18Z','#7fae4c',-18,8);S('M126 -6L168 10L192 36L208 72L176 46L132 20Z','#dfe8c4',null,0,5);for(const [x,y] of [[132,-32],[158,-31],[182,-20]])S(`M${x-8} ${y+2}L${x+3} ${y-15}L${x+10} ${y+4}Z`,'#5f8738',null,0,4);B(90,-20,112,20,dark,5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[214,30], hand:'handle'});
