// Blast SMG. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, orange, yellow, line, fill, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 grip();line('M-50 -76L-112 -76L-112 6',15);line('M-50 -76L-112 -76L-112 6',6,steel);S('M42 -30L76 -30L92 48L58 54Z','#d8762c',10,36,5);bar(98,170,-60,20);B(150,-82,182,-38,orange,5);line('M166 -78L166 -42',5);
 S('M-48 -90L94 -90L108 -76L108 -30L-40 -28L-54 -42Z','#40485a',-78,-42);for(let i=0;i<4;i++)fill(`M${0+i*22} -44L${12+i*22} -44L${22+i*22} -62L${10+i*22} -62Z`,yellow);B(-6,-104,64,-90,dark,4,5);R(-36,-70,-36,-42,96,-76);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[182,-60], hand:'trigger'});
