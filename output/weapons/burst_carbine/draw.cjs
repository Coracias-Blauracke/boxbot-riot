// Burst Carbine. Run from the project root; what it writes is in ../parts.cjs.
const {dark, brass, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-64,'#3f4a63',74);grip();S('M48 -28L78 -28L84 20L58 24Z',brass,-16,8,5);
 for(const y of [-72,-56,-40])bar(110,206,y,13);B(188,-84,214,-28,dark,5);
 S('M-50 -86L92 -86L118 -78L118 -34L-42 -28L-54 -42Z','#4f6fb5',-75,-42);
 for(const x of [14,38,62])B(x,-70,x+14,-46,brass,4,4);R(-36,-70,-36,-44,102,-56);S('M-8 -86L-2 -102L40 -102L46 -86Z',dark,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[214,-56], hand:'trigger'});
