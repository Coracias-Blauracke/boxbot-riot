// Seeker Missile. Run from the project root; what it writes is in ../parts.cjs.
const {dark, yellow, line, grip, S, B, C, R, make} = require('../parts.cjs');

function paint() {
 S('M194 -100C228 -96 250 -80 258 -66C250 -52 228 -36 194 -32Z','#d8dde6',-82,-48);C(238,-66,13,'#e0483a',4);B(150,-94,204,-38,'#5f86a8',4);
 S('M-140 -106L-106 -96L-106 -36L-140 -26Z',dark,-88,-44);B(-112,-102,166,-30,'#536a82',7);B(-84,-106,-64,-26,yellow,3,5);B(118,-106,138,-26,yellow,3,5);
 grip();B(-14,-150,62,-104,'#3f4a5a',7);B(54,-144,74,-110,'#7fe0a0',4,5);line('M2 -128L36 -128M20 -142L20 -114',5,'#7fe0a0');R(-94,-66,150,-66);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[204,-66], hand:'trigger'});
