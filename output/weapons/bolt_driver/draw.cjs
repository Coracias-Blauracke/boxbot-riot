// Bolt Driver. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, deep, line, part, box, rivet, grip, make} = require('../parts.cjs');

function paint() {
 const a='#ffd23e',b='#d99a1c';
 grip();
 part(box(92,-68,146,-38),steel,'#98a0af',-60,dark,-46);
 part(box(138,-76,158,-30,4),dark,steel,-66,deep,-42);
 part('M-46 -84L84 -84L104 -70L104 -26L-40 -26L-54 -40L-54 -76Z','#ee7a26','#ff9d4d',-74,'#b9521a',-40);
 line('M-40 -72L-40 -42M-30 -72L-30 -42M-20 -72L-20 -42',4.5);
 part(box(28,-70,82,-42,4),a,'#fff0a0',-63,b,-49,5);
 rivet(8,-70);rivet(8,-44);rivet(94,-56);
 part('M-46 -84L-42 -96L-28 -96L-24 -84Z',dark,null,0,null,0,5);part('M84 -84L88 -94L98 -90L98 -76Z',a,null,0,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[158,-53], hand:'trigger'});
