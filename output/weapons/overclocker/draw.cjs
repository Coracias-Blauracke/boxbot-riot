// Overclocker. Run from the project root; what it writes is in ../parts.cjs.
const {ink, line, disc, grip, S, B, bar, V, make} = require('../parts.cjs');

function paint() {
 grip();bar(84,188,-54,24,'#8a93a3');B(168,-72,188,-36,'#ff7a3a',4,5);for(const x of [104,122,140])line(`M${x} -64L${x} -44`,5);S('M-48 -84L72 -84L90 -68L90 -40L72 -26L-40 -26L-54 -42Z','#2f6a4a',-74,-41);line('M-40 -46L-10 -46L0 -36L60 -36M70 -76L70 -52',4,'#8fe0a0');B(-24,-144,62,-82,'#8a93a3',5);V(-10,-138,5,15,50,5);disc(20,-112,20,'#3b4354',5);for(let i=0;i<3;i++){const t=i*2.09;line(`M20 -112L${20+14*Math.cos(t)} ${-112+14*Math.sin(t)}`,7,'#ff7a3a')}B(8,-74,44,-46,ink,3,2);line('M16 -60L36 -60',5,'#ff7a3a');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[188,-54], hand:'trigger'});
