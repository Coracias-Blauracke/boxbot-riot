// Hollowmaul, the drummer: an arched back with nothing under it, one foreleg swollen into a maul and one limb
// that never stopped growing and swings a second maul over its head.
const { layer, close, size, layers } = require('./kit.cjs');
const K = require('./kit.cjs'), { hypot } = Math, N = require('./nest.cjs'), { P, ink, T, CALM, begin, ctx, part, fill, line, cut, tube, hull, spike, limb, cracks, lip, feeler, ring, frame, band, finish } = N, { sin, cos, PI } = Math;
const W = 1760, H = 1680, ground = 1610, unit = 270 / 1500;
const BACK = tube([[540, 900, 92], [600, 750, 122], [780, 610, 150], [1010, 560, 164], [1230, 640, 152], [1370, 820, 122], [1405, 1010, 84], [1370, 1160, 36]]);
const LG = require('./legs.cjs'), LT = T.stone[4], streak = (p, w, c = LT) => cut(p, w, c);
const sh = { cell: 80, jit: .22, facet: .92 };
// Hips, knees and feet. Too lean for this body, but legs: each from under a rim of the shell, or from the far side.
// hip, foot, the two lengths and the side the knee bends to; the knee follows
const kneeOf = (h, f, a, b, side) => { const d = hypot(f[0] - h[0], f[1] - h[1]), u = (a * a - b * b + d * d) / (2 * d), v = Math.sqrt(a * a - u * u) * side, x = (f[0] - h[0]) / d, y = (f[1] - h[1]) / d; return [h[0] + x * u - y * v, h[1] + y * u + x * v]; };
const LG0 = (hip, foot, a, b, side, o) => ({ hip, foot, knee: kneeOf(hip, [foot[0], foot[1] - 10], a, b, side), ...o });
const LEGS = { f1: LG0([800, 960], [920, 1570], 322, 432, -1, { r: 36, far: true }), f2: LG0([1292, 842], [1412, 1570], 318, 458, 1, { r: 38, far: true }), r1: LG0([1276, 684], [1250, 1578], 424, 500, 1, { r: 46, bow: 16, shinBow: 26 }), r2: LG0([1380, 806], [1604, 1578], 326, 560, -1, { r: 50, bow: 24, shinBow: 30 }) };
function legs() { for (const k in LEGS) { const l = LG.leg(LEGS[k]); layer(k + '_up'); l.up(); layer(k + '_lo'); l.low(); } }
function hollow() {
    // What it throws ripens under the roof of the empty chest.
    for (const [nm, lift] of [['glow', 0], ['glow_hot', .22]]) layer(nm) || part([[930, 700], [1010, 690], [1130, 700], [1180, 800], [1130, 920], [1040, 970], [950, 890], [920, 770]], T.brew, { facet: .6, cell: 44, R: 80, w: 11, lift }, () => { cut([[960, 730], [1000, 800], [1040, 850]], 14, T.brew[4]); cut([[1070, 720], [1090, 780], [1060, 850]], 11, T.brew[0]); });
    // Ribs that close on nothing.
    for (const [x, y, l, k] of [[870, 680, 1, 1], [968, 680, 1.12, 2], [1064, 690, 1.14, 3], [1152, 716, 1, 4]]) layer('rib' + k) || part([[x - 30, y, 1], [x - 33, y + 130 * l], [x - 80, y + 300 * l], [x - 190, y + 452 * l, 1], [x - 50, y + 350 * l], [x + 13, y + 150 * l], [x + 26, y, 1]], T.stone, { ...sh, k, R: 30, w: 12, cast: 14 }, () => { streak([[x - 22, y + 40], [x - 30, y + 150 * l], [x - 70, y + 290 * l]], 15, P.shell_edge); cut([[x + 20, y + 60], [x + 4, y + 190 * l], [x - 60, y + 340 * l]], 15, T.stone[0]); });
}
function back() {
    layer('back_flesh'); part(hull(BACK, 0, .66, .7, -.6, 18), T.flesh, { facet: .4, cell: 50, R: 60, w: 12, lift: -.15 }, () => { for (let i = 0; i < 12; i++) cut([BACK.pt(.06 + i * .08, .7), BACK.pt(.07 + i * .08, -.1), BACK.pt(.06 + i * .08, -.8)], 13, T.flesh[0]); });
    // The end of the abdomen: two rings and a round tip, drawn as one piece, for one hinge under the last rim.
    layer('abdomen'); { const A = tube([[1362, 776, 96], [1388, 880, 100], [1404, 976, 84], [1402, 1064, 62], [1380, 1136, 34]]), ringOf = (a, b, lift) => { const e = [A.pt(b - .01, 1.08, 1), A.pt(b + .012, .5), A.pt(b + .012, -.4), A.pt(b - .01, -1.08, 1)]; part([A.pt(a, .98), A.pt((a + b) / 2, 1.04), ...e, A.pt((a + b) / 2, -1.04), A.pt(a, -.98)], T.stone, { R: 60, dome: .8, w: 13, cast: 18, lift }, () => { lip(e, 9, P.shell_edge); streak([A.pt(a + .04, -.5), A.pt((a + b) / 2, -.56), A.pt(b - .07, -.5)], 19); streak([A.pt(a + .06, -.14), A.pt((a + b) / 2, -.18), A.pt(b - .09, -.14)], 9); }); };
        part([A.pt(.58, 1), A.pt(.76, .98), A.pt(.9, .92), A.pt(.985, .6), A.pt(1, 0), A.pt(.985, -.6), A.pt(.9, -.92), A.pt(.76, -.98), A.pt(.58, -1)], T.stone, { R: 50, dome: .9, w: 13, cast: 0, lift: -.1 }, () => { streak([A.pt(.74, -.5), A.pt(.84, -.5), A.pt(.94, -.34)], 15); }); ringOf(0, .66, -.06); }
    // Six rings of shell, each ending in a rim over the next; the third grew over its neighbours.
    [[.84, .985], [.70, .87], [.555, .73], [.02, .20], [.17, .345], [.31, .60]].forEach(([a, b], i) => {
        let big = i === 5; const s = .06;
        layer('back' + i); part([BACK.pt(a, 1.02, 1), BACK.pt((a + b) / 2, big ? 1.2 : 1.1), BACK.pt(b - .04, big ? 1.22 : 1.14), BACK.pt(b + .03, big ? 1.5 : i === 3 ? 1.15 : 1.42, 1), BACK.pt(b + .012, 1.05, 1), BACK.pt(b + .018, .5), BACK.pt(b + .012, -.2), BACK.pt(b + .02, -.96, 1), BACK.pt(b - s * .5, -.8, 1), BACK.pt((a + b) / 2, -1.12, 1), BACK.pt(a + s * .4, -.78, 1), BACK.pt(a, -.98, 1), BACK.pt(a + .02, 0)], T.stone, { ...(big ? CALM : sh), k: 10 + i, stretch: [1.4, 1, BACK.at((a + b) / 2).a], R: 60, dome: .8, w: 13, cast: 24, rim: P.shell_edge, lift: big ? .02 : -.06 }, () => { lip([BACK.pt(b + .012, 1.05), BACK.pt(b + .018, .5), BACK.pt(b + .012, -.2), BACK.pt(b + .022, -1.1)], 11, P.shell_edge); streak([BACK.pt(a + (b - a) * .2, .62), BACK.pt((a + b) / 2, .74), BACK.pt(b - .05, .62)], big ? 30 : 18); big = false; streak([BACK.pt(a + (b - a) * .3, .3), BACK.pt((a + b) / 2, .38), BACK.pt(b - .07, .3)], 11); if (big) cracks([[BACK.pt(b - .01, .3), BACK.pt(b - .06, .2), BACK.pt(b - .1, .36)]], 12, T.stone[0], T.stone[4]); });
    });
}

