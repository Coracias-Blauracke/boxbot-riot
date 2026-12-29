'use strict';
const design = require('./themed_wall.cjs');
function moon_ruins({ at, poly, col, line, path, ink, block, shade }) {
    function pillar() {
        poly([-25, 22, -24, -48, -15, -65, 0, -82, 22, -56, 25, 11], col('807661'), 3.7);
        poly([0, -80, 22, -56, 23, 9, 7, 10, 5, -55], col('4a453e'), 2);
        poly([-22, -51, 0, -80, 5, -55], col('a29476'), 2.3);
        line('M-17 0 L-17 -44 -2 -47 -1 -32 -10 -32 -9 -19 -2 -20 -2 0', ink, 2.8);
        line('M-22 -15 L-13 -8 -17 -4', ink);
    }
    function arch() {
        path('M-64 4 A64 64 0 0 1 64 4 L42 4 A42 42 0 0 0 -42 4Z', col('4a4031'), 4);
        for (let j = -3; j <= 3; j++)
            if (j !== 2)
                at(0, 0, j * 0.43, 1, () => {
                    poly([-14, -67, 13, -67, 9, -44, -10, -44], col(j % 2 ? '736b59' : '91846b'), 3);
                    poly([-9, -59, 9, -59, 8, -54, -9, -54], col('4b4134'), 0);
                });
    }
    function chip(k) {
        block(26, shade(), k % 3 === 0 ? 0 : 5);
    }
    function prop(k) {
        if (k === 0) at(0, 0, -0.13, 1.1, arch);
        if (k === 1 || k === 2) {
            at(15, 0, 0.28, 0.7, pillar);
            at(-13, -3, k === 1 ? -0.22 : -0.62, 1, pillar);
        }
        if (k === 3 || k === 4) {
            at(-21, -25, 0.39, 1, () => block(42, 0.92, 6));
            at(16, -26, k === 3 ? -0.46 : 0.17, 1, () => block(34, 0.86, 5));
        }
    }
    return { chip, prop };
}
module.exports = design('moon_ruins', 5, moon_ruins, { rock: '847962' });
