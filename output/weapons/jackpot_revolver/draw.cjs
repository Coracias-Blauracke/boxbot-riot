// Jackpot Revolver. Run from the project root; what it writes is in ../parts.cjs.
const {brass, red, yellow, cream, line, S, B, bar, C, star, make} = require('../parts.cjs');

function paint() {
 S('M-24 -32L22 -32L16 42L-26 46L-38 34Z','#b8323f',-8,24);star(-8,8,13,yellow);
 bar(74,190,-62,26,'#d3a53a');S('M-48 -90L88 -90L98 -76L98 -34L-38 -26L-54 -44Z','#8f2b3f',-79,-42);
 B(-6,-102,80,-26,brass,12);for(let i=0;i<3;i++){B(3+i*25,-88,25+i*25,-40,cream,3,4);const x=14+i*25;i==1?star(x,-64,9,red,5,.45,3):line(`M${x-6} -72L${x+6} -72L${x-3} -54`,5,'#b8323f')}
 line('M-40 -88L-58 -116',9);C(-60,-120,11,red,5);B(170,-78,190,-46,'#8f2b3f',4,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[190,-62], hand:'trigger'});
