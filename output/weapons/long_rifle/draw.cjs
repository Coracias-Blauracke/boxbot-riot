// Long Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, deep, line, part, box, rivet, grip, make} = require('../parts.cjs');

function paint() {
 const a='#35cfe0',b='#1c8ea6',h='#a5f4fb';
 part('M-150 -66L-52 -58L-30 -38L-30 -14L-64 -18L-104 -4L-112 14L-150 10Z','#5b4b9c','#7f6cc6',-54,'#3e3272',-10);
 part(box(-164,-72,-144,16,5),dark,steel,-62,deep,2);
 part('M-126 -46L-78 -42L-80 -28L-122 -20Z',ink,null,0,null,0,2);
 grip();
 part(box(56,-20,86,24,6),dark,steel,-12,deep,12);
 part(box(150,-60,300,-40,3),steel,'#98a0af',-54,dark,-46);
 part('M292 -72L334 -72L340 -64L340 -36L334 -28L292 -28Z',dark,steel,-62,deep,-40);
 line('M306 -60L306 -40M320 -60L320 -40',6);
 part('M-46 -76L100 -76L164 -68L170 -40L150 -26L-40 -26L-54 -42L-54 -66Z','#5b4b9c','#7f6cc6',-66,'#3e3272',-40);
 part('M96 -64L156 -58L158 -46L146 -38L96 -38Z',a,h,-56,b,-46,5);
 rivet(-36,-52);rivet(4,-62);rivet(4,-40);rivet(80,-52);
 line('M22 -58L62 -58L62 -44',4.5);
 part('M-6 -92L10 -92L10 -74L-6 -74ZM52 -92L68 -92L68 -74L52 -74Z',dark,null,0,null,0,5);
 part('M-46 -124L-22 -120L80 -120L104 -130L118 -130L118 -84L104 -84L80 -94L-22 -94L-46 -90Z',dark,steel,-114,deep,-98);
 part(box(110,-130,122,-84,3),a,h,-118,b,-96,5);part(box(20,-134,40,-116,3),steel,null,0,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[340,-50], hand:'trigger'});
