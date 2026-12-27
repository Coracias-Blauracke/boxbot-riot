// Show Off. Run from the project root; what it writes is in ../parts.cjs.
const {ink, grip, S, star, make} = require('../parts.cjs');

function paint() {
 grip('#e2b02f');S('M60 -70L170 -70L186 -80L196 -72L196 -40L186 -32L170 -42L60 -42Z','#e8c04a',-62,-50);S('M-48 -84L70 -90L88 -76L88 -38L70 -26L-40 -26L-54 -42Z','#c23f7e',-76,-41);for(const [x,f] of [[-20,'#8fe0ff'],[10,'#ffe45c'],[40,'#8fffb0']])S(`M${x} -72L${x+16} -72L${x+22} -62L${x+8} -42L${x-6} -62Z`,f,-64,-52,4);S('M-14 -92L-22 -120L-2 -106L12 -128L24 -106L46 -120L38 -92Z','#e8c04a',-112,-98,5);star(130,-56,0.1,ink,5,.45,0);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[196,-56], hand:'trigger'});
