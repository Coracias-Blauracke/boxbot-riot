// Frost Sprayer. Run from the project root; what it writes is in ../parts.cjs.
const {ice, line, grip, S, B, bar, R, flake, make} = require('../parts.cjs');

function paint() {
 B(20,-20,74,46,ice,14);line('M34 -10L34 34',5,'#ffffff');grip('#3d7fa8');bar(80,176,-56,20,'#8fa6b8');S('M168 -84L200 -96L200 -16L168 -28Z','#5aa0c4',-74,-38);S('M-48 -90L70 -90L90 -76L90 -36L70 -26L-40 -26L-54 -42Z','#4e97bd',-79,-41);flake(20,-58,1.6);R(-36,-72,-36,-42,74,-58);for(const x of [104,124,144])S(`M${x} -47L${x+5} -26L${x+10} -47Z`,'#dff5ff',null,0,3);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[200,-56], hand:'trigger'});
