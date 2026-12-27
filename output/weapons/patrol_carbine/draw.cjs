// Patrol Carbine. Run from the project root; what it writes is in ../parts.cjs.
const {dark, grip, S, B, bar, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#6d7a4a',96);grip();B(56,-28,84,26,dark,5);
 bar(120,236,-54,16);B(216,-68,232,-36,dark,3,5);S('M218 -66L224 -86L232 -86L232 -66Z',dark,null,0,5);
 S('M-50 -82L96 -82L104 -74L104 -28L-44 -28L-54 -40Z','#7d8b55',-71,-41);B(100,-74,164,-34,'#6d7a4a',5);V(114,-64,4,13,20,4.5);
 B(4,-104,60,-80,dark,4,5);R(-36,-66,-36,-42,86,-62);B(16,-66,60,-50,dark,3,4);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[236,-54], hand:'trigger'});
