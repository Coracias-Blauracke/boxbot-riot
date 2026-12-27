// Battle Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, wood, line, grip, S, B, bar, R, V, stock, make} = require('../parts.cjs');

function paint() {
 stock(-40,-64,wood,104);grip(wood);S('M52 -30L88 -30L98 34L64 38Z',steel,-16,20);line('M66 -8L88 -10M70 10L92 8',4);
 bar(150,272,-56,20);B(246,-74,270,-38,dark,4);
 S('M-48 -88L140 -88L152 -76L152 -30L-42 -30L-54 -44Z','#5a6478',-76,-43);B(132,-80,206,-34,wood,7);V(150,-68,4,14,20,4.5);
 S('M-10 -88L-4 -114L52 -114L58 -88Z',dark,-104,-96,5);R(-36,-72,-36,-46,118,-74,118,-44);B(20,-72,84,-52,'#c9b27a',3,5);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[272,-56], hand:'trigger'});
