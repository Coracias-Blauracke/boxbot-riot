// Ice Pick. Run from the project root; what it writes is in ../parts.cjs.
const {steel, ice, S, B, haft, make} = require('../parts.cjs');

function paint() {
 haft(-50,40,'#3f6d8c',30,ice);B(34,-20,54,20,steel,5);S('M52 -14L120 -9L184 0L120 9L52 14Z','#cdf0fb',-4,4);S('M74 -11L88 -32L100 -9ZM108 -9L118 -24L126 -7Z',ice,null,0,4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[184,0], hand:'handle'});
