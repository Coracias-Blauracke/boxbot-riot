// Tommy Gun. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, deep, wood, disc, grip, S, B, bar, C, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,wood,92);grip(wood);C(48,2,42,'#59616f');C(48,2,12,dark,4);for(let i=0;i<6;i++){const t=i*Math.PI/3;disc(48+27*Math.cos(t),2+27*Math.sin(t),4,ink,0)}
 bar(96,226,-60,18,'#7b8494');V(130,-70,6,13,20,4);B(212,-76,232,-44,dark,4,5);S('M104 -44L160 -44L156 -6L140 -2L130 -20L118 -4L104 -10Z',wood,-34,-16,5);
 S('M-48 -86L90 -86L104 -74L104 -34L-40 -28L-54 -42Z','#5e6878',-76,-44);B(8,-72,58,-54,deep,3,4);B(16,-102,34,-86,dark,4,5);R(-36,-70,-36,-42,84,-48);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[232,-60], hand:'trigger'});
