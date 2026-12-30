// Hedge Trimmer. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, line, S, bar, R, make} = require('../parts.cjs');

function paint() {
 for(let i=0;i<7;i++){const x=84+i*21;S(`M${x} -12L${x+6} -32L${x+14} -12Z`,'#c6ced9',null,0,4);S(`M${x+8} 12L${x+16} 32L${x+22} 12Z`,'#c6ced9',null,0,4)}bar(70,240,0,24,'#aab3c1');S('M-56 -26L52 -38L78 -24L78 26L52 36L-44 30L-60 14Z','#4f9a5a',-22,16);S('M-36 -10L22 -14L22 8L-36 10Z',ink,null,0,2);line('M30 -38C24 -72 70 -76 72 -28',15);line('M30 -38C24 -72 70 -76 72 -28',6,dark);R(56,14);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[240,0], hand:'handle'});
