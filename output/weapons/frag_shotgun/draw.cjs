// Frag Shotgun. Run from the project root; what it writes is in ../parts.cjs.
const {dark, deep, brass, grip, S, B, bar, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#3f4b34',80);grip();bar(84,214,-68,34,'#69717f',5);B(200,-92,222,-44,dark,5);B(94,-50,176,-26,'#3f4b34',7);V(110,-46,4,15,16,4);
 S('M-48 -92L78 -92L92 -80L92 -34L-40 -24L-54 -42Z','#66763f',-80,-40);for(let i=0;i<4;i++){B(-22+i*23,-118,-3+i*23,-84,'#d8a13a',3,4);B(-22+i*23,-94,-3+i*23,-84,brass,2,3)}R(-36,-70,-36,-42,76,-44);B(6,-70,54,-52,deep,3,4);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[222,-68], hand:'trigger'});
