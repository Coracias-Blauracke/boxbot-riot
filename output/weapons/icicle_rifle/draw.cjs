// Icicle Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, R, flake, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3f6d8c',86);grip();S('M84 -74L190 -70L268 -56L190 -42L84 -38Z','#a9e2f7',-62,-50);line('M110 -58L200 -56',4,'#ffffff');for(const [x,l] of [[100,22],[124,34],[148,20]])S(`M${x} -40L${x+8} ${-40+l}L${x+16} -40Z`,'#cdf0fb',null,0,4);
 S('M-48 -90L74 -90L96 -74L96 -38L74 -26L-40 -26L-54 -42Z','#4f86ab',-79,-41);S('M0 -90L10 -112L20 -92L34 -120L46 -90Z','#cdf0fb',null,0,5);flake(14,-58,1.3);R(-36,-72,-36,-42,78,-70);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[268,-56], hand:'trigger'});
