'use strict';
const design = require('./themed_wall.cjs');
function oasis({ at, col, line, path, wire, r, ink, scale, context }) {
    function bush() {
        for (let j = -2; j <= 2; j++)
            at(-j * 6, 0, j * 0.57, r(0.5, 1.05), () => {
                path(
                    'M0 5 Q-17 -12 -15 -33 L-9 -29 Q-17 -40 -9 -66 Q-2 -56 0 -49 L2 -57 Q16 -39 7 -21 L12 -25 Q13 -6 0 5Z',
                    col(r() < 0.52 ? '525337' : '67613a'),
                    3.1,
                );
                path('M-9 -61 Q4 -42 1 -21 L-2 -7 Q-2 -36 -9 -61', col('928153'), 0);
                line('M0 1 Q2 -25 -7 -53 M0 -22 L-8 -35 M-1 -33 L4 -42', ink, 2);
            });
    }
    function fennel() {
        for (let i = -1; i < 2; i++)
            at(-i * 6, 0, 0.3 * i, r(0.7, 1), () => {
                wire('M0 0 Q11 -24 0 -55', '82713b', 4);
                path('M-4 -46 Q-21 -81 -9 -85 Q0 -88 5 -50Z', col('937048'), 3);
                line('M-9 -77 L-6 -65', col('b48c59'), 3);
            });
    }
    function fern() {
        for (let j of [-1, 1]) {
            context().save();
            scale(j, 1);
            path(
                'M0 0 Q-3 -94 89 -66 Q60 -64 52 -49 L47 -54 45 -44 30 -28 30 -40 24 -26 9 -1Z',
                col('575535'),
                3.6,
            );
            line('M5 -4 Q18 -56 72 -65', ink, 2.4);
            context().restore();
        }
    }
    function chip() {
        at(0, 13, 0, 0.62, bush);
    }
    function cluster(radius) {
        scale(radius / 28, r(0.83, 1.39));
        chip();
    }
    function prop(k) {
        if (k === 0 || k === 4) at(0, 0, k === 4 ? 0.25 : -0.22, 1, fern);
        if (k === 1 || k === 3) at(-17, 0, -0.35, 1, fennel);
        at(k === 0 ? 25 : 5, 0, 0.33, k === 2 ? 1.42 : 0.94, bush);
        if (k !== 1) at(-29, 0, -0.57, 0.82, bush);
    }
    return { chip, prop, cluster };
}
module.exports = design('oasis', 3, oasis, { side_angle: 1.22, foliage: true, underlay: true });
