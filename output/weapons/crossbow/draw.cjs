// Crossbow. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, red, cream, line, grip, S, B, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-60,wood,84);grip(wood);B(-48,-74,164,-36,wood,6);line('M138 -138L20 -62L138 20',4,cream);
 S('M124 -60C162 -84 162 -118 132 -150L148 -152C186 -122 188 -84 168 -56C188 -28 186 8 148 36L132 34C162 2 162 -34 124 -52Z','#5c6675',null,0);
 line('M10 -80L190 -80',12);line('M10 -80L190 -80',5,'#d9c08a');S('M184 -94L220 -80L184 -66Z','#dbe2ea',-82,-76,5);S('M10 -80L-14 -94L4 -94L24 -80L4 -66L-14 -66Z',red,null,0,4);B(0,-72,22,-50,dark,4,5);R(-30,-55,70,-55);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[220,-80], hand:'trigger'});
