// Auto Grenadier. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, bar, C, R, V, stock, make} = require('../parts.cjs');

function paint() {
 grip();stock(-44,-62,'#555e6c',58);C(38,-16,46,'#4d5b3a');for(let i=0;i<6;i++){const t=i*Math.PI/3+.3;C(38+28*Math.cos(t),-16+28*Math.sin(t),10,'#c9a23f',4)}C(38,-16,9,dark,4);
 bar(92,196,-68,44,'#737c8a',6);B(182,-100,204,-36,dark,5);V(112,-86,4,16,36,5);S('M-48 -98L90 -98L102 -84L102 -50L-40 -46L-54 -56Z','#7a8a4c',-87,-60);R(-36,-74,82,-74);B(4,-116,50,-98,dark,4,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[204,-68], hand:'trigger'});
