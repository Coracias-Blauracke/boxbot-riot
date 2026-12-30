// Hand Cannon. Run from the project root; what it writes is in ../parts.cjs.
const {dark, wood, brass, line, S, B, bar, R, make} = require('../parts.cjs');

function paint() {
 S('M-24 -34L24 -34L20 46L-30 48L-38 34Z',wood,-10,24);R(-6,4);
 bar(70,176,-62,48,'#8a93a3',5);B(158,-94,190,-30,dark,6);
 S('M-48 -94L46 -98L58 -30L-40 -28L-56 -46Z','#6b7484',-82,-44);
 S('M12 -104L72 -104L82 -92L82 -32L72 -20L12 -20L4 -32L4 -92Z',brass,-88,-38);line('M6 -78L80 -78M6 -46L80 -46',5);
 S('M-48 -90L-66 -116L-46 -120L-28 -94Z',dark,null,0,5);B(92,-100,150,-86,dark,3,5);R(-32,-60);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[190,-62], hand:'trigger'});
