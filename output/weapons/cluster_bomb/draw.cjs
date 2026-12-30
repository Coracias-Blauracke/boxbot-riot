// Cluster Bomb. Run from the project root; what it writes is in ../parts.cjs.
const {dark, S, B, C, make} = require('../parts.cjs');

function paint() {
 S('M-58 -62L-96 -88L-96 -22L-58 -42Z','#a04a36',-70,-36);B(-84,-64,-50,-40,dark,4);S('M-60 -52C-50 -104 50 -104 86 -52C50 0 -50 0 -60 -52Z','#8f7044',-78,-30);
 for(const [x,y] of [[-22,-66],[8,-72],[38,-62],[-8,-40],[24,-40]])C(x,y,13,'#d3a53a',4);B(-28,-4,28,18,dark,6);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[86,-34], hand:'support', hand_at:[0,28]});
