// Rocket Pod. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, cream, line, grip, S, B, R, make} = require('../parts.cjs');

function paint() {
 grip();B(42,-122,184,-4,'#6d7a4a',9);B(172,-130,196,4,dark,6);for(const [x,y] of [[70,-94],[70,-34]]){S(`M${x} ${y-14}L${x+78} ${y-14}L${x+100} ${y}L${x+78} ${y+14}L${x} ${y+14}Z`,cream,y-6,y+6,5);S(`M${x+78} ${y-14}L${x+100} ${y}L${x+78} ${y+14}Z`,red,null,0,5);line(`M${x+16} ${y-12}L${x+16} ${y+12}`,6,red)}
 S('M-46 -90L52 -96L52 -26L-40 -26L-54 -42Z','#4d5564',-78,-42);R(-36,-72,-36,-42,36,-78,36,-42);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[196,-62], hand:'trigger'});
