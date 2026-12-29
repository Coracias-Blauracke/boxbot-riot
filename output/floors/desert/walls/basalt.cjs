'use strict';
const design = require('./themed_wall.cjs');
function basalt({ at, poly, col, line, r, block, scale, shade }) {
    function basalt(x, y, w, h) {
        at(x, y, 0, 1, () => {
            scale(w / 30, 1);
            poly([-29, 0, 29, 0, 29, h, 0, h + 17, -29, h], '#272627', 3);
            poly([-7, 9, 29, -1, 29, h, 1, h + 16, -7, h + 12], '#373536', 2);
            line('M-21 0 L-21 ' + h, '#474443', 2);
            poly([-29, -7, -5, -19, 23, -12, 29, 4, -6, 16, -29, 7], col('625f59'), 3.1);
            poly([-25, -6, -5, -15, 21, -10, -6, -11], col('93908a'), 0);
        });
    }

    function chip() {
        block(26, shade(), 6);
    }
    function prop(k) {
        const heights = [
            [33, 74, 55, 18],
            [42, 23],
            [30, 44, 69],
            [52, 19, 27],
            [21, 66, 34],
        ];
        heights[k].forEach((h, j) => basalt((j - 1) * 40, -h, r(21, 34), h));
    }
    return { chip, prop };
}
module.exports = design('basalt', 6, basalt, { rock: '595754', foot: 11 });
