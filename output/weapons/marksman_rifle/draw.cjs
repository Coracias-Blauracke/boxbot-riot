// Marksman Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, grip, S, B, bar, R, V, make} = require('../parts.cjs');

function paint() {
 S('M-44 -78L-142 -76L-150 -64L-150 10L-128 10L-108 -14L-44 -26Z','#a88a5c',-62,-14);S('M-122 -54L-78 -54L-84 -34L-112 -30Z',ink,null,0,2);grip();B(44,-30,82,20,dark,5);bar(120,290,-58,16,'#6a7381');B(270,-74,300,-42,dark,4,5);
 S('M-48 -86L130 -86L166 -74L166 -40L-40 -28L-54 -42Z','#b89a68',-75,-44);V(104,-70,4,14,18,4);B(-4,-122,82,-98,dark,8);B(74,-128,94,-92,'#e0583c',4,5);B(10,-100,22,-84,dark,2,4);B(56,-100,68,-84,dark,2,4);R(-36,-68,-36,-42,86,-64);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[300,-58], hand:'trigger'});
