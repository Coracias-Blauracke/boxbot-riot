'use strict';
const design = require('./themed_wall.cjs');
function white_sand({ at, poly, r, block, scale, shade }) {
    function salt() {
        for (let j of [-1, 1, 0])
            at(j * 17, j * 7, j * 0.28, r(0.7, 1), () => {
                poly([-17, -11, 11, -11, 17, 1, 8, 20, -13, 15, -18, 8], '#897b66');
                poly([-17, -12, 9, -14, 17, -4, 8, 12, -13, 9, -18, 2], '#b0a387');
                poly([-13, 6, 6, 8, 12, -2], null, 2, '#d7c6a5');
                poly([-3, -13, 0, -6, -5, 1], null, 1.4, '#615541');
            });
    }
    function chip() {
        block(26, shade(), 4);
    }
    function prop(k) {
        for (let j of [-1, 1, 0])
            at(j * 35, -23 + j * 9, [0.41, -0.54, -0.84, 0.09, 0.63][k] + j * 0.83, j ? 0.89 : 1.32, () => {
                scale(k === 1 ? 0.83 : 1.18, k === 3 ? 1.37 : 0.87);
                block(32, r(0.76, 0.97), 4);
            });
        if (k === 0 || k === 2) at(32, -9, 0.12, 0.87, salt);
    }
    return { chip, prop };
}
module.exports = design('white_sand', 4, white_sand, { rock: 'aa9980' });
