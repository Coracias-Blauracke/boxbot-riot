// Work Gloves. Run from the project root; what it writes is in ../parts.cjs.
const {line, dim, S, B, make} = require('../parts.cjs');

// The back of a closed fist: the fingers are folded away under the knuckles. [y, x of the knuckle]
const KNUCKLES = [[-39,96],[-13,104],[13,104],[39,96]];
const FIST = 'M22 -30Q32 -52 56 -54L88 -54Q98 -52 98 -40Q106 -38 105 -26Q105 -14 104 0Q105 14 105 26Q106 38 98 40Q98 52 88 54L56 54Q32 52 22 30Z';
const knuckle = (x,y,reach) => `M${x-34} ${y-13.5}L${x+reach-14} ${y-13.5}Q${x+reach} ${y-13} ${x+reach} ${y}Q${x+reach} ${y+13} ${x+reach-14} ${y+13.5}L${x-34} ${y+13.5}Z`;

// Ochre leather, a rubber pad on every knuckle, a flared denim cuff.
function paint() {
 const HIDE = '#d8a02f', DENIM = '#4f7fa8', PAD = '#3a404c';
 S('M-50 -35L16 -26L16 26L-50 35Z',DENIM,-15,14);
 line('M-40 -28L-40 28',4.5,'#f3e6c4');
 for(const [y,x] of KNUCKLES)S(knuckle(x,y,24),HIDE,y-6,y+7,5.5);
 for(const [y,x] of KNUCKLES)S(`M${x+16} ${y-12.5}L${x+22} ${y-12.5}Q${x+34} ${y-12} ${x+34} ${y}Q${x+34} ${y+12} ${x+22} ${y+12.5}L${x+16} ${y+12.5}Z`,PAD,y-5,y+6,5.5);
 S(FIST,HIDE,-34,30);
 for(const [y,x] of [[-26,60],[0,54],[26,60]])line(`M${x} ${y*.82}L88 ${y}`,4.5,dim(HIDE));
 B(8,-33,27,33,'#5b3a26',5);
}

// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[138,0], hand:'none'});
