'use strict';
const assert = require('node:assert/strict');
const { createCanvas: create_canvas, Path2D } = require('@napi-rs/canvas');
const { PALETTES } = require('../draw.cjs');

// Each theme supplies its own rubble, silhouette and optional rubble clusters.
module.exports = function design(
    name,
    variant,
    theme,
    { rock, side_angle = 0.32, foot = 9, foliage = false, underlay = false } = {},
) {
    let c, s;
    function r(a = 0, b = 1) {
        s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
        return a + ((b - a) * s) / 4294967296;
    }
    const ink = '#100f0e',
        tau = Math.PI * 2;
    function mix(a, k) {
        return (
            '#' +
            a
                .match(/../g)
                .map((x) =>
                    Math.max(0, Math.min(255, Math.round(parseInt(x, 16) * k)))
                        .toString(16)
                        .padStart(2, '0'),
                )
                .join('')
        );
    }
    function poly(p, f, w = 2.1, b = ink) {
        c.beginPath();
        for (let i = 0; i < p.length; i += 2) c.lineTo(p[i], p[i + 1]);
        if (f) {
            c.closePath();
            c.fillStyle = f;
            c.fill();
        }
        if (w) {
            c.lineWidth = w;
            c.strokeStyle = b;
            c.stroke();
        }
    }
    function circ(x, y, radius, f, w = 1.6) {
        c.beginPath();
        c.arc(x, y, radius, 0, tau);
        c.fillStyle = f;
        c.fill();
        if (w) {
            c.strokeStyle = ink;
            c.lineWidth = w;
            c.stroke();
        }
    }
    function at(x, y, a, k, fn) {
        c.save();
        c.translate(x, y);
        c.rotate(a);
        c.scale(k, k);
        fn();
        c.restore();
    }
    function block(size, depth, kind) {
        let a = rock,
            v = r(0.83, 1.14) * depth,
            tone = (k) => mix(a, v * k);
        let p = [],
            n = kind === 6 ? 6 : Math.floor(r(7, 10)),
            phase = r(-0.2, 0.2),
            h = size * r(0.54, 0.89);
        if (kind === 5 || kind === 4) {
            p = [-26, -11, -20, -17, 18, -17, 26, -12, 26, 10, 19, 16, -21, 16, -26, 11].map(
                (x, j) => x * (j % 2 ? h / 17 : size / 26) * r(0.91, 1.06),
            );
        } else
            for (let j = 0; j < n; j++) {
                let t = (j * tau) / n + phase,
                    radius = kind === 6 ? 1 : r(0.8, 1.12);
                p.push(Math.cos(t) * size * radius, Math.sin(t) * h * radius);
            }
        let d = h * (kind === 6 ? 0.94 : 0.43),
            q = p.map((x, j) => (j % 2 ? x + d : x));
        poly(q, tone(0.54), 2.6);
        for (let j = 0; j < p.length; j += 2) {
            let u = (j + 2) % p.length;
            if (p[j] > p[u])
                poly([p[j], p[j + 1], p[u], p[u + 1], q[u], q[u + 1], q[j], q[j + 1]], tone(r(0.46, 0.79)), 1.4);
        }
        poly(p, tone(1), 2.2);
        poly(
            p.map((x, j) => x * 0.79 + (j % 2 ? 1 : 0)),
            tone(0.9),
            0,
        );
        poly(
            p.slice(0, 6).map((x) => x * 0.89),
            null,
            1.6,
            tone(1.37),
        );
        if (size < 13) return;
        if (kind === 5) {
            poly(
                p.map((x) => x * 0.68),
                null,
                1.6,
                tone(0.53),
            );
            if (r() < 0.7) {
                poly([-7, 0, 0, -6, 7, 0, 0, 6], tone(0.46), 1);
                poly([-3, 0, 0, -3, 3, 0, 0, 3], '#b78d54', 0);
            }
        } else if (r() < 0.56) {
            poly(
                [p[0], p[1], p[0] * 0.63, p[1] * 0.5 - 2, p[0] * 0.49, 1, p[0] * 0.22, -2],
                null,
                1.25,
                tone(0.39),
            );
        }
        if (kind === 4)
            poly(
                [-size * 0.68, h * 0.3, -size * 0.3, h * 0.04, size * 0.14, h * 0.2, size * 0.65, -h * 0.23],
                null,
                2,
                tone(1.29),
            );
    }
    let shade = 1;
    function col(a) {
        return mix(a, shade);
    }
    function path(d, f, w = 2, b = ink) {
        let p = new Path2D(d);
        if (f) {
            c.fillStyle = f;
            c.fill(p);
        }
        if (w) {
            c.lineWidth = w;
            c.strokeStyle = b;
            c.stroke(p);
        }
    }
    function line(d, b, w = 2) {
        path(d, null, w, b);
    }
    function wire(d, a, w) {
        line(d, ink, w + 3);
        line(d, col(a), w);
    }

    // Fit painted bounds to world dimensions. Reuse one surface for all the clusters.
    let scratch;
    function fit(ctx, w, h, x, y, fn) {
        const a = (scratch ??= create_canvas(1088, 1088));
        c = a.getContext('2d');
        c.resetTransform();
        c.clearRect(0, 0, 1088, 1088);
        c.translate(544, 544);
        c.scale(2, 2);
        c.lineJoin = c.lineCap = 'round';
        fn();
        let data = c.getImageData(0, 0, 1088, 1088).data,
            l = 1088,
            t = 1088,
            b = 0,
            z = 0;
        for (let j = 0; j < 1088; j++)
            for (let k = 0; k < 1088; k++)
                if (data[(j * 1088 + k) * 4 + 3]) {
                    l = Math.min(l, k);
                    z = Math.max(z, k);
                    t = Math.min(t, j);
                    b = Math.max(b, j);
                }
        assert(l * t > 0 && z < 1087 && b < 1087);
        ctx.drawImage(a, l, t, z - l + 1, b - t + 1, x, y, w, h);
        c = ctx;
    }

    const {
        chip,
        prop,
        cluster,
    } = theme({
        at,
        poly,
        circ,
        col,
        line,
        path,
        wire,
        r,
        ink,
        mix,
        tau,
        block,
        scale: (x, y) => c.scale(x, y),
        shade: () => shade,
        context: () => c,
    });
    function course_art(e, start, end) {
        let side = e === 'side',
            dir = e === 'top' || e === 'right' ? -1 : 1;
        if (e === 'right') side = true;
        // Leaves, bones and scrap leave gaps that stones do not, so a dark, close layer
        // of the same goes below. It hands the random stream back as it found it.
        if (underlay) {
            const resume = s;
            for (const depth of [70, 56, 42, 28, 16])
                for (let u = start + 14; u < end - 12; u += r(11, 16)) {
                    const d = dir * (depth + r(-4, 4));
                    shade = r(0.42, 0.56);
                    at(side ? d : u, side ? u : d, r(-0.7, 0.7) + (side ? dir * 1.52 : e === 'top' && foliage ? Math.PI : 0),
                        r(0.8, 1), () => cluster(26, Math.floor(r(0, 12))));
                }
            s = resume;
        }
        for (let row = 0; row < 4; row++) {
            let a = [68, 48, 25, 11][row];
            for (let pos = start + 4; pos < end - 20; ) {
                let radius = r(17, 35),
                    k = Math.floor(r(0, 12));
                radius = Math.min(radius, (end - pos) / 2 - 1);
                if (radius < 10) break;
                const d = dir * (a + r(-10, 10)),
                    u = pos + radius;
                shade = r(0.65, 0.94) * [0.56, 0.74, 0.91, 1][row];
                let x = side ? d : u,
                    y = side ? u : d;
                c.save();
                c.translate(x, y);
                let angle = r(-0.48, 0.48);
                if (cluster) {
                    c.rotate(angle + (side ? dir * 1.52 : e === 'top' && foliage ? Math.PI : 0));
                    cluster(radius, k);
                } else {
                    c.scale(side ? 0.84 : radius / 26, side ? radius / 29 : 0.8);
                    c.rotate(angle);
                    chip(k);
                }
                c.restore();
                pos += radius * r(0.8, 1.48);
            }
        }
    }
    function large(k, top, side) {
        shade = 0.68;
        for (let j = -2; j <= 2; j++) at(j * 20, -8 + r(-5, 5), r(-0.6, 0.6), 1, () => chip(j + 2));
        shade = 0.86;
        prop(k, side);
        shade = 0.85;
        let fy = foot;
        for (let j = -2; j <= 2; j++) {
            let x = j * 21 + r(-6, 6),
                y = fy + r(-6, 8);
            at(x, y, r(-0.58, 0.58), r(0.52, 0.92), () => chip(j + 2));
            if (r() < 0.7) at(x + 7, y + 11, r(-0.58, 0.58), r(0.4, 0.78), () => chip(j + 2));
        }
        if (top) {
            let sign = k % 2 ? -1 : 1;
            at(22 * sign, fy + 17, 0.31, 0.52, () => chip(0));
            at(29 * sign, fy + 32, -0.4, 0.29, () => chip(0));
        }
    }
    const pieces = [],
        base = PALETTES[name].base,
        ground = mix(base.slice(1), 0.59),
        backdrop = mix(base.slice(1), 0.4);
    function add(id, kind, stride, fn) {
        pieces.push({
            id,
            kind,
            stride,
            draw(ctx, range) {
                s = range(1, 4294967295) >>> 0;
                c = ctx;
                shade = 1;
                fn(ctx);
            },
        });
    }
    function strip(ctx, e, a, b) {
        const side = e === 'side' || e === 'right',
            d = e === 'side' || e === 'top' ? -93 : -13;
        fit(ctx, side ? 106 : b - a, side ? b - a : 106, side ? d : a, side ? a : d, () => course_art(e, a, b));
    }
    for (let e of ['top', 'bottom', 'side']) {
        const top = e === 'top',
            side = e === 'side';
        [256, 288, 320, 352].forEach((stride, j) =>
            add(e + '_rubble_' + 'abcd'[j], 'band_' + e, stride, (ctx) => {
                let u = stride / 2 + 46;
                strip(ctx, e, -u, u);
            }),
        );
        for (let j = 0; j < (e === 'bottom' ? 5 : 4); j++) {
            let k = top ? [0, 1, 3, 2][j] : side ? [1, 2, 0, 3][j] : j;
            let span = side ? [89, 119, 150, 105][j] : [169, 96, 145, 112, 128][j];
            let inward = top ? 41 : side ? [41, 48, 53, 43][j] : [76, 51, 67, 60, 55][j],
                outside = top ? 62 : side ? 52 : 39;
            add(e + '_detail_' + 'abcde'[j], 'prop_' + e, 0, (ctx) => {
                let depth = inward + outside;
                fit(
                    ctx,
                    side ? depth : span,
                    side ? span : depth,
                    side ? -outside : -span / 2,
                    side ? -span / 2 : top ? -outside : -inward,
                    () => {
                        let a = side ? side_angle : top ? r(-0.16, 0.16) : 0;
                        at(0, 0, a, 1, () => large(k, top, side));
                    },
                );
            });
        }
    }
    for (const v of ['top', 'bottom'])
        for (const h of ['left', 'right']) {
            let id = 'corner_' + v + '_' + h;
            add(id, id, 0, (ctx) => {
                strip(ctx, v, ...(h === 'left' ? [-93, 157] : [-157, 93]));
                strip(ctx, h === 'left' ? 'side' : 'right', ...(v === 'top' ? [-61, 157] : [-157, 61]));
            });
        }
    // Godot picks its own positions. Exercise every piece here.
    let preview_layout = {
        top: [
            ['a', 263],
            ['c', 524],
            ['b', 814],
            ['d', 1183],
            ['a', 1525],
            ['b', 1806],
        ],
        bottom: [
            ['c', 255],
            ['a', 620],
            ['d', 875],
            ['b', 1195, true],
            ['e', 1449],
            ['a', 1774, true],
        ],
        side: [
            ['a', 221, 1306],
            ['b', 462, 851],
            ['c', 907, 261],
            ['d', 1252, 565],
        ],
    };
    for (let e in preview_layout) {
        const arr = preview_layout[e];
        for (let j = 0; j < arr.length; j++) {
            const p = arr[j];
            if (e !== 'bottom' || j !== 1) p[1] += Math.round(32 * Math.sin(variant * 7 + j * 2));
            if (e === 'side') p[2] += Math.round(28 * Math.cos(variant * 3 + j));
        }
        if (e === 'side') arr.forEach((v, j) => (v[0] = 'abcd'[(variant + j) % 4]));
        if (e === 'top' && variant % 2 === 1) {
            arr[4][0] = 'd';
            arr[5][0] = 'c';
        }
    }
    for (let e in preview_layout) for (let p of preview_layout[e]) p[0] = e + '_detail_' + p[0];
    return { pieces, base, ground, backdrop, preview_layout };
};
