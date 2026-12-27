// Rail Spike. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, R, zap, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#4a4e59',90);grip();
 B(80,-88,300,-70,'#6b7382',3);B(80,-42,300,-24,'#6b7382',3);S('M70 -63L262 -63L290 -56L262 -49L70 -49Z','#b9875a',-59,-53,5);
 for(const x of [120,176,232])B(x,-94,x+18,-18,dark,4,5);
 S('M-48 -94L78 -94L96 -82L96 -30L78 -20L-40 -24L-54 -42Z','#c06a34',-82,-38);R(-36,-76,-36,-44,76,-78,76,-36);S('M4 -70L54 -70L54 -44L4 -44Z',dark,null,0,5);zap(29,-57,.8);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[300,-56], hand:'trigger'});
