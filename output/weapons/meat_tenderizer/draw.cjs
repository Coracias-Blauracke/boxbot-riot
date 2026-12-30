// Meat Tenderizer. Run from the project root; what it writes is in ../parts.cjs.
const {steel, cream, line, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-74,88,'#c0392f',22,cream);for(let y=30,x=80;x<148;x+=18)S(`M${x} ${y-4}L${x+18} ${y-4}L${x+9} ${y+20}Z`,'#dbe1e9',null,0,5);B(78,-40,154,32,'#aab3c1',6);line('M94 -24L138 -24M94 -4L138 -4',5,steel);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[154,0], hand:'handle'});
