// Dynamite Bundle. Run from the project root; what it writes is in ../parts.cjs.
const {dark, yellow, cream, line, disc, B, star, make} = require('../parts.cjs');

function paint() {
 for(const [y,x] of [[-74,0],[-46,8],[-18,0]]){B(-72+x,y-15,72+x,y+15,'#cf3b32',5);B(62+x,y-12,76+x,y+12,'#efdcb6',3,4)}
 for(const x of [-36,28])B(x,-94,x+14,3,'#4a4038',3,5);line('M-74 -46C-104 -52 -96 -92 -70 -104',9);line('M-74 -46C-104 -52 -96 -92 -70 -104',4,cream);star(-66,-108,17,'#ffd34a',8,.5);B(-14,-62,20,-28,dark,5,5);disc(3,-45,7,yellow,4);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[82,-46], hand:'support', hand_at:[0,18]});
