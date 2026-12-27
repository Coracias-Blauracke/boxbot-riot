// Wasp Drone. Run from the project root; what it writes is in ../parts.cjs.
const {ink, dark, line, disc, S, B, C, make} = require('../parts.cjs');

function paint(c) {
 machine(c);gun(c);
}

function machine(c) {
 S('M-10 -26L-66 -88L-20 -90L16 -28Z','#cfe4ea',-74,-44,5);S('M6 -26L-10 -98L34 -84L26 -26Z','#cfe4ea',-74,-44,5);S('M-30 -28L-84 -14L-104 8L-84 22L-30 28Z','#f0c02f',-12,12);line('M-50 -22L-50 24M-72 -16L-72 22',11);S('M-102 2L-126 8L-102 16Z',ink,null,0,2);C(0,0,36,'#f0c02f');C(38,-10,24,'#4a4038');disc(46,-14,8,'#ff6a57',4);line('M46 -32L66 -52M34 -34L44 -58',6);
}

function gun(c) {
 B(-14,8,40,32,dark,5);S('M38 12L78 20L38 28Z','#c6ced9',null,0,5);
}
// Its middle and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[78,20], hand:'none'}, {machine: [machine, {hold:[0,0], muzzle:[60,0]}], gun: [gun, {hold:[0,20], muzzle:[78,20]}]});
