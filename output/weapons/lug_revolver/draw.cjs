// Lug Revolver. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, red, disc, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 S('M-24 -32L22 -32L16 40L-22 50L-40 34Z','#6e4630',-8,24);R(-8,6);
 bar(70,196,-62,26,'#808a9b');B(76,-46,140,-32,dark,3,5);S('M178 -76L184 -92L194 -92L194 -76Z',dark,null,0,4);
 S('M-46 -88L92 -88L98 -78L98 -34L-38 -28L-52 -44Z','#5b6373',-78,-42);
 B(4,-98,68,-24,steel,14);for(const y of [-84,-62,-40]){disc(36,y,8.5,y==-62?red:ink,4)}
 S('M-44 -86L-60 -108L-40 -110L-26 -88Z',dark,null,0,5);R(-32,-58,84,-62);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[196,-62], hand:'trigger'});
