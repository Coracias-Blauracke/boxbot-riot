// Baseball Bat. Run from the project root; what it writes is in ../parts.cjs.
const {line, S, B, C, make} = require('../parts.cjs');

function paint() {
 S('M-70 -10L30 -11L110 -24L186 -26C206 -22 206 22 186 26L110 24L30 11L-70 10Z','#cf9550',-9,9);C(-76,0,16,'#b57b3a',5);S('M-60 -11L4 -12L4 12L-60 11Z','#a33a34',-4,5,5);for(let x=-48;x<4;x+=14)line(`M${x} 10L${x+8} -10`,4);line('M126 -12L172 -12',5,'#8a5a2a');B(100,-25,110,25,'#a33a34',2,4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[-28,0], muzzle:[200,0], hand:'handle'});
