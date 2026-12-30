// Mercy Pistol. Run from the project root; what it writes is in ../parts.cjs.
const {cream, disc, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 grip('#7a828f');bar(84,158,-56,18);B(140,-70,158,-42,'#c74b45',4,5);
 S('M-46 -84L82 -84L98 -70L98 -40L84 -26L-40 -26L-54 -42Z','#cfc3a4',-73,-41);
 disc(34,-56,22,'#c74b45',5);B(28,-72,40,-40,cream,2,0.01);B(18,-62,50,-50,cream,2,0.01);R(-36,-70,-36,-42,78,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[158,-56], hand:'trigger'});
