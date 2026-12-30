// Cryo Grenade. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, brass, disc, S, B, C, flake, make} = require('../parts.cjs');

function paint() {
 S('M-26 -84L26 -84L40 -66L40 8L26 26L-26 26L-40 8L-40 -66Z','#5fb4d8',-68,8);B(-43,-50,43,-6,'#e4f4fb',4,5);flake(0,-28,1.35,'#2f7fb0');B(-18,-108,18,-84,steel,4,5);S('M8 -112L50 -106L62 -34L50 -32L40 -92L8 -98Z',dark,null,0,5);C(-32,-104,13,brass,5);disc(-32,-104,6,ink,0);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,4], muzzle:[56,-40], hand:'side'});
