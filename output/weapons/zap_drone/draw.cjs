// Zap Drone. Run from the project root; what it writes is in ../parts.cjs.
const {steel, dark, copper, line, disc, S, B, bar, C, zap, make} = require('../parts.cjs');

function paint(c) {
 machine(c);
}

function machine(c) {
 for(const k of [-1,1]){line(`M0 -14L${k*62} -40`,17);line(`M0 -14L${k*62} -40`,7,steel);B(k*62-7,-58,k*62+7,-34,dark,3,5);bar(k*62-40,k*62+40,-62,11,'#8fd0ff',4)}C(0,0,42,'#3f6fa8');disc(6,2,21,'#c9ecff',5);zap(6,2,1.1);S('M-18 36L-26 58L-10 58ZM18 36L26 58L10 58Z',copper,null,0,5);
}
// Its middle and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[90,-58], hand:'none'}, {machine: [machine, {hold:[0,0], muzzle:[60,0]}]});
