// Servo Fists. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, S, B, R, make} = require('../parts.cjs');

function paint() {
 B(-46,-26,46,26,'#4f7fa8',8);B(40,-15,66,15,dark,4);S('M62 -38L132 -40L154 -28L160 -6L168 2L160 26L144 38L70 38L58 22L58 -24Z','#d8a02f',-22,20);line('M112 -16L160 -16M112 2L166 2M112 20L160 20',5);line('M112 -38L112 36',5);R(-34,-14,-34,14,30,-14,30,14,80,-20,80,20);
}
// Its middle and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[168,0], hand:'none'});
