// Magnum. Run from the project root; what it writes is in ../parts.cjs.
const {dark, red, line, grip, S, B, C, R, make} = require('../parts.cjs');

function paint() {
 grip('#6e3f2a');S('M30 -92L200 -92L200 -58L58 -52L30 -52Z','#a7b0bf',-82,-62);B(60,-54,176,-38,'#7f8899',4,5);S('M186 -92L198 -106L204 -92Z',red,null,0,4);
 S('M-46 -90L34 -90L34 -28L-40 -26L-54 -42Z','#8c96a7',-79,-41);C(20,-58,31,'#c3cad6');for(let i=0;i<3;i++)line(`M4 ${-74+i*16}L36 ${-74+i*16}`,7,'#5b6474');S('M-46 -88L-72 -106L-58 -112L-34 -92Z',dark,null,0,5);R(-36,-44);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[204,-75], hand:'trigger'});
