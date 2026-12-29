'use strict';
const design = require('./themed_wall.cjs');
function ash({ at, poly, circ, col, line, path, wire, r, ink, tau, scale }) {
    function junk(k) {
        let a = col('7e807a'),
            u = col('494749'),
            b = col('b67d40');
        if (!k) {
            poly([-24, -11, 16, -14, 24, 1, 15, 12, -22, 9], a);
            poly([-20, 4, 19, 1, 16, 10, -20, 8], u, 0);
            for (let j = -1; j < 2; j++) poly([j * 8 - 4, 2, j * 8, -7, j * 8 + 4, -7, j * 8, 2], b, 1);
            circ(-18, -5, 2, u, 1);
            return;
        }
        if (k === 1) {
            for (let j = 0; j < 3; j++)
                wire('M-32 ' + (j * 6 - 10) + ' Q-17 33 4 6 T32 12', j === 1 ? 'be8247' : '646467', 4);
            return;
        }

        if (k === 3) {
            poly([-26, -13, -16, -20, 21, -20, 26, -11, 26, 13, 16, 20, -21, 20, -26, 11], u);
            poly([-20, -15, 17, -15, 22, -9, 22, 12, -20, 12], a);
            for (let j = -2; j <= 2; j++) poly([j * 7 - 4, 7, j * 7, -9], null, 3.8, ink);
            for (let j of [-1, 1]) circ(j * 16, 16, 2, b, 1);
            return;
        }
        if (k === 4) {
            for (let j = -1; j <= 1; j++)
                at(j * 13, 0, 0, 1, () => {
                    poly([-6, -24, 6, -24, 6, 16, -6, 16], a);
                    poly([-6, -19, 6, -19, 6, -11, -6, -11], b);
                    circ(0, 14, 7, a);
                    circ(0, 14, 4, ink, 0);
                });
            return;
        }
        circ(0, 0, 24, u);
        for (let j = 0; j < 12; j++)
            at(0, 0, (j * tau) / 12, 1, () => poly([-5, 18, 5, 18, 6, 25, -6, 25], u, 1.5));
        circ(0, 0, 15, a);
        circ(0, 0, 9, ink);
        circ(0, 0, 5, b);
    }
    function cables() {
        for (let j = 0; j < 9; j++) {
            let y = r(-9, 12);
            wire(
                'M-64 ' +
                    y +
                    ' C-39 ' +
                    r(-70, -18) +
                    ' -24 ' +
                    r(46, 70) +
                    ' 2 ' +
                    r(6, 24) +
                    ' S32 ' +
                    r(-46, -9) +
                    ' 67 ' +
                    r(-9, 19),
                ['626265', '3a393b', '885332', '4d5053'][j % 4],
                r(2, 5),
            );
        }
    }
    function bot() {
        wire('M4 -16 L9 -36 21 -42', '626164', 4);
        circ(22, -42, 5, '#996944');
        for (let j of [-1, 1]) at(j * 32, 1, 0, 1, () => poly([-6, -12, 6, -12, 7, 10, -6, 10], '#928575'));
        poly([-31, -17, -22, -25, 19, -25, 30, -15, 30, 15, 20, 25, -25, 22, -31, 13], '#66615b', 3);
        poly([-29, -15, -19, -23, 18, -23, 27, -16, 16, -14, -21, -12], '#a19886', 0);
        path('M-24 -9 L19 -11 24 -5 23 10 -20 11 -24 7Z', '#272728');
        circ(-12, 0, 7, '#705335');
        circ(-12, 0, 4, '#c2935b', 0);
        line('M6 -5 L16 5 M16 -5 L6 5', '#8c8275', 3);
        line('M16 -24 L11 -17 16 -14 6 -6', ink, 2.4);
        for (let j = -2; j < 3; j++) poly([j * 4, 15, j * 4, 19], null, 2.2, ink);
    }
    function chip(k) {
        junk([0, 1, 3, 4, 0, 1][k % 6]);
    }
    function cluster(radius, k) {
        scale(radius / 24, r(0.78, 1.16));
        if (k === 2) at(0, 0, 0, 0.69, cables);
        else junk([0, 3, 4, 0, 1, 5][k % 6]);
    }
    function prop(k) {
        if (k === 0) {
            at(-12, -16, 0.21, 1, cables);
            at(18, -32, -0.32, 1.34, bot);
        }
        if (k === 1) {
            at(-25, -13, -0.55, 1.2, () => junk(4));
            at(15, -9, 0.19, 1, () => junk(0));
        }
        if (k === 2) {
            at(0, -34, 0.04, 1.18, cables);
            at(-53, -30, -0.46, 1.1, () => junk(3));
        }
        if (k === 3) {
            at(-12, -22, 0.32, 1.4, () => junk(3));
            at(27, -7, 0.6, 1, () => junk(4));
        }
        if (k === 4) {
            at(15, -25, 0.38, 1.4, () => junk(5));
            at(-18, -16, -0.3, 0.96, () => junk(0));
        }
    }
    return { chip, prop, cluster };
}
module.exports = design('ash', 2, ash, { underlay: true });
