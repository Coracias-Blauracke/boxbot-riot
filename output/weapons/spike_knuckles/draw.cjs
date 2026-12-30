// Spike Knuckles. Run from the project root; what it writes is in ../parts.cjs.
const {line, disc, dim, S, B, make} = require('../parts.cjs');

const LEATHER = '#7a4fb5', KNUCKLE = '#9468cf', SPIKE = '#e3e9f2';
// The back of a closed fist: the fingers are folded away under the knuckles.
const KNUCKLES = [[-39,82],[-13,89],[13,89],[39,82]];

function spike(c, x, y, length, turn, width) {
 c.save();c.translate(x,y);c.rotate(turn);S(`M-10 ${-width}L${length*.45} ${-width*.62}L${length} 0L${length*.45} ${width*.62}L-10 ${width}Z`,SPIKE,null,2,5.5);c.restore();
}
function paint(c) {
 KNUCKLES.forEach(([y,x],i)=>spike(c,x+12,y,i%3?50:44,0,12));
 B(-50,-24,-8,24,'#3a3550',7);for(const x of [-3,13]){spike(c,x,-30,22,-Math.PI/2,8);spike(c,x,30,22,Math.PI/2,8)}
 for(const [y,x] of KNUCKLES)S(`M${x-34} ${y-13.5}L${x+4} ${y-13.5}Q${x+20} ${y-13} ${x+20} ${y}Q${x+20} ${y+13} ${x+4} ${y+13.5}L${x-34} ${y+13.5}Z`,KNUCKLE,y-6,y+7,5.5);
 S('M14 -30Q24 -52 48 -54L74 -54Q84 -52 84 -40Q92 -38 91 -26Q91 -14 90 0Q91 14 91 26Q92 38 84 40Q84 52 74 54L48 54Q24 52 14 30Z',LEATHER,-34,30);
 for(const [y,x] of [[-26,52],[0,46],[26,52]])line(`M${x} ${y*.82}L78 ${y}`,4.5,dim(LEATHER));
 B(-14,-35,24,35,'#23222e',6);for(const y of [-19,0,19])disc(5,y,6,'#dfe6f0',3.5);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[150,0], hand:'none'});
