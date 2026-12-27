// Angle Grinder. Run from the project root; what it writes is in ../parts.cjs.
const {brass, disc, S, C, H, V, star, make} = require('../parts.cjs');

function paint() {
 disc(132,12,56,'#5b6270',6);disc(132,12,42,'#7a8494',0);disc(132,12,20,'#a34a2c',5);S('M70 -34L92 -54L150 -56L188 -30L192 -2L80 -2Z','#3a4150',-40,-14);H('M44 -34L50 -62',14,'#2c3039');S('M-66 -20L-44 -30L56 -32L88 -22L92 10L74 26L-44 26L-66 16Z','#2f9c94',-16,12);V(-34,-12,4,13,22);C(132,2,10,brass,5);star(184,52,13,'#ffb13a',6,.4);star(160,72,8,'#ffe08a',6,.4);
}
// The middle of the fist and where it ends, in drawing pixels.
make(__dirname, paint, {hold:[0,0], muzzle:[188,14], hand:'handle'});
