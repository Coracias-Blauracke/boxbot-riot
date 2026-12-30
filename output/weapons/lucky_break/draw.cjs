// Lucky Break. Run from the project root; what it writes is in ../parts.cjs.
const {brass, cream, light, grip, disc, S, B, bar, R, make} = require('../parts.cjs');

function die(x, y, pips) {
 B(x-21,y-21,x+21,y+21,cream,6,5);for(const [i,j] of pips)disc(x+i*10.5,y+j*10.5,3.6,'#b3262b',0);
}
function paint() {
 grip('#3a2b2b');bar(84,158,-58,22,brass);B(148,-76,168,-40,light(brass,.2),4,5);
 S('M-46 -88L78 -88L96 -74L96 -40L78 -26L-40 -26L-54 -42Z','#2c8453',-77,-41);
 die(-14,-58,[[-1,-1],[1,-1],[0,0],[-1,1],[1,1]]);die(38,-58,[[-1,-1],[0,0],[1,1]]);
 R(82,-58);S('M-52 -84L-72 -104L-60 -110L-36 -90Z',brass,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[168,-58], hand:'trigger'});
