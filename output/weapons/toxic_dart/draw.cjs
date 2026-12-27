// Toxic Dart. Run from the project root; what it writes is in ../parts.cjs.
const {grip, S, bar, R, tank, drop, make} = require('../parts.cjs');

function paint() {
 grip('#3c4a33');bar(72,150,-56,22,'#6a7a5a');S('M142 -62L186 -60L200 -56L186 -52L142 -50Z','#c8d0dc',null,0,5);S('M118 -72L142 -72L142 -40L118 -40L128 -56Z','#a4e05a',-64,-48,5);S('M-48 -84L60 -84L78 -70L78 -40L60 -26L-40 -26L-54 -42Z','#4f6b3a',-74,-41);tank(-6,-116,34,-70,'#a4e05a',.7,6);drop(-28,-54,1,'#a4e05a');R(58,-68,58,-42);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[200,-56], hand:'trigger'});
