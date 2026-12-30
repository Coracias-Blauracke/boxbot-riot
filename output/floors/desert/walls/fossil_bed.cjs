'use strict';
const design = require('./themed_wall.cjs');
const { Path2D: Shape } = require('@napi-rs/canvas');
// How often a bone is stained, and with what.
const BLOOD = 0.13, BILE = 0.12;
function fossil_bed(kit) {
    const { at, line, r, ink, scale, context } = kit;
    // A stream of its own, so that no colour moves a bone.
    let state = 77;
    function q(a = 0, b = 1) {
        state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
        return a + ((b - a) * state) / 4294967296;
    }
    // Fresh, pale, grey, buried and charred, as factors on red, green and blue.
    const TONES = [[1, 1, 1], [1, 1, 1], [1, 1, 1], [1.13, 1.13, 1.12], [0.86, 0.93, 1.02],
        [0.8, 0.68, 0.56], [0.9, 0.79, 0.62], [0.52, 0.49, 0.5]];
    // Dried, and never the red of an attack or the yellow of scrap.
    const WET = {
        blood: ['#4a1c19', '#6b2a23', '#8a3f33'],
        bile: ['#4a4a1e', '#6f6c2c', '#969043'],
    };
    let tone = TONES[0], stain = null;
    function dress(big = false) {
        tone = big ? TONES[Math.floor(q(0, 5))] : TONES[Math.floor(q(0, TONES.length))];
        const roll = q();
        stain = roll < BLOOD ? 'blood' : roll < BLOOD + BILE ? 'bile' : null;
    }
    function col(hex) {
        return kit.col(hex.match(/../g).map((x, i) =>
            Math.min(255, Math.round(parseInt(x, 16) * tone[i])).toString(16).padStart(2, '0')).join(''));
    }
    const wet = (kind, i) => kit.col(WET[kind][i].slice(1));
    // Flat pools on the bone itself: a dark rim, the pool, a glint.
    function soak(d, w) {
        const c = context();
        c.save();
        c.clip(new Shape(d));
        for (let j = 0; j < 2; j++) {
            const x = q(-20, 20), y = q(-14, 14), m = q(7, 14), n = q(6, 11), a = q(-0.6, 0.6);
            for (const [k, i] of [[1.28, 0], [1, 1]]) {
                c.beginPath();
                c.ellipse(x, y, m * k, n * k, a, 0, Math.PI * 2);
                c.fillStyle = wet(stain, i);
                c.fill();
            }
            c.beginPath();
            c.ellipse(x - m * 0.3, y - n * 0.35, m * 0.34, n * 0.16, a, 0, Math.PI * 2);
            c.fillStyle = wet(stain, 2);
            c.fill();
        }
        c.restore();
        kit.path(d, null, w);
    }
    function path(d, f, w = 2, b) {
        kit.path(d, f, w, b);
        if (stain && f !== ink && w) soak(d, w);
    }
    function poly(p, f, w = 2.1, b) {
        kit.poly(p, f, w, b);
        if (stain && f && f !== ink && w) soak('M' + p.join(' ') + 'Z', w);
    }
    // A run of it down a big bone, drawn with an outline like everything else.
    function run(kind, d, glint) {
        kit.path(d, wet(kind, 1), 2, wet(kind, 0));
        line(glint, wet(kind, 2), 2);
    }
    function bones(k) {
        dress();
        let a = col('bba37e'),
            b = col('e0c69a'),
            u = col('866c52');
        if (k === 0) {
            path(
                'M-19 -3 Q-28 -13 -32 -6 Q-36 -2 -30 0 Q-34 10 -25 8 L-19 4 Q0 1 18 5 Q26 12 30 6 L29 1 Q36 -8 26 -9 L19 -4 Z',
                a,
            );
            line('M-26 -5 L-20 -1 16 -1', b, 1.7);
            return;
        }
        if (k === 1) {
            for (let j = -3; j <= 3; j++)
                at(j * 9, Math.abs(j) * 1.3, j * 0.12, 1 - 0.09 * Math.abs(j), () => {
                    path('M-5 -14 Q14 -8 7 15 L-5 24 Q5 8 -5 -5Z', a);
                    line('M0 -8 Q8 2 3 12', b, 1.6);
                    poly([-5, -18, 3, -21, 7, -10, 0, -6, -6, -9], u, 1.6);
                });
            return;
        }
        if (k === 2) {
            for (let j = -3; j <= 3; j++)
                at(j * 10, 3 * Math.sin(j), 0, 1, () =>
                    poly([-5, -6, 0, -11, 7, -7, 5, 1, 1, 12, -2, 4, -7, 5], a),
                );
            return;
        }
        for (let j of [-1, 1]) {
            context().save();
            scale(j, 1);
            path('M9 5 Q31 7 23 25 L9 32 Q19 21 11 17Z', u);
            context().restore();
        }
        path('M-21 -10 L-13 -22 -3 -20 1 -16 7 -22 18 -15 23 -4 18 10 5 18 -7 17 -19 6Z', a);
        for (let j of [-1, 1]) {
            context().save();
            scale(j, 1);
            path('M5 0 Q18 -15 17 1 L11 8 6 7Z', ink);
            poly([3, -12, 15, -14, 5, -6], b, 0);
            context().restore();
        }
        line('M-3 -20 L-7 -12 0 -7 -2 -2', ink, 1.6);
        poly([-3, 13, 0, 6, 3, 13], ink, 1);
    }
    function tooth() {
        dress(true);
        stain = null;
        path('M-14 3 C-20 -39 -3 -59 26 -68 Q5 -40 15 0Z', col('b29873'), 3);
        path('M-12 -4 Q-14 -43 13 -59 Q-4 -37 -1 0', col('796247'), 0);
        line('M-12 -17 L-2 -25 -4 -30', ink, 1.8);
        run('blood', 'M26 -68 Q12 -50 9 -34 Q8 -28 5 -33 L3 -40 Q0 -20 -4 -21 Q-7 -23 -5 -39 L-8 -44 Q0 -60 26 -68Z',
            'M8 -53 Q1 -46 -1 -36');
    }
    function cranium() {
        tone = TONES[3];
        stain = null;
        for (let j of [1, -1]) {
            context().save();
            scale(j, 1);
            path('M34 -24 C66 -38 67 -66 62 -87 Q104 -47 57 4Z', col('988361'), 3.4);
            context().restore();
        }
        path('M-58 21 L-63 -16 -54 -40 -35 -56 -9 -62 6 -58 17 -63 39 -54 61 -28 55 18Z', col('a59072'), 4);
        for (let j of [1, -1]) {
            context().save();
            scale(j, 1);
            path('M10 -6 Q12 -43 47 -34 Q54 -4 30 1 L13 1Z', ink);
            path('M9 -22 Q17 -49 48 -38 Q27 -38 9 -22', col('d1b993'), 0);
            poly([40, -48, 50, -39, 31, -43, 14, -37, 24, -49], col('bda481'), 0);
            context().restore();
        }
        run('blood', 'M-27 -57 Q-10 -66 9 -59 Q15 -57 13 -50 L11 -39 Q8 -33 6 -40 L4 -45 Q3 -15 -1 -13 Q-6 -14 -5 -42 L-9 -46 Q-10 -36 -14 -38 Q-17 -42 -17 -50Z',
            'M-15 -56 Q-6 -60 2 -57 M0 -46 L-1 -28');
        run('bile', 'M12 -8 Q28 -1 46 -9 Q50 -4 47 3 Q45 13 41 5 L38 1 Q37 21 32 22 Q27 20 28 4 L23 2 Q21 11 17 8 Q13 4 12 -8Z',
            'M18 -2 Q28 3 36 -2 M32 5 L32 14');
        line('M-11 -61 L0 -47 -7 -39 3 -32 -1 -26', ink, 2.4);
    }
    // The middling skull, upright and whole: the side props squeeze and tilt.
    function skull() {
        dress();
        tone = TONES[3];
        stain = null;
        path('M-17 16 L-15 33 Q0 40 15 33 L17 16Z', col('8f7758'), 3);
        for (const x of [-8, 0, 8]) line('M' + x + ' 24 V34', ink, 2);
        path('M-32 -12 Q-31 -45 0 -46 Q31 -45 32 -12 Q32 1 25 8 L20 11 19 23 Q0 28 -19 23 L-20 11 -25 8 Q-32 1 -32 -12Z',
            col('b59d78'), 3.4);
        path('M-25 -22 Q-18 -40 2 -40 Q-10 -35 -14 -24Z', col('d8bf96'), 0);
        for (const j of [-1, 1]) {
            context().save();
            scale(j, 1);
            path('M5 -4 Q8 -21 21 -18 Q29 -11 23 1 Q15 7 7 3Z', ink);
            context().restore();
        }
        poly([-4, 11, 0, 3, 4, 11], ink, 1);
        for (const x of [-12, -6, 0, 6, 12]) line('M' + x + ' 17 V24', ink, 2);
        run('bile', 'M7 -1 Q15 5 24 -2 Q26 5 23 7 L21 8 Q21 19 18 20 Q14 19 15 8 L12 7 Q11 12 9 10 Q6 6 7 -1Z', 'M18 6 V14');
        line('M-8 -45 L-4 -36 -10 -31 -6 -26', ink, 2);
    }
    function ribs() {
        dress(true);
        stain = null;
        for (let j = 0; j < 5; j++)
            at(j * 19, 0, -0.44 + j * 0.09, 1 - j * 0.1, () => {
                path('M-5 5 Q-11 -52 28 -61 Q-1 -44 8 5Z', col('b19977'), 3);
                line('M-2 -11 Q-2 -32 10 -46', col('826c51'), 2.5);
            });
        run('blood', 'M-8 2 Q-9 -14 -3 -27 L7 -24 Q3 -8 8 4 Q3 12 -1 5 Q-4 11 -8 2Z', 'M-2 -19 Q-5 -9 -3 -2');
    }
    function chip(k) {
        bones(k % 3);
    }
    function cluster(radius, k) {
        scale(radius / 29, r(0.72, 1.13));
        if (k === 2 || k === 4) bones(3);
        else if (k === 5 || k === 7) {
            at(0, 0, 0.7, 1, () => bones(0));
            at(0, 0, -0.7, 1, () => bones(0));
        } else bones(k % 3);
    }
    function prop(k, side) {
        if (k === 0) at(0, -7, -0.12, 1, cranium);
        if (k === 1) {
            at(-35, 3, 0.12, 1, ribs);
            at(-8, 5, -0.3, 1, () => bones(0));
        }
        if (k === 2) {
            at(-34, -12, 0.1, 1.2, () => bones(1));
            // A side prop comes out narrow and tall, so its skull goes in the other way.
            at(14, side ? -18 : -24, side ? -0.32 : -0.2, 1.1, () => {
                if (side) scale(1.28, 0.84);
                skull();
            });
        }
        if (k === 3) {
            at(-28, -26, -0.46, 1.5, () => bones(0));
            at(13, -6, 0.15, 1, tooth);
        }
        if (k === 4) {
            at(-20, 0, -0.52, 1, tooth);
            at(10, -16, 0.62, 1.36, () => bones(2));
        }
    }
    return { chip, prop, cluster };
}
module.exports = design('fossil_bed', 1, fossil_bed, { underlay: true });
