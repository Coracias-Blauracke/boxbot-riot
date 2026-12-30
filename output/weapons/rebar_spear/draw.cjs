// Rebar Spear. Run from the project root; what it writes is in ../parts.cjs.
const {dark, cream, line, S, B, bar, make} = require('../parts.cjs');

function paint() {
 bar(-110,196,0,17,'#a0694a',3);for(let x=-100;x<190;x+=17)if(x<-28||x>30)line(`M${x} 7L${x+7} -7`,4);B(-28,-14,30,14,dark,5);S('M184 -24L256 0L184 24L198 0Z','#c6ced9',-8,8);line('M176 -13L176 13M186 -13L186 13',6,cream);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[256,0], hand:'handle'});
