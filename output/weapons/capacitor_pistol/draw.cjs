// Capacitor Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, bar, C, coil, make} = require('../parts.cjs');

function paint() {
 grip();bar(80,160,-56,16);coil(96,146,-56,34,4);C(168,-56,14,'#7fe0ff',5);S('M-46 -84L72 -84L90 -70L90 -40L72 -26L-40 -26L-54 -42Z','#35607e',-74,-41);
 for(const x of [-26,2,30])B(x,-118,x+22,-70,x==30?'#7fe0ff':'#8a96a8',5,5);B(-28,-64,58,-46,dark,3,4);for(let i=0;i<5;i++)B(-23+i*16,-60,-12+i*16,-50,i<4?'#7fe0ff':'#33505f',1,2);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[182,-56], hand:'trigger'});
