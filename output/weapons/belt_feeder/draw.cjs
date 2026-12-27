// Belt Feeder. Run from the project root; what it writes is in ../parts.cjs.
const {ink, plate, shade, steel, dark, deep, line, part, box, rivet, disc, grip, make} = require('../parts.cjs');

function paint(c) {
 const y='#f4c22f',Y='#ffe07d',d='#b98514';
 // the ammunition belt hangs in front of the drum
 grip();
 for(const [Yy,k] of [[-94,0],[-76,1],[-58,2],[-40,3]]){part(box(112,Yy,262,Yy+17,3),[steel,shade,steel,dark][k],['#98a0af',plate,'#98a0af',steel][k],Yy+6,null,0,5)}
 part(box(150,-102,168,-16,4),dark,steel,-90,deep,-32);part(box(236,-102,256,-16,4),dark,steel,-90,deep,-32);
 part(box(92,-106,122,-12,7),y,Y,-92,d,-30);
 line('M100 -84L114 -70M100 -60L114 -46M100 -36L112 -24',6);
 part('M-56 -100L60 -104L96 -92L96 -22L-44 -22L-62 -40Z','#c93a3a','#ec6a5c',-90,'#8c2230',-40);
 part('M-40 -100L-34 -128L34 -128L42 -102L26 -102L20 -114L-20 -114L-26 -102Z',dark,steel,-122,null,0,5);
 disc(52,-20,37,dark,6);c.save();c.beginPath();c.arc(52,-20,34,0,7);c.clip();c.fillStyle=steel;c.fillRect(0,-60,100,22);c.fillStyle=deep;c.fillRect(0,2,100,30);c.restore();disc(52,-20,20,y,5);disc(52,-20,6,ink,0);
 for(let i=0;i<6;i++){const t=i*Math.PI/3;rivet(52+28*Math.cos(t),-20+28*Math.sin(t),2.6)}
 rivet(-44,-82);rivet(-44,-46);rivet(80,-82);
 part(box(-24,-84,28,-60,4),y,Y,-77,d,-67,5);line('M-12 -84L-22 -60M4 -84L-6 -60M20 -84L10 -60',5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-10,15], muzzle:[262,-60], hand:'trigger'});
