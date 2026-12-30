// Catalyst Rifle. Run from the project root; what it writes is in ../parts.cjs.
const {line, grip, S, B, bar, coil, R, tank, H, stock, make} = require('../parts.cjs');

function paint() {
 stock(-44,-62,'#5a3350',88);grip();
 bar(84,236,-58,20,'#8b93a6');coil(104,170,-58,34,5,'#cf7a4b');B(214,-72,240,-44,'#474d5a',4);
 S('M-48 -88L70 -88L94 -74L94 -40L72 -26L-40 -26L-54 -42Z','#c23f78',-76,-41);
 // what it adds to a poison: a glass chamber fed through a pipe
 H('M58 -96C84 -104 92 -92 92 -74',7,'#cf7a4b');
 B(-34,-124,-20,-84,'#474d5a',4);tank(-20,-122,48,-86,'#a4f03a',.72,5);B(48,-124,62,-84,'#474d5a',4);
 line('M-22 -57L34 -57',5,'#ffd3e4');line('M-22 -46L12 -46',5,'#ffd3e4');R(-38,-72,-38,-42,76,-68);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[240,-58], hand:'trigger'});
