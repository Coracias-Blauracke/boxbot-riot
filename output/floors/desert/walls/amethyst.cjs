'use strict';
const design = require('./themed_wall.cjs');
function amethyst({ poly, col, mix, r, scale }) {
    function shard(x, w, h, lean, v) {
        const b = 40,
            m = x + lean,
            t = -h,
            cut = t + w * 0.68;
        const f = (k) => mix('af7d60', v * k);
        poly([x - w, b, m - w, cut, m - w * 0.34, t, m + w * 0.37, t + 2, m + w, cut + 4, x + w, b], f(0.71), 2.6);
        poly([x - w + 2, b, m - w + 2, cut + 1, m + w * 0.22, cut + 6, x + w * 0.25, b], f(0.96), 0);
        poly([m - w, cut, m - w * 0.34, t, m + w * 0.37, t + 2, m + w, cut + 4, m + w * 0.22, cut + 7], f(1.19), 2);
        poly([m + w * 0.37, t + 3, m + w * 0.22, cut + 6, m + w - 1, cut + 4], f(0.94), 0);
        poly([m + w * 0.22, cut + 7, x + w * 0.25, b], null, 1.7);
        if (h > 42) poly([m - w * 0.58, cut + 9, m - w * 0.58 - lean * 0.13, cut + 20], null, 2.4, f(1.31));
    }
    function chip() {
        let a = col('a5775b'),
            b = col('694536');
        poly([-25, -6, -12, -23, 10, -16, 23, 4, 9, 21, -12, 16], b, 2.4);
        poly([-25, -6, -12, -23, 10, -16, 5, 1, -10, 8], a, 1.8);
        poly([5, 1, 23, 4, 9, 21, -10, 8], col('835842'), 1.8);
        poly([-12, -20, -18, -9, 4, -14], col('ce9e77'), 0);
        return;
    }
    function cluster(radius) {
        scale(radius / 21, r(0.7, 1.31));
        chip();
    }
    function prop(k) {
        let shapes = [
            [
                [0, 29, 60, -11],
                [32, 17, 28, 12],
                [-33, 12, 17, -12],
            ],
            [[0, 25, 40, 17]],
            [
                [0, 37, 43, 23],
                [-36, 16, 30, 1],
            ],
            [
                [11, 23, 68, -7],
                [-19, 15, 37, -11],
            ],
            [
                [0, 20, 37, -18],
                [31, 23, 26, -11],
            ],
        ];
        for (let [x, w, h, l] of shapes[k]) shard(x, w, h, l, r(0.79, 1.03));
    }
    return { chip, prop, cluster };
}
module.exports = design('amethyst', 7, amethyst, { side_angle: 1.22, foot: 35 });
