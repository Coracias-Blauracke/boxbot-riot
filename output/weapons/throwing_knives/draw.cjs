// Throwing Knives. Run from the project root; what it writes is in ../parts.cjs.
const {brass, S, B, make} = require('../parts.cjs');

function paint(c) {
 for(const [y,t] of [[-26,-.28],[0,0],[26,.28]]){c.save();c.rotate(t);S('M26 -11L92 -9L122 0L92 9L26 11Z','#ccd5df',-3,4,5);B(-36,-9,28,9,'#4c5566',4,5);B(20,-15,30,15,brass,2,4);c.restore()}
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-14,0], muzzle:[122,0], hand:'handle'});
