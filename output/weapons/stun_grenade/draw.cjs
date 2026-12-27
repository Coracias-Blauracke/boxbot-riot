// Stun Grenade. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, brass, disc, S, B, C, make} = require('../parts.cjs');

function paint() {
 B(-30,-90,30,24,'#59657a',9);for(const y of [-72,-48,-24,0])for(const x of [-14,14])disc(x,y,6.5,ink,0);B(-34,-96,34,-80,'#8fd0ff',4,5);B(-34,12,34,28,'#8fd0ff',4,5);
 B(-16,-116,16,-94,steel,4,5);S('M8 -118L44 -114L54 -36L42 -34L34 -98L8 -102Z',dark,null,0,5);C(-28,-114,13,brass,5);disc(-28,-114,6,ink,0);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[46,-40], hand:'side'});
