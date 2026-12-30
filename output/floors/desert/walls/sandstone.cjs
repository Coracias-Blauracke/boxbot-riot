'use strict';

const {PALETTES} = require('../draw.cjs');
const {drawing, overlap} = require('./common.cjs');

const sand = PALETTES.sandstone;
const ink = '#161412';
const wood = '#674a35';
const grain = '#37291e';
const iron = '#48423a';
const bolt = '#756950';
const veins = [sand.mineral, sand.metal, sand.paint];
const strides = [256, 288, 320, 352];

function mine(c, range) {
    const {at, poly, path, line, circ} = drawing(c, ink);

    // Keep the bevel facing up on side walls too. Only individual objects tilt.
    function stone(x, y, w, h, depth, vein, tilt = 0) {
        const [shadow, face, rim] = [
            [sand.ink, sand.drift, sand.seam],
            [sand.drift, sand.seam, sand.face],
            [sand.seam, sand.face, sand.rim],
        ][depth];
        const peak = range(-0.55, 0.22);
        const cut = range(0.38, 0.78);
        const toe = range(0.18, 0.68);
        const shoulder = range(-0.39, 0.13);
        at(x, y, tilt, 1, () => {
            function facet(points, color, weight = 0) {
                poly(points.map((n, i) => n * (i % 2 ? h : w)), color, weight);
            }
            facet([-1,0.2, -0.75,-0.56, peak,-1, cut,-0.8, 1,shoulder, 0.86,0.58,
                toe,0.93, -0.59,0.86], shadow, w > 13 ? 2.4 : 1.65);
            facet([-0.94,0.15, -0.71,-0.52, peak,-0.94, cut,-0.75, 0.92,shoulder,
                toe,0.44, -0.53,0.52], face);
            facet([-0.91,0.1, -0.69,-0.5, peak,-0.92, cut,-0.74, -0.18,-0.41], rim);
            facet([toe,0.44, 0.92,shoulder, 0.81,0.56, toe,0.83], sand.drift);
            if (vein) {
                facet([-0.84,0.13, -0.37,-0.11, -0.23,-0.02, 0.51,-0.5,
                    0.08,-0.18, 0.17,-0.15, -0.21,0.07, -0.36,-0.02], vein);
            }
            if (w > 17) facet([-0.3,0.81, -0.17,0.35, 0,0.17, -0.11,0.41], sand.ink);
        });
    }

    // Neighbours lie over each other for 96 units, so their rocks interlock there.
    function run(edge, start, end, variant) {
        const side = edge === 'left' || edge === 'right';
        const sign = edge === 'left' || edge === 'top' ? -1 : 1;
        const length = end - start;
        function rock(u, d, w, h, depth, vein) {
            if (side) stone(sign * d, u, h, w, depth, vein);
            else stone(u, sign * d, w, h, depth, vein);
        }
        // Separate courses with staggered joints. The upper course on
        // the north wall has taller faces looking down into the arena.
        for (const [distance, radius, depth] of [[63, 24, 0], [39, 24, 1], [12, 17, 2]]) {
            const count = Math.max(1, Math.round(length / range(24, 44)));
            const step = length / count;
            for (let j = 0; j < count; j++) {
                const w = Math.min(step * range(0.58, 0.88), (length - 5) / 2);
                const center = start + step * (j + 0.5) + range(-9, 9);
                const u = Math.max(start + w + 2, Math.min(end - w - 2, center));
                const h = radius * range(0.54, 1.12);
                const tall = edge === 'top' && depth === 1;
                rock(u, distance + range(-5, 5), w, tall ? range(20, 32) : h, depth,
                    depth && range(0, 1) < 0.12 ? veins[variant % 3] : null);
            }
        }
        for (let j = 0; j < length / 11; j++) {
            const w = range(3, 11);
            rock(range(start + 13, end - 13), range(-5, 56), w, w * 0.75,
                range(0, 1) < 0.48 ? 1 : 2);
        }
    }

    function band(edge, stride, variant) {
        const half = stride / 2;
        const direction = edge === 'side' ? 'left' : edge;
        run(direction, -half - overlap, half + overlap, variant);
        // Small remnants in the rock face stay under actors and clear of
        // the end laps. Leave one stretch bare between clusters.
        if (edge === 'side') {
            if (variant === 0) {
                beam(-23, -18, 59, -0.36);
                beam(-19, 13, 51, -0.16);
                stone(-29, 21, 17, 14, 1);
            } else if (variant === 2) {
                rope('M-29 -65 Q24 -17 -16 14 T-28 74');
                rope('M-30 -61 Q11 -24 -22 8 T-33 69');
                stone(-23, -57, 21, 14, 1);
                stone(-22, 65, 17, 23, 2);
            } else if (variant === 3) {
                stone(-19, 44, 29, 24, 2, sand.metal);
                stone(-12, 70, 18, 13, 1);
                stone(4, 55, 9, 6, 2);
            }
        }
    }

    function corner(vertical, horizontal, variant) {
        const sx = horizontal === 'left' ? -1 : 1;
        const sy = vertical === 'top' ? -1 : 1;
        run(vertical, sx < 0 ? 0 : -160, sx < 0 ? 160 : 0, variant);
        run(horizontal, sy < 0 ? 0 : -160, sy < 0 ? 160 : 0, variant);
        for (const [x, y, w, h, depth] of [[68,67,24,21,0], [27,61,24,27,1],
            [63,28,26,22,1], [32,29,25,26,2], [4,4,21,18,2], [25,0,13,9,1]]) {
            stone(sx * x, sy * y, w, h, depth, depth === 2 ? veins[variant % 3] : null);
        }
    }

    function beam(x, y, width, angle) {
        const w = width / 2;
        at(x, y, angle, 1, () => {
            poly([-w,-11, w-12,-12, w,-7, w-10,-2, w-3,10, -w,11], '#5b432f', 2.6);
            poly([-w+7,-5, w-20,-8], null, 2, grain);
            poly([-w+23,4, w-16,1], null, 2, grain);
            for (const end of [-1, 1]) circ(end * (w - 17), 0, 3.2, bolt, 1.8);
        });
    }

    function post(x, y, angle, size, broken = false) {
        at(x, y, angle, size, () => {
            const top = broken ? [-16,-78,-8,-71,-3,-88,2,-63,9,-78,16,-66] : [-16,-71,14,-75];
            poly([-16,20, ...top, 16,20], wood, 2.8);
            poly([8,-64,14,-67,14,18,6,18], grain, 0);
            line('M-11 -59 L-8 -39 -12 -28 M-3 -45 L-1 -22 -5 -11 M5 -54 L4 -36', grain, 1.8);
            if (!broken) poly([-16,-71,-10,-78,16,-80,14,-74], '#7a593f', 2.4);
            poly([-18,-58,16,-61,17,-47,-18,-44], iron, 2.5);
            for (const end of [-11,9]) circ(end, -52, 2.7, bolt, 1.6);
        });
    }

    function lantern(x, y, angle, size) {
        at(x, y, angle, size, () => {
            path('M-9 -40 Q-12 -67 0 -67 Q12 -67 9 -40', null, 3);
            poly([-11,-5,-16,-32,0,-46,16,-32,11,-5], '#59402c', 2.8);
            poly([-8,-10,-10,-30,10,-30,8,-10], '#8c7146', 1.5);
            poly([-18,-31,-10,-43,10,-43,18,-31], '#4e463d', 2.6);
            poly([-14,-10,14,-10,17,-2,-17,-2], iron, 2.6);
            line('M-7 -29 L7 -11 M7 -29 L-7 -11', grain, 1.9);
        });
    }

    function pickaxe(x, y, angle, size) {
        at(x, y, angle, size, () => {
            poly([-8,16,-6,-94,6,-94,8,16], '#68492f');
            line('M-3 -63 L-4 -21', '#886344');
            poly([-7,-50,7,-53,7,-37,-7,-34], '#3e3027');
            line('M-6 -45 L6 -48 M-6 -39 L6 -42', '#79583b');
            path('M-10 -87 Q-39 -84 -60 -51 Q-34 -70 -9 -69 L8 -69 Q28 -68 39 -48 L55 -61 Q35 -85 10 -87Z',
                '#655f54', 3);
            path('M-53 -58 Q-27 -77 -6 -76 L14 -76 Q32 -75 47 -57 L39 -50 Q29 -70 9 -70 L-10 -70 Q-31 -71 -53 -58Z',
                '#433f38', 0);
            line('M-39 -73 Q-22 -84 -12 -83 M13 -83 Q30 -80 43 -68', '#837863');
            poly([34,-57,48,-68,55,-61,39,-48], '#827965');
            poly([-11,-87,-7,-90,10,-90,12,-70,8,-65,-10,-66], '#514d44', 2.5);
            circ(0, -77, 3.8, '#827661', 1.8);
        });
    }

    function rope(d) {
        line(d, ink, 7);
        line(d, '#5d4934', 3.5);
    }

    // Recess the north timbers into the cliff. Only loose stones reach
    // the inner edge of the prop, about 40 units past the movement line.
    function supports(span) {
        for (const sign of [-1, 1]) {
            post(sign * span, 0, sign * 0.05, 0.75);
            beam(sign * (span - 14), -24, 45, -sign * 0.86);
        }
        beam(0, -47, span * 2 + 46, -0.02);
        // Bury each footing separately. Leave the space under the lintel open.
        stone(-span, 14, 20, 13, 1, null, -0.2);
        stone(-span + 14, 22, 9, 6, 2);
        stone(span - 3, 12, 16, 12, 2);
        stone(span + 13, 17, 7, 5, 1);
    }

    const props = {
        top_adit() {
            path('M-65 11 L-62 -42 Q0 -57 62 -42 L65 11Z', ink);
            for (let x = -44; x <= 44; x += 22) {
                poly([x-9,9, x-6,-46, x+8,-46, x+9,9], sand.drift);
            }
            beam(0, -12, 115, -0.24);
            supports(61);
            lantern(44, 1, -0.08, 0.77);
            stone(9, 10, 28, 8, 1, null, 0.08);
            stone(-36, 23, 21, 13, 2);
            stone(-18, 33, 10, 7, 1);
        },
        top_brace() {
            post(0, 0, -0.06, 0.72);
            beam(-2, -38, 79, -0.09);
            stone(-16, 11, 23, 18, 2, sand.metal);
            stone(11, 15, 15, 10, 1, null, -0.35);
            stone(8, 31, 12, 9, 2);
        },
        top_lamps() {
            supports(51);
            rope('M-52 -38 Q-6 -4 54 -38');
            lantern(-10, 14, 0.12, 0.75);
            stone(34, 20, 19, 13, 2);
            stone(49, 33, 9, 7, 1);
        },
        top_collapse() {
            post(-32, 2, 0.23, 0.73, true);
            beam(0, -22, 123, 0.4);
            stone(22, -4, 42, 29, 2, sand.mineral);
            stone(-22, 9, 29, 20, 2);
            stone(33, 22, 11, 7, 1);
            stone(46, 20, 5, 4, 2);
            stone(-9, 30, 15, 11, 2);
        },
        bottom_pickaxe() {
            beam(0, 10, 127, -0.22);
            pickaxe(-23, 13, 0.36, 0.94);
            stone(-31, 29, 23, 14, 1, null, -0.25);
            stone(-12, 35, 9, 6, 2);
            stone(47, 13, 15, 10, 2, null, 0.3);
        },
        bottom_lantern() {
            post(7, 12, -0.19, 0.85);
            lantern(-6, -1, -0.09, 0.88);
            stone(15, 26, 21, 14, 1, null, -0.27);
            stone(-9, 24, 11, 8, 2);
            stone(-21, 32, 5, 4, 1);
        },
        bottom_fence() {
            post(-57, 14, 0.12, 1.07);
            post(53, 12, 0.29, 0.86, true);
            beam(-1, -9, 166, 0.17);
            rope('M-50 -40 Q6 3 62 -25');
            stone(-61, 29, 24, 17, 2, null, 0.14);
            stone(-37, 34, 11, 7, 1);
            stone(45, 28, 17, 12, 1);
            stone(61, 33, 8, 7, 2);
        },
        bottom_ore() {
            stone(-27, -5, 31, 25, 1);
            stone(8, -24, 45, 36, 2, sand.metal, -0.12);
            stone(44, -3, 19, 16, 2);
            stone(-11, 12, 16, 11, 2, null, -0.28);
            stone(6, 18, 7, 5, 1);
        },
        bottom_split() {
            post(-21, 21, -0.31, 0.87, true);
            beam(0, 2, 118, -0.39);
            stone(20, -14, 34, 29, 2, sand.mineral);
            stone(-26, 32, 21, 15, 1);
            stone(-44, 26, 10, 8, 2);
            stone(29, 14, 8, 5, 1);
        },
        side_lamp() {
            c.translate(-31, 0);
            post(1, 26, 0.07, 0.91);
            beam(16, -37, 88, 0.08);
            lantern(39, 25, 0.1, 1.04);
            stone(5, 41, 22, 14, 1, null, -0.16);
            stone(25, 45, 9, 6, 2);
        },
        side_vein() {
            c.translate(-23, 0);
            stone(10, -15, 26, 19, 1);
            stone(18, 3, 28, 22, 2, sand.paint, -0.26);
            stone(31, 23, 13, 11, 2);
            stone(-8, 21, 9, 7, 1);
        },
        side_shoring() {
            // A pulley on a cantilever, with a loose hook above broken ties.
            c.translate(-37, 0);
            post(-3, 36, -0.03, 1.14);
            beam(18, -29, 87, -0.82);
            beam(24, -62, 92, -0.14);
            rope('M-19 -5 L32 -76 Q49 -90 63 -69 L62 1');
            circ(48, -64, 18, iron, 2.6);
            circ(48, -64, 12, grain, 2);
            circ(48, -64, 5, bolt, 2);
            path('M60 -5 L65 -5 65 4 Q80 19 64 28 Q48 34 47 13 L55 19 Q63 26 66 16 L59 9Z',
                '#655f54', 2.4);
            beam(12, 55, 68, 0.42);
            stone(7, 76, 26, 17, 2, sand.metal);
            stone(-9, 56, 14, 16, 1, null, 0.22);
            stone(26, 69, 9, 6, 2);
        },
        side_cave_in() {
            // A derailed ore cart and the pick left in the spill below it.
            c.translate(-31, 0);
            at(21, -38, -0.32, 1, () => {
                for (const x of [-24, 24]) {
                    circ(x, 26, 12, iron, 2.5);
                    circ(x, 26, 5, bolt, 2);
                }
                stone(-20, -23, 19, 15, 2);
                stone(7, -27, 22, 19, 2, sand.metal);
                stone(28, -21, 15, 13, 1);
                poly([-45,-18, 44,-18, 33,21, -32,21], iron, 2.8);
                poly([-41,-11, 39,-11, 33,15, -31,15], '#5b5040', 1.8);
                for (const x of [-22, 0, 22]) line('M' + x + ' -7 v18', grain, 3);
                poly([-47,-23, 46,-23, 46,-13, -47,-13], '#655f54', 2.4);
                for (const x of [-38, 37]) circ(x, -18, 2.6, bolt);
            });
            pickaxe(-5, 75, 0.94, 0.73);
            stone(5, 64, 24, 22, 2, sand.mineral);
            stone(-11, 48, 16, 11, 1, null, -0.35);
            stone(27, 75, 9, 6, 2);
        },
    };
    return {band, corner, props};
}