function head() {
    // Hangs low in front: a cicada's blunt face, all eye, and a needle folded under it.
    layer('arm_up'); limb([[470, 1010, 24], [430, 1100, 22], [440, 1180, 14]], T.dark); layer('arm_lo'); limb([[440, 1172, 16], [414, 1250, 11], [370, 1300, 5]], T.dark);
    for (const [x, y, r, k] of [[520, 890, 92, 1], [456, 920, 84, 2]]) layer('neck' + k) || part(ring(x, y, 48, r, 10, 0, .5), T.stone, { ...sh, k, R: 34, w: 12, lift: -.1 }, () => streak([[x - 26, y - r * .7], [x - 34, y - r * .2], [x - 20, y + r * .3]], 12));
    feeler([[330, 800, 13], [250, 730, 11], [150, 720, 9], [84, 770, 6]], 5, T.stone, 9, 'fe');
    layer('needle'); spike(236, 1030, 1.75, 250, 62, 60, T.tooth, { k: 3, w: 12 });
    layer('head'); part([[470, 850, 1], [400, 790], [290, 790], [170, 850, 1], [104, 960, 1], [128, 1040], [176, 1066], [200, 1118, 1], [286, 1100], [356, 1108], [440, 1040], [500, 980, 1]], T.stone, { ...sh, R: 60, dome: .75, w: 13, lift: -.05 }, () => { streak([[150, 980], [176, 1030], [240, 1066]], 13); for (let i = 1; i < 4; i++) cut([[140 + i * 14, 970 + i * 24], [200 + i * 16, 990 + i * 22], [260 + i * 20, 1030 + i * 16]], 10, T.stone[0]); });
    const e = [[214, 930], [262, 880], [350, 870], [412, 912], [416, 970], [350, 1010], [266, 996]];
    part(e, T.eye, { facet: 0, R: 80, dome: .6, w: 12, cast: 0 }, () => { for (let j = -3; j < 4; j++) for (let i = -4; i < 5; i++) { const h = ring(318 + (i + (j & 1) * .5) * 44, 940 + j * 38, 25, 25, 6, PI / 6).map(p => [...p, 1]); line([...h, h[0]], 6, P.shell_wet_earth); } });
    part([[96, 912, 1], [196, 816], [320, 768], [450, 790], [590, 760, 1], [530, 900, 1], [440, 950, 1], [404, 908], [310, 888], [226, 930, 1]], T.stone, { R: 50, dome: .6, w: 13, cast: 22, lift: .02 }, () => { streak([[170, 860], [250, 812], [350, 796]], 24); streak([[390, 812], [460, 818], [540, 786]], 15); lip([[226, 930], [310, 888], [404, 908], [440, 950]], 8, P.shell_edge); });
}
// One organ in two sizes: a stalk that flares into a worn striking face. f is a frame pointing at the ground.
function mallet(f, s, o) {
    // Every moult left its cap on: the club is a stack of them, and the last one is worn flat by the floor.
    const q = (l, d, k) => f(l * s, d * s, k), sq = Math.sqrt(s);
    spike(...q(330, 190), Math.atan2(q(0, 1)[1] - q(0, 0)[1], q(0, 1)[0] - q(0, 0)[0]) - .5, 110 * s, 90 * s, -20 * s, T.tooth, { w: 11 });
    part([q(330, 196, 1), q(420, 222), q(478, 176, 1), q(496, 90, 1), q(486, 10, 1), q(500, -70, 1), q(476, -168, 1), q(410, -214), q(330, -190, 1)], T.tooth, { cell: 80 * s, jit: .28, facet: .92, stretch: [1, 1.6, 0], R: 50 * s, dome: .7, w: 13, lift: -.1 }, () => cracks([[q(490, 10), q(450, 30), q(410, 14)], [q(496, 92), q(450, 104), q(420, 130)], [q(500, -70), q(456, -90), q(420, -76)]], 13 * sq, P.shell_wet_earth, P.porcelain));
    // from the widest up: top, bottom, half widths, teeth of the edge
    for (const [a, b, u, v, off, j] of [[176, 388, 188, 236, 6, [44, -26, 22, -34, 38]], [56, 262, 150, 222, -14, [-10, 40, -22, 30]], [-30, 128, 78, 176, 10, [36, -20, 26]]]) {
        const e = j.map((d, i) => q(b + d, off + v - 2 * v * (i + 1) / (j.length + 1), 1)), all = [q(b - 26, off + v + 6, 1), ...e, q(b - 20, off - v - 8, 1)];
        part([q(a, u * .96, 1), q((a + b) / 2, off * .5 + (u + v) / 2 + 12), ...all, q((a + b) / 2, off * .5 - (u + v) / 2 - 10), q(a, -u * .96, 1), q(a - 14, 0)], T.stone, { ...(s === 1 && a === 176 ? CALM : { cell: 100 * s, jit: .16, facet: .92 }), R: 70 * s, dome: 1, w: 13, cast: 22 * sq, lift: -.03, ...o, k: a }, () => { lip(all, 9 * sq, P.shell_edge, ink, 5); const m = (a + b) / 2; streak([q(a + 8, u * .62), q(m, (u + v) / 2 * .72), q(b - 50, v * .74)], 30 * sq); streak([q(a + 14, u * .22), q(m, v * .3), q(b - 70, v * .32)], 15 * sq); });
    }
}
// What is raw where a limb has come through the shell: fibres, no line between them and the shell.
const raw = (t, a, b, w, us) => { for (const [u, e] of us) cut([t.pt(a, u), t.pt((a + b * e) / 2, u * .96), t.pt(b * e, u * .86)], w, u > 0 ? T.flesh[2] : T.flesh[0], 1); };
function maul() {
    // The thick arm stands in a hole worn into the near flank. The shell arches over its shoulder, and the arm swings under that arch.
    layer('sh_hole'); part([[566, 850], [574, 730], [640, 640], [750, 610], [860, 660], [900, 760], [880, 860], [800, 930], [660, 940]], T.flesh, { R: 60, w: 13, cast: 0, lift: -.42 }, () => { for (let i = 0; i < 18; i++) { const u = i * PI / 9, c = cos(u), q = sin(u); cut([[734 + c * 168, 776 + q * 166], [734 + c * 120, 776 + q * 118], [734 + c * 60, 776 + q * 60]], i % 3 ? 17 : 11, i % 3 ? '#35201a' : T.flesh[2], 1); } });
    layer('sh_arch'); const arch = [[588, 858], [588, 740], [638, 634], [750, 588], [874, 640], [924, 752], [908, 862]], inner = [[868, 842, 1], [874, 764], [834, 694], [748, 654], [664, 682], [606, 756], [592, 868, 1]];
    part([...arch.map((p, i) => i % 6 ? p : [...p, 1]), ...inner], T.stone, { R: 40, dome: .5, w: 0, cast: 0, lift: .02 }, () => { lip(inner, 8, P.shell_edge); streak([[572, 740], [640, 634], [750, 596]], 17); cut([[846, 640], [820, 668], [812, 690]], 11, T.stone[0]); cut([[600, 690], [626, 704], [632, 726]], 10, T.stone[0]); }); line(inner, 13); line([[868, 842], [904, 858], [924, 790]], 11); void (() => {});
    const t = tube([[735, 742, 112], [716, 860, 138], [668, 984, 112], [634, 1090, 92]]);
    layer('maul_flesh'); part(LG.outline(t, 16).reverse(), T.flesh, { R: 90, dome: .7, w: 13, cast: 26, lift: -.06, th: [.02, .28, .62, .95] }, () => { const g = ctx(), str = (u0, u1, a, b, w, c) => cut([t.pt(a, u0), t.pt(a + (b - a) * .35, u0 * .75 + u1 * .25), t.pt(a + (b - a) * .7, u0 * .2 + u1 * .8), t.pt(b, u1)], w, c);
        str(.5, -.05, -.02, 1.02, 62, T.flesh[3]); str(-.3, -.72, .0, 1.02, 46, T.flesh[1]); for (const q of [[.86, .5, .04, .96, 15], [.18, -.38, .0, 1.02, 19], [.02, -.3, .3, .86, 7], [-.16, -.62, .1, 1, 11], [-.62, -.9, .1, .9, 15], [.66, .2, .2, .78, 7]]) str(...q, T.flesh[0]); str(.74, .36, .14, .62, 13, T.flesh[4]); str(.4, .06, .3, .74, 10, T.flesh[4]); str(.3, .0, .66, .96, 7, T.flesh[4]); });
    layer('maul'); mallet(frame(632, 1076, PI / 2), 1, { k: 3 });
    const pl = (pts, k, fn) => part(pts, T.stone, { ...sh, k, R: 60, dome: .9, w: 13, cast: 22 }, fn), ee = [[768, 1078, 1], [704, 1066, 1], [640, 1118, 1], [576, 1080, 1], [512, 1096, 1]];
    layer('elbow'); pl([[534, 956, 1], [640, 974], [738, 938, 1], [766, 1010], ...ee, [510, 1020]], 5, () => { lip(ee, 9, P.shell_edge); streak([[540, 980], [536, 1020], [552, 1062]], 18); streak([[600, 992], [610, 1030], [606, 1064]], 10); });
    // the shoulder's own shell: a cap on the muscle, its root lost under the arch
    const pe = [[858, 884, 1], [784, 858, 1], [736, 934, 1], [668, 884, 1], [590, 902, 1]];
    layer('pauldron'); pl([[612, 760], [660, 690], [748, 660], [836, 700], [872, 790], ...pe, [588, 830]], 4, () => { lip(pe, 9, P.shell_edge); streak([[618, 800], [644, 738], [704, 696]], 24); streak([[660, 820], [676, 770], [716, 736]], 11); });
    spike(716, 768, -2.2, 96, 66, 26, T.tooth, { w: 11, cast: 14 });
}
// The long limb: shoulder in the back, two elbows, a wrist. Every length is drawn from joint to joint.
const J = { sh: [1205, 575], el: [1660, 480], el2: [1309, 56], wr: [508, 205] };
// A point l along a bone and v to its right.
const along = (a, b) => { const d = hypot(b[0] - a[0], b[1] - a[1]), x = (b[0] - a[0]) / d, y = (b[1] - a[1]) / d; return (l, v, r) => [a[0] + x * l * d - y * v, a[1] + y * l * d + x * v, r]; };
function longLimb() {
    const K2 = K.path, hole = [[1092, 640, 1], [1080, 560], [1112, 500, 1], [1150, 470], [1214, 446, 1], [1262, 462], [1304, 490, 1], [1326, 560], [1318, 628, 1], [1276, 676], [1216, 690, 1], [1140, 684]];
    // The shell of the back, burst from inside.
    layer('socket'); const C0 = [1205, 572], shard = (i, j, k, d) => { const a = hole[i], b = hole[j], m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2], l = hypot(m[0] - C0[0], m[1] - C0[1]), u = [(m[0] - C0[0]) / l, (m[1] - C0[1]) / l]; part([[a[0] - u[0] * 8, a[1] - u[1] * 8, 1], [m[0] + u[0] * k + u[1] * d, m[1] + u[1] * k - u[0] * d, 1], [b[0] - u[0] * 8, b[1] - u[1] * 8, 1]], T.stone, { R: 20, w: 12, cast: 10, lift: .08 }, () => cut([[a[0] + u[0] * 6, a[1] + u[1] * 6], [m[0] + u[0] * k * .4, m[1] + u[1] * k * .4], [m[0] + u[0] * k * .9 + u[1] * d, m[1] + u[1] * k * .9 - u[0] * d]], 13, LT)); };
    for (const q of [[[1086, 560], [1040, 540], [1022, 556], [980, 530]], [[1120, 680], [1092, 716], [1098, 742], [1066, 768]], [[1318, 640], [1346, 668], [1344, 700]]]) { cut(q.map(p => [p[0] + 4, p[1] + 6]), 11, LT, 1); cut(q, 20, ink, 1); }
    shard(0, 2, 92, 10); shard(2, 4, 104, -18); shard(4, 6, 66, 12); shard(6, 8, 58, -8);
    part(hole, T.deep, { R: 30, w: 13, cast: 0 }, () => { const g = ctx(); g.strokeStyle = T.flesh[1]; g.lineWidth = 62; g.stroke(K2(hole)); g.strokeStyle = T.flesh[0]; g.lineWidth = 30; g.stroke(K2(hole)); for (let i = 0; i < 22; i++) { const a = i * PI / 11 + .1, c = cos(a), s = sin(a); cut([[1205 + c * 112, 572 + s * 104], [1205 + c * 84, 572 + s * 78]], 11, i % 2 ? T.flesh[2] : T.flesh[0]); } });
    // The near side of the hole: the back plate itself, broken off uneven, two flakes bent outwards.
    layer('socket_lip'); { const e = [[1084, 596, 1], [1112, 652, 1], [1142, 638, 1], [1160, 694, 1], [1216, 682, 1], [1242, 704, 1], [1290, 662, 1], [1306, 672, 1], [1338, 622, 1]], low = [[1342, 626, 1], [1380, 668, 1], [1362, 712, 1], [1376, 756, 1], [1300, 748, 1], [1268, 778, 1], [1176, 764, 1], [1096, 758, 1]];
        part([...e, ...low, [1060, 750], [1060, 650]], T.stone, { R: 60, dome: .3, w: 0, cast: 0, lift: -.06 }, () => { lip(e, 7, P.shell_edge); lip(low, 8, P.shell_edge); cut([[1242, 704], [1250, 728], [1240, 756]], 10, T.stone[0]); cut([[1076, 668], [1092, 700], [1136, 722]], 13, LT); }); line(e, 13); line(low, 13);
        const flake = (p, hi) => part(p, T.stone, { R: 16, w: 11, cast: 9, lift: .1 }, () => cut(hi, 12, LT)); flake([[1106, 642, 1], [1146, 634, 1], [1166, 696, 1], [1128, 736, 1], [1118, 690]], [[1120, 652], [1130, 684], [1132, 716]]); flake([[1288, 660, 1], [1310, 668, 1], [1330, 704, 1], [1300, 692]], [[1296, 668], [1306, 682], [1318, 694]]); }
    // Upper arm: raw muscle at the root, shell from there on, and an elbow that runs out into a spur.
    layer('limb3'); { const A = along(J.sh, J.el), t = tube([A(.36, 0, 108), A(.56, -4, 100), A(.78, -2, 76), A(1, 0, 54)]), c = [t.pt(.06, 1.1, 1), t.pt(-.0, .7, 1), t.pt(.10, .3, 1), t.pt(.0, -.15, 1), t.pt(.1, -.55, 1), t.pt(.02, -1.1, 1)];
        LG.spurred([A(.46, -2, 106), A(.56, -4, 100), A(.78, -2, 76), A(1, 0, 54)], T.stone, { cast: 0 }, .22, 42)(); part([...c, t.pt(.3, -1.1), t.pt(.34, -.5), t.pt(.34, .5), t.pt(.3, 1.1)], T.stone, { R: 60, dome: .6, w: 0, cast: 0 }, () => { lip(c, 9, P.shell_edge); streak([t.pt(.14, .6), t.pt(.24, .64), t.pt(.34, .56)], 22); }); line(c, 13); line([c[0], t.pt(.2, 1.1), t.pt(.34, 1.06)], 13); line([c[5], t.pt(.2, -1.08), t.pt(.34, -1.04)], 13); }
    for (const [nm, [x, y], rr] of [['ball1', J.wr, 36], ['ball2', J.el2, 33], ['ball3', J.el, 52]]) { layer(nm); part(ring(x, y, rr, rr, 10), T.flesh, { w: 12, R: rr, dome: .9, lift: -.1 }, () => { cut([[x - rr * .6, y - rr], [x - rr * .2, y], [x - rr * .5, y + rr]], 9, T.flesh[0]); cut([[x + rr * .2, y - rr], [x + rr * .5, y], [x + rr * .2, y + rr]], 9, T.flesh[0]); }); }
    // Overlapping sleeves: every moult left one on, each thinner than the last.
    const sleeves = (t, list, grow) => list.forEach(([a, b, u], i) => { const e = [t.pt(b - .02, 1.16 * u, 1), t.pt(b + .012, .5), t.pt(b + .012, -.5), t.pt(b - .02, -1.16 * u, 1)]; part([t.pt(a, .96), t.pt((a + b) / 2, 1.06), ...e, t.pt((a + b) / 2, -1.06), t.pt(a, -.96), t.pt(a - .02, 0)], T.stone, { R: 60, dome: .7, w: 12, cast: 16 }, () => { lip(e, 7, P.shell_edge); streak([t.pt(a + .03, grow * .5), t.pt((a + b) / 2, grow * .6), t.pt(b - .05, grow * .5)], t.at((a + b) / 2).r * .5); streak([t.pt(a + .05, grow * .08), t.pt((a + b) / 2, grow * .14), t.pt(b - .07, grow * .08)], t.at((a + b) / 2).r * .2); }); });
    layer('limb2'); { const A = along(J.el, J.el2), q = [[...J.el, 46], A(.27, 16, 76), A(.62, 8, 54), [...J.el2, 36]]; LG.spurred(q, T.stone, { cast: 0 }, -.5, 30)(); const t = tube(q), e = [t.pt(.52, 1.25, 1), t.pt(.565, .5), t.pt(.565, -.5), t.pt(.52, -1.25, 1)]; part([t.pt(.03, .9), t.pt(.3, 1.1), ...e, t.pt(.3, -1.1), t.pt(.03, -.9), t.pt(0, 0)], T.stone, { R: 70, dome: .8, w: 12, cast: 16 }, () => { lip(e, 8, P.shell_edge); streak([t.pt(.1, -.5), t.pt(.28, -.6), t.pt(.48, -.52)], 30); streak([t.pt(.14, -.1), t.pt(.28, -.16), t.pt(.44, -.1)], 12); }); }
    layer('limb1'); { const A = along(J.el2, J.wr), t = tube([[...J.el2, 34], A(.22, 22, 58), A(.45, 26, 47), A(.74, 16, 35), [...J.wr, 27]]); for (const [a, l] of [[.3, 96], [.56, 84], [.8, 64]]) spike(...t.pt(a, .7), t.at(a).a - PI / 2 - .4, l, l * .6, -10, T.tooth, { w: 10 }); part(LG.outline(t, 18), T.stone, { R: 40, dome: .7, w: 12, cast: 16, lift: -.12 }); sleeves(t, [[.70, .93, 1], [.38, .68, 1.02], [.02, .40, 1.06]], -1); }
    // The wrist: raw, narrow, with the knuckles of the maul closing over it.
    layer('limb_maul'); { const f = frame(508, 200, PI / 2), t = tube([[508, 176, 26], [512, 214, 36], [508, 262, 46]]); part(hull(t), T.flesh, { R: 40, w: 12, cast: 0, lift: -.05 }, () => { for (const u of [-.6, 0, .5]) cut([t.pt(.05, u), t.pt(.5, u * 1.1), t.pt(1, u)], 9, T.flesh[0]); }); mallet(frame(508, 232, PI / 2), .545, { k: 8 }); }
}
function orb() {
    layer('orb'); part(ring(1000, 400, 150, 146, 14), T.brew, { facet: .7, cell: 62, R: 130, dome: .9, w: 12, lift: .06 }, () => { cut([[900, 360], [960, 420], [940, 500]], 13, T.brew[1]); cut([[1060, 310], [1100, 380], [1070, 470]], 13, T.brew[1]); cut([[930, 320], [990, 296], [1040, 310]], 15, T.brew[4]); });
    layer('shot'); part(ring(1000, 400, 88, 86, 11), T.brew, { facet: .7, cell: 46, R: 76, dome: .9, w: 15, lift: .1 }, () => cut([[950, 372], [980, 346], [1020, 344]], 15, T.brew[4]));
}
size(1760, 1680); legs(); hollow(); back(); head(); maul(); longLimb(); orb(); close();
module.exports = { LEGS, J, BACK, W, H, ground: 1570, unit };
