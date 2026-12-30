// Gas Grenade. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, deep, red, yellow, fill, disc, S, B, C, make} = require('../parts.cjs');

function paint() {
 B(-32,-88,32,26,'#7d8f3a',8);B(-35,-52,35,-28,yellow,3,5);for(let i=0;i<3;i++)fill(`M${-28+i*22} -31L${-18+i*22} -31L${-8+i*22} -49L${-18+i*22} -49Z`,ink);for(const x of [-14,4])B(x,-74,x+10,-60,deep,2,3);
 B(-16,-112,16,-88,steel,4,5);S('M8 -116L46 -112L56 -36L44 -34L36 -96L8 -100Z',dark,null,0,5);C(-30,-108,13,red,5);disc(-30,-108,6,ink,0);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,2], muzzle:[50,-40], hand:'side'});
