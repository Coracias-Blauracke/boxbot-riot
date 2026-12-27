// Trophy Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {brass, cream, line, grip, S, B, bar, C, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-66,'#8a5230',108);line('M-120 -74L-130 -30',6,brass);grip('#8a5230');
 bar(96,288,-68,17,'#596273');bar(96,276,-46,14,'#596273');B(90,-62,180,-32,'#8a5230',8);
 S('M-48 -90L88 -90L102 -78L102 -32L-42 -26L-54 -44Z','#b08d4c',-79,-42);
 S('M18 -36C6 -44 2 -62 10 -76C14 -62 22 -56 30 -54L30 -36ZM50 -36C62 -44 66 -62 58 -76C54 -62 46 -56 38 -54L38 -36Z',cream,null,0,5);C(34,-42,13,cream,5);R(-36,-58,86,-60);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[288,-60], hand:'trigger'});
