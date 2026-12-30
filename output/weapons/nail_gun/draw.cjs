// Nail Gun. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, line, grip, S, B, H, R, V, make} = require('../parts.cjs');

function paint() {
 grip('#d9a72e');S('M66 -36L100 -36L74 44L44 40Z',steel,-16,20);V(66,-20,1,8,40,4);B(78,-66,136,-38,dark,4);B(132,-72,156,-32,'#c8ced8',3,5);
 S('M-50 -70L-30 -98L40 -104L84 -90L96 -70L96 -34L70 -26L-40 -26Z','#e2b02f',-84,-42);B(-10,-84,50,-54,dark,5,5);line('M8 -69L38 -69M8 -76L8 -62',5,'#e7ebf2');R(76,-76,76,-42);
 H('M-44 -60C-80 -60 -84 -20 -70 10',9,'#b5473a');
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[156,-52], hand:'trigger'});
