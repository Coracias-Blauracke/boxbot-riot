// Echo Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {cream, line, grip, S, B, bar, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#5d5a7c',88);grip();bar(90,240,-56,16);for(const [x,h] of [[150,22],[182,29],[214,36]])B(x,-56-h,x+14,-56+h,'#8f86c9',5,5);S('M238 -84L262 -92L262 -20L238 -28Z','#6b639f',-76,-36);
 S('M-48 -86L88 -86L104 -72L104 -36L-42 -26L-54 -42Z','#7a72b5',-75,-41);for(const r of [8,17,26])line(`M${22+r} ${-56-r*.8}Q${30+r*1.5} -56 ${22+r} ${-56+r*.8}`,5,cream);R(-36,-70,-36,-42,-4,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[262,-56], hand:'trigger'});
