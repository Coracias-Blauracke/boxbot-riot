// Heavy Stubber. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, line, disc, grip, S, B, bar, R, V, make} = require('../parts.cjs');

function paint() {
 S('M-52 -70L-106 -66L-112 -14L-90 -10L-84 -34L-46 -34Z',dark,-56,-30);grip();
 bar(120,268,-58,40,'#5f6878',4);for(let x=136;x<240;x+=26)disc(x,-58,7,ink,0);B(252,-86,282,-30,dark,6);
 B(24,-26,78,26,'#7c8a4d',5);V(38,-14,3,13,28,4);
 S('M-58 -96L108 -96L124 -82L124 -30L-48 -26L-62 -42Z','#a34336',-83,-43);B(-10,-122,72,-94,dark,5);
 line('M8 -122L20 -140L46 -140L58 -122',9,ink);line('M8 -122L20 -140L46 -140L58 -122',3.5,steel);
 R(-44,-80,-44,-44,106,-80,106,-46);B(14,-80,82,-54,'#d8b24a',4,5);line('M24 -80L14 -60M44 -80L30 -54M64 -80L50 -54M80 -76L68 -54',5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-10,15], muzzle:[282,-58], hand:'trigger'});
