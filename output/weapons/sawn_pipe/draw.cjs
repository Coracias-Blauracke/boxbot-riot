// Sawn Pipe. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, deep, line, part, box, rivet, make} = require('../parts.cjs');

function paint() {
 const w='#b9683a',W='#d98a55',d='#83431f';
 part('M-28 -58L18 -62L22 -26L10 -14L10 30L-4 50L-38 44L-32 6L-44 -22Z',w,W,-48,d,26);
 line('M-30 14L4 18M-32 28L2 32',4,d);
 part(box(44,-52,168,-22),steel,'#98a0af',-46,dark,-32);
 part(box(44,-84,172,-50),'#4f6178','#7188a3',-76,'#34435a',-62);
 for(const [x,y,Y] of [[160,-90,-48],[156,-54,-16]])part(box(x,y,x+22,Y,4),dark,steel,y+9,deep,Y-10);
 part('M58 -46L118 -46L124 -38L118 -10L64 -10L52 -24Z',w,W,-38,d,-20);
 line('M76 -34L76 -16M90 -34L90 -16M104 -34L104 -16',5,d);
 part('M-34 -82L34 -88L56 -88L56 -20L22 -20L-22 -26L-44 -48Z','#c99a3e','#ecc566',-70,'#8f6722',-38);
 rivet(-14,-60);rivet(38,-72);rivet(38,-36);
 part('M-34 -80L-44 -98L-28 -102L-14 -84Z',dark,steel,-94,null,0,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-13,17], muzzle:[182,-52], hand:'trigger'});
