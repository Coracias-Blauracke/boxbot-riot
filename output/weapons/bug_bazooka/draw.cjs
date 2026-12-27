// Bug Bazooka. Run from the project root; what it writes is in ../parts.cjs.
const {ink, plate, steel, dark, deep, line, fill, part, box, rivet, disc, make} = require('../parts.cjs');

function paint(c) {
 const g='#7f9b5b',l='#a9c27d',s='#546b3b',r='#e0483a';
 part('M-24 -46L26 -46L16 46L-28 46L-32 38Z',dark,null,0,deep,34);
 part('M196 -108L226 -96L252 -72L226 -48L196 -36Z',r,'#ff8270',-86,'#a52b25',-56);
 part('M244 -80L258 -72L244 -64Z',plate,null,0,null,0,5);
 part('M-150 -112L-118 -98L-118 -46L-150 -32Z',dark,steel,-94,deep,-52);
 part(box(-124,-106,186,-38,6),g,l,-92,s,-58);
 part(box(170,-116,200,-28,6),dark,steel,-102,deep,-44);
 part(box(-96,-110,-76,-34,4),'#e9b83a','#ffdf7a',-98,'#a97a1a',-54);part(box(104,-110,124,-34,4),'#e9b83a','#ffdf7a',-98,'#a97a1a',-54);
 rivet(-86,-72);rivet(114,-72);
 // a stencilled bug with a cross through it
 c.save();c.translate(16,-73);fill('M-15 0Q-14 -12 0 -12Q14 -12 15 0Q14 11 0 11Q-14 11 -15 0Z',ink);line('M-9 -9L-15 -17M0 -11L0 -20M9 -9L15 -17M-9 9L-15 17M0 10L0 19M9 9L15 17',4);
 line('M-22 -20L22 20',10,ink);line('M-22 -20L22 20',5.5,r);c.restore();
 part('M44 -106L44 -132L50 -138L86 -138L92 -132L92 -106Z',dark,steel,-128,deep,-114);disc(68,-122,8,r,4);
 part(box(52,-40,78,18,5),dark,steel,-32,deep,6);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-5,14], muzzle:[200,-72], hand:'trigger'});
