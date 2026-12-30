// Laser Sight. Run from the project root; what it writes is in ../parts.cjs.
const {dark, line, grip, S, B, bar, C, R, make} = require('../parts.cjs');

function paint() {
 grip();bar(80,150,-56,14,'#a7b0be');B(138,-74,166,-38,dark,5);S('M164 -68L184 -62L184 -50L164 -44Z','#ff6a57',null,0,5);
 S('M-46 -80L70 -80L88 -70L88 -40L70 -30L-40 -28L-54 -42Z','#39414f',-70,-42);B(0,-68,56,-44,'#b63a35',4,5);line('M10 -56L46 -56',5,'#ffb3a3');
 B(-20,-104,64,-84,'#596273',5);C(64,-94,11,'#ff6a57',5);R(-36,-62,-36,-42);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[184,-56], hand:'trigger'});
