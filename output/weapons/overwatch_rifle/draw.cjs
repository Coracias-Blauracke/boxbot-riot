// Overwatch Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, ice, line, grip, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 S('M-48 -72L-120 -76L-150 -66L-150 6L-124 8L-108 -22L-48 -30Z','#4f6b52',-62,-18);grip();B(50,-26,80,18,dark,5);
 bar(140,300,-54,14);B(286,-68,316,-40,dark,4);line('M206 -46L178 14M206 -46L236 14',12);line('M206 -46L178 14M206 -46L236 14',4,steel);
 S('M-48 -80L128 -80L146 -70L146 -34L-42 -28L-54 -44Z','#5f8262',-70,-42);
 B(-22,-104,8,-78,dark,3,5);B(66,-104,92,-78,dark,3,5);B(-60,-134,118,-100,'#39404d',6);B(98,-140,126,-94,'#d6a13c',5);S('M124 -134L138 -138L138 -96L124 -100Z',ice,null,0,5);R(-36,-64,-36,-42,112,-60);B(10,-66,70,-48,'#d6c48a',3,4);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[316,-54], hand:'trigger'});
