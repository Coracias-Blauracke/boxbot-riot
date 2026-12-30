// Suture Gun. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, B, bar, C, R, disc, make} = require('../parts.cjs');

function paint() {
 grip();bar(66,150,-60,18,'#8b93a6');B(122,-74,150,-46,'#474d5a',4);
 // a needle for a barrel, its thread led along from the reel
 S('M146 -65L206 -62L214 -58L206 -56L146 -55Z','#dfe6f0',null,0,5);line('M190 -60L198 -60',4);
 S('M-50 -84L62 -84L78 -70L78 -40L58 -26L-40 -26L-56 -42Z','#e9c98f',-74,-41);S('M20 -84L62 -84L78 -70L78 -40L58 -26L20 -26Z','#e0567a',-74,-41);
 C(-12,-100,25,'#e0567a');disc(-12,-100,14,'#f7a9bd',4);disc(-12,-100,5,'#474d5a',0);
 line('M12 -106C50 -116 90 -100 112 -84C130 -74 170 -74 194 -61',9);line('M12 -106C50 -116 90 -100 112 -84C130 -74 170 -74 194 -61',4,'#f7a9bd');
 R(-38,-66,-38,-42,64,-56);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[213,-58], hand:'trigger'});
