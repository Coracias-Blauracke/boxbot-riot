// Grenade Tosser. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, line, grip, S, B, bar, C, R, stock, make} = require('../parts.cjs');

function paint() {
 stock(-42,-62,wood,70);grip(wood);bar(84,196,-62,54,'#79818f',6);B(176,-96,196,-28,dark,5);
 B(16,-112,90,-10,'#5e7342',16);for(const y of [-92,-61,-30])C(54,y,13,'#8fa35a',4);
 S('M-48 -88L20 -88L20 -28L-40 -26L-54 -42Z','#5a626f',-77,-41);R(-34,-70,-34,-42,2,-58);line('M110 -88L110 -108L126 -108',7);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[196,-60], hand:'trigger'});
