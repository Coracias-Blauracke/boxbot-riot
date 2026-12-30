// Needle Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {brass, steel, dark, grip, S, B, bar, R, H, tank, make} = require('../parts.cjs');

function paint(c) {
 grip('#8a5a3c');
 // a long thin needle out of a short nose
 bar(118,188,-52,11,'#eef3fa');bar(78,122,-52,18,brass);
 S('M-42 -74L70 -74L84 -64L84 -42L70 -32L-38 -32L-50 -46Z','#4e8f86',-64,-43);
 // the ampoule lies on top, in two rings
 c.save();c.translate(0,-100);tank(-40,-24,68,20,'#8fe03a',.68,16);c.restore();
 for(const x of [-26,42])B(x,-92,x+12,-68,steel,3,5);
 B(66,-112,80,-92,brass,3,5);H('M80 -102Q100 -100 100 -68',5,'#8fe03a');
 B(-20,-60,30,-46,dark,3,4);R(54,-54);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[186,-52], hand:'trigger'});
