// Bone Saw. Run from the project root; what it writes is in ../parts.cjs.
const {S, R, pts, drop, make} = require('../parts.cjs');

function paint() {
 S('M40 -30L196 -22L214 -8L214 14L40 24Z','#c6ced9',-16,8);{const p=[[40,22]];for(let x=46;x<210;x+=12)p.push([x+4,36],[x+12,20]);p.push([210,14],[40,16]);S(pts(p),'#dfe5ec',null,0,4.5)}
 S('M-46 -34L36 -40L52 -24L52 30L30 36L-40 34L-58 16L-58 -20ZM-34 -12L-34 12L22 14L28 -14Z','#e6dabb',-26,22);R(40,-24,40,20);drop(150,44,.8,'#c8323a');
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[214,0], hand:'handle'});
