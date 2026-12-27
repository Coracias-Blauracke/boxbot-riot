// Tip Jar Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, brass, grip, S, B, bar, R, tank, make} = require('../parts.cjs');

function paint(c) {
 grip('#3f6a4a');bar(76,168,-56,20,brass);S('M-46 -80L64 -80L82 -68L82 -40L64 -26L-40 -26L-54 -42Z','#4f8a5f',-71,-41);tank(-14,-152,52,-78,'#d8a53a',.5,12);for(const [x,y] of [[2,-96],[20,-92],[38,-98],[12,-108],[30,-110]]){c.beginPath();c.ellipse(x,y,11,6,0,0,7);c.fillStyle='#f4cf5a';c.fill();c.strokeStyle=ink;c.lineWidth=3.5;c.stroke()}B(-8,-164,46,-148,dark,4,5);S('M8 -172L30 -180L36 -152L14 -152Z','#8fc07a',null,0,4);R(-36,-62,62,-54);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[168,-56], hand:'trigger'});