// Fixed placements exercise every prop at least once. Runtime placement
// belongs to the game and is deliberately absent from the atlas metadata.
const preview_layout = {
    top: [
        ['top_brace', 216], ['top_adit', 506], ['top_collapse', 788],
        ['top_lamps', 1208], ['top_brace', 1494], ['top_collapse', 1810],
    ],
    bottom: [
        ['bottom_split', 188], ['bottom_lantern', 364], ['bottom_fence', 620],
        ['bottom_ore', 847], ['bottom_lantern', 1150, true], ['bottom_ore', 1326, true],
        ['bottom_pickaxe', 1514], ['bottom_split', 1650], ['bottom_fence', 1852, true],
    ],
    side: [
        ['side_lamp', 252, 1276], ['side_vein', 390, 812],
        ['side_shoring', 1250, 288], ['side_cave_in', 885, 527],
    ],
};

const pieces = [];
for (const edge of ['top', 'bottom', 'side']) {
    strides.forEach((stride, i) => pieces.push({
        id: edge + '_rubble_' + 'abcd'[i], kind: 'band_' + edge, stride,
        draw: (c, range) => mine(c, range).band(edge, stride, i),
    }));
}
for (const vertical of ['top', 'bottom']) {
    for (const horizontal of ['left', 'right']) {
        const kind = 'corner_' + vertical + '_' + horizontal;
        const variant = pieces.length - 12;
        pieces.push({id: kind, kind, draw: (c, range) => mine(c, range).corner(vertical, horizontal, variant)});
    }
}
for (const id of Object.keys(mine(null, null).props)) {
    const edge = id.split('_')[0];
    // Sandstone keeps its side props mostly inside the 64-unit visible margin.
    const inward_range = edge === 'side' ? [20, 40] : undefined;
    pieces.push({id, kind: 'prop_' + edge, inward_range, draw: (c, range) => mine(c, range).props[id]()});
}

module.exports = {base: sand.base, ground: sand.ink, backdrop: '#1f1a16', pieces, preview_layout};
