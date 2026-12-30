// Siege Gun. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, line, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 grip();B(-94,-108,-44,-16,'#3c4a62',8);bar(80,238,-66,54,'#6b7588',7);B(106,-104,128,-28,'#4d6a94',5);B(216,-108,250,-24,dark,7);
 S('M-50 -112L76 -112L96 -94L96 -36L76 -22L-40 -24L-54 -42Z','#4d6a94',-98,-40);S('M20 -94C36 -88 46 -88 50 -88C50 -58 42 -46 20 -36C-2 -46 -10 -58 -10 -88C-6 -88 4 -88 20 -94Z','#c6ced9',-80,-54,5);line('M20 -80L20 -50M8 -66L32 -66',7,red);R(-38,-94,-38,-42,80,-92,80,-40);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[250,-66], hand:'trigger'});
