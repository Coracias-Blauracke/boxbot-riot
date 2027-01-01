// Rifthead, the charger: a head split by a second one, and the halves that became jaws.
const K = require('./kit.cjs'), { layer, close, size } = K;
const N = require('./nest.cjs'), { P, ink, T, ctx, path, part, fill, line, cut, tube, hull, lip, joints, ring } = N, L = require('./elegs.cjs'), { sin, cos, PI, min, max, hypot, atan2 } = Math;
const W = 2000, H = 1300, unit = 330 / 1700, S = { sharp: 1 };
const LIT = P.bone, EDGE = P.shell_edge, DARK = '#3a271d', F = T.flesh;
const SH = T.sand, JOINT = ['#2a1e18', '#4a3628', '#7c6650', '#94795c', '#b39a75'], BELLY = ['#1f1713', '#33251d', '#4d392c', '#5e4838', '#7a6048'], AB = ['#33241c', '#5a4332', '#8a6f53', '#9c8262', '#bba27c'];
const NEAR = ['#4a3326', '#70553e', '#a58d69', '#cdb994'], FAR = ['#1f1814', '#33271f', '#4b3c2f', '#6b5641'], SKIN = { near: [F[1], F[2]], far: ['#3d2420', '#542e28'] }, CLAW = [P.shell_sand, P.shell_edge, P.porcelain], FCLAW = ['#6b5b47', '#8d7a60', '#a8957a'];
const fl = (p, c) => { const g = ctx(); g.fillStyle = c; g.fill(path(p)); };
const streak = (p, w, c = LIT) => cut(p, w, c);
// One skin, several shapes: a common line round all of them, none between.
function body(shapes, w, C, fn) { const g = ctx(), pp = shapes.map(s => path(s)); g.strokeStyle = ink; g.lineWidth = w * 2; if (w) pp.forEach(p => g.stroke(p)); g.fillStyle = C; pp.forEach(p => g.fill(p)); const all = new (require('@napi-rs/canvas').Path2D)(); pp.forEach(p => all.addPath(p)); g.save(); g.clip(all); fn(); g.restore(); }
// A thorn grown out of the shell: its foot runs out into the plate without a line, only the point is bone.
function thorn(x, y, ang, len, wid, bend, { C = [DARK, '#7d6347', '#bda682', '#cdb994'], tip = .46, w = 11 } = {}) {
    const ca = cos(ang), sa = sin(ang), f = (l, s, k) => { const q = [x + ca * l - sa * s, y + sa * l + ca * s]; if (k) q.push(1); return q; }, g = ctx();
    const A = [[-len * .03, -wid * 1.05], [len * .09, -wid * .62], [len * .34, -wid * .36 + bend * .16], [len * .68, -wid * .17 + bend * .58], [len, bend]], Z = [[-len * .03, wid * 1.05], [len * .09, wid * .62], [len * .34, wid * .36 + bend * .16], [len * .66, wid * .15 + bend * .5], [len, bend]];
    const edge = s => { const t = tube(s.map(([l, v], i) => [...f(l, v), [.5, w * .7, w, w, w * .9][i]])); g.fillStyle = ink; g.fill(path(hull(t, 0, 1, 1, -1, 20))); const e = t.at(1); g.beginPath(); g.arc(e.x, e.y, w * .9, 0, 7); g.fill(); }; edge(A); edge(Z);
    const all = [...A.slice(0, 4).map(q => f(...q)), f(len, bend, 1), ...Z.slice(0, 4).reverse().map(q => f(...q))]; all[0].push(1); all[all.length - 1].push(1);
    g.save(); g.clip(path(all)); fl(all, C[2]);
    fl([f(-len * .1, wid * .12, 1), f(len * .3, wid * .06 + bend * .16), f(len * .7, bend * .55), f(len, bend, 1), f(len, wid * 2, 1), f(-len * .1, wid * 2, 1)], C[1]);
    fl([f(len * tip, -wid, 1), f(len * (tip + .13), -wid * .12 + bend * .4, 1), f(len * (tip + .02), bend * .34, 1), f(len * (tip + .12), wid * .5 + bend * .3, 1), f(len * 1.2, wid, 1), f(len * 1.2, -wid, 1)], P.shell_edge);
    fl([f(len * (tip + .1), bend * .36 + wid * .05, 1), f(len, bend, 1), f(len, wid, 1), f(len * (tip + .1), wid, 1)], '#9a845f');
    cut([f(len * .1, -wid * .34), f(len * .4, -wid * .2 + bend * .2), f(len * .93, bend * .88)], wid * .17, P.porcelain); g.restore();
}
// --- the body: three rings of shell, each over the next one behind it, as on any insect. A leg comes from under each.
const LEG = { f1: [[1072, 870], [930, 962], [948, 1138]], f2: [[1450, 850], [1590, 940], [1555, 1138]], fore: [[1250, 850], [1366, 970], [1204, 1066]], sm: [[1368, 860], [1502, 965], [1432, 1145]], loc: [[1484, 800], [1742, 352], [1806, 1052]] };
function farLegs() { L.leg('f1', LEG.f1, { r: 40, C: FAR, skin: SKIN.far, claw: FCLAW, w: 9, shinBow: 14 }); L.leg('f2', LEG.f2, { r: 42, C: FAR, skin: SKIN.far, claw: FCLAW, w: 9, shinBow: 16 }); }
const ABT = tube([[1420, 610, 200], [1560, 680, 172], [1660, 790, 132], [1716, 905, 90], [1724, 1010, 34]]), AB_PIV = [[1470, 640], [1560, 690], [1634, 765], [1688, 850], [1716, 925]];
function abdomen() {
    layer('ab4'); part([ABT.pt(.74, 1, 1), ABT.pt(.88, 1), ABT.pt(.97, .8), ABT.pt(1, .3), ABT.pt(1, -.4), ABT.pt(.96, -.9), ABT.pt(.88, -1), ABT.pt(.74, -1, 1)], AB, { R: 46, dome: .9, w: 12, cast: 0, lift: -.06 }, () => { streak([ABT.pt(.8, .46), ABT.pt(.9, .5), ABT.pt(.98, .3)], 14, AB[4]); });
    [[.55, .86], [.36, .68], [.17, .48], [0, .28]].forEach(([a, b], i) => { layer('ab' + (3 - i)); const e = [ABT.pt(b - .02, 1.07, 1), ABT.pt(b + .03, .5), ABT.pt(b + .035, -.2), ABT.pt(b - .01, -1.06, 1)];
        part([ABT.pt(a, 1, 1), ABT.pt((a + b) / 2, 1.05), ...e, ABT.pt((a + b) / 2, -1.03), ABT.pt(a, -1, 1)], AB, { R: 70, dome: .85, w: 12, cast: 0, lift: -.04, ...S }, () => { lip(e, 9, AB[4]); streak([ABT.pt(a + .02, .58), ABT.pt((a + b) / 2, .66), ABT.pt(b - .03, .62)], 15, '#a98f6c'); }); });
}
function plate(nm, top, rear, low, front, o, marks) {
    layer(nm); const e = [...rear, ...low.slice(1)]; part([...top, ...e, ...front], SH, { R: 64, dome: .62, w: 13, cast: 0, ...o }, () => { lip(e, 10, EDGE); marks && marks(); });
}
function bodyRings() {
    layer('belly'); part([[1120, 800, 1], [1300, 760], [1560, 740], [1600, 800], [1560, 880], [1440, 920], [1290, 926], [1160, 906]], BELLY, { R: 50, dome: .7, w: 12, cast: 0 }, () => { for (const x of [1230, 1330, 1430, 1520]) cut([[x, 830], [x + 12, 880], [x + 2, 930]], 9, BELLY[0]); });
    plate('p3', [[1330, 330, 1], [1420, 336], [1484, 372, 1]], [[1484, 372, 1], [1538, 470], [1562, 600], [1552, 730], [1520, 830, 1]], [[1520, 830, 1], [1440, 880], [1350, 890, 1]], [[1300, 600]], { lift: -.05 }, () => { streak([[1440, 372], [1494, 470], [1514, 590]], 18); streak([[1414, 420], [1458, 510], [1472, 600]], 9, EDGE); });
    layer('p3'.replace('3', '3t')); thorn(1478, 384, -.92, 150, 46, 26);
    // the cup the great thigh sits in: the lower lobe of the third ring
    layer('cup'); { const [x, y] = LEG.loc[0], o = (a, r, k) => { const q = [x + cos(a) * r, y + sin(a) * r]; if (k) q.push(1); return q; }, e = [o(-2.75, 104, 1), o(2.95, 66), o(2.2, 40), o(1.1, 34), o(.3, 62), o(-.14, 106, 1)];
        part([...e, o(.35, 116), o(.95, 118), o(1.6, 112), o(2.2, 124), o(2.7, 150, 1), o(-2.9, 156, 1)], SH, { R: 44, dome: .7, w: 13, cast: 12, lift: -.05, ...S }, () => { lip(e, 9, EDGE); streak([o(2.75, 110), o(2.3, 88), o(1.8, 78)], 14); }); }
    plate('p2', [[1240, 268, 1], [1330, 262], [1402, 300, 1]], [[1402, 300, 1], [1454, 410], [1474, 560], [1462, 710], [1420, 850, 1]], [[1420, 850, 1], [1330, 894], [1240, 900, 1]], [[1200, 600]], { lift: 0 }, () => { streak([[1392, 316], [1436, 430], [1450, 540]], 16); streak([[1440, 680], [1424, 750], [1396, 816]], 12, EDGE); });
    plate('p1', [[1130, 236, 1], [1230, 210], [1330, 246, 1]], [[1330, 246, 1], [1392, 360], [1410, 470], [1446, 566, 1], [1412, 650], [1396, 740], [1346, 864, 1]], [[1346, 864, 1], [1236, 900], [1130, 880, 1]], [[1100, 560]], { lift: .04 }, () => { streak([[1270, 262], [1340, 390], [1364, 530]], 30); streak([[1244, 330], [1296, 440], [1312, 580]], 12, EDGE); streak([[1368, 650], [1346, 740], [1306, 820]], 14, EDGE); N.cracks([[[1300, 640], [1322, 660], [1318, 700], [1340, 724]]], 9, '#3a271d', '#8d7152'); });
    layer('p1t'); thorn(1326, 262, -1.10, 210, 62, 40);
}
function locust() {
    // One hind leg took everything the others should have had: a cup, a thigh, a knee with a spur, a long shin, a foot.
    const [hip, kn, an] = LEG.loc, C = NEAR, w = 12;
    const sn = tube([[...kn, 30], [1796, 440, 42], [1832, 575, 44], [1852, 750, 35], [1838, 915, 27], [...an, 25]]), ls = 1;
    layer('loc_lo'); for (const [t, l, a] of [[.36, 74, .34], [.54, 64, .5], [.72, 50, .66]]) { const s = sn.pt(t, .5); thorn(s[0], s[1], a, l + 16, 32, -14, { w: 8, tip: .3, C: [DARK, C[1], C[1], C[2]] }); }
    const g = () => ctx(); body([L.outline(sn, 18)], w, C[2], () => {
        fl([...Array.from({ length: 13 }, (_, i) => sn.pt(i / 12, .16 + .14 * sin(i * .9))), ...Array.from({ length: 13 }, (_, i) => sn.pt(1 - i / 12, 1.7))], C[1]); fl(L.ribbon(sn, .2, .96, .6, 1.5), C[0]); fl(L.ribbon(sn, .1, .62, -.34, -.74), C[3]); fl(L.ribbon(sn, .66, .92, -.3, -.66), C[3]); cut([sn.pt(.93, -1), sn.pt(.90, 0), sn.pt(.93, 1)], 9, C[0]); });
    // the foot: ankle, one joint, a great claw forward and a heel spur
    layer('loc_foot'); { const ft = tube([[1806, 1060, 30], [1776, 1096, 31], [1736, 1116, 24], [1690, 1122, 20], [1628, 1144, 2]]), heel = [[1800, 1050, 1], [1838, 1070], [1862, 1100], [1872, 1142, 1], [1834, 1124], [1790, 1116, 1]];
        body([heel, L.outline(ft, 14, 0, .8).slice(0, 15).concat([[1628, 1144, 1]], L.outline(ft, 14, 0, .8).slice(18)), ring(1806, 1058, 31, 31, 12)], w, C[2], () => { fl([ft.pt(0, -.1), ft.pt(.3, .0), ft.pt(.6, .1), [1628, 1148, 1], [1700, 1200, 1], [1900, 1200, 1], [1890, 1040, 1]], C[1]); fl([[1690, 1080, 1], [1716, 1108, 1], [1700, 1118, 1], [1712, 1160, 1], [1600, 1170, 1], [1600, 1080, 1]], P.shell_edge); cut([[1700, 1118], [1668, 1124], [1634, 1142]], 9, P.porcelain); fl([[1890, 1096, 1], [1856, 1104, 1], [1846, 1122, 1], [1830, 1150, 1], [1890, 1160, 1]], P.shell_edge); streak([[1782, 1072], [1752, 1096], [1722, 1106]], 11, C[3]); cut([[1734, 1086], [1746, 1112], [1738, 1146]], 8, C[0]); }); }
    layer('loc_up'); { const th = tube([[...hip, 70], [1542, 682, 110], [1618, 546, 99], [1688, 436, 64], [...kn, 50]]), o = L.outline(th, 16), a = -.78, q = (l, v, k) => { const z = [kn[0] + cos(a) * l - sin(a) * v, kn[1] + sin(a) * l + cos(a) * v]; if (k) z.push(1); return z; };
        const e = th.at(0); o.push(...[-.6, 0, .6].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u - e.dx * e.r * z, e.y + e.ny * e.r * u - e.dy * e.r * z]; }));
        body([[q(-30, -44), q(40, -36), q(84, -26), q(154, -46, 1), q(92, 6), q(46, 34), q(-20, 48)], o], 13, C[2], () => {
            const sd = L.litOf(th); fl([...Array.from({ length: 13 }, (_, i) => th.pt(i / 12, -sd * (.2 + .1 * sin(i)))), ...Array.from({ length: 13 }, (_, i) => th.pt(1 - i / 12, -sd * 1.7))], C[1]); fl(L.ribbon(th, .12, .98, -sd * .66, -sd * 1.6), C[0]);
            // the old marks of its kind, one behind the other down the thigh
            for (let i = 0; i < 5; i++) { const u = .24 + i * .125; const v = -sd * .12; fl([th.pt(u - .05, v, 1), th.pt(u + .0, v + sd * .30), th.pt(u + .05, v + sd * .46, 1), th.pt(u + .035, v + sd * .1), th.pt(u + .07, v - sd * .42, 1), th.pt(u + .0, v - sd * .3)], i % 2 ? '#7d6246' : C[1]); }
            streak([th.pt(.1, sd * .62), th.pt(.4, sd * .68), th.pt(.86, sd * .5)], 24, C[3]); streak([th.pt(.3, sd * .84), th.pt(.5, sd * .86), th.pt(.7, sd * .82)], 9, P.porcelain);
            // raw where it comes out of its cup
            const arc = [-1.3, -.87, -.43, 0, .43, .87, 1.3].map(u => th.pt(.10 - .05 * u * u, u)); fl([[...th.pt(0, -3), 1], ...arc, [...th.pt(0, 3), 1], [...hip.map((v, i) => v + [-90, 160][i]), 1]], F[0]); for (const [u, l, k] of [[-.78, .2, 26], [-.42, .30, 30], [-.05, .24, 34], [.32, .31, 30], [.7, .22, 28]]) cut([th.pt(.04, u), th.pt(l * .6, u * .97), th.pt(l, u * .9)], k * .8, u * sd > 0 ? '#84402f' : F[1], 1);
            cut([th.pt(.91, -1), th.pt(.95, 0), th.pt(.91, 1)], 11, C[0]); fl([q(66, -80, 1), q(96, -16, 1), q(80, 0, 1), q(100, 40, 1), q(190, 40, 1), q(190, -90, 1)], P.shell_edge); cut([q(-10, -22), q(50, -18), q(134, -38)], 13, P.porcelain); }); }
}
function smallLegs() { L.leg('sm', LEG.sm, { r: 46, C: NEAR, skin: SKIN.near, claw: CLAW, w: 10, shinBow: 16 }); }
function foreleg() {
    // the thick one that stops all the weight: short thigh, heavy shin, three claws to dig with
    const [hip, kn, an] = LEG.fore, C = NEAR; L.leg('fore', LEG.fore, { r: 76, C, skin: SKIN.near, w: 11, bow: 18, kn: .62 });
    layer('fore_lo'); const sn = tube([[...kn, 41], [1346, 1020, 50], [1296, 1054, 45], [1240, 1070, 36], [...an, 31]]); body([L.outline(sn, 14)], 11, C[2], () => { const s = L.litOf(sn); L.shade(sn, C, s); streak([sn.pt(.2, s * .5), sn.pt(.45, s * .56), sn.pt(.7, s * .5)], 12, P.bone); });
    { const e = [[1236, 1004, 1], [1196, 1022], [1146, 1060, 1], [1180, 1070], [1198, 1084], [1206, 1120, 1], [1240, 1108]]; part([...e, [1268, 1096, 1], [1300, 1050, 1], [1264, 1014, 1]], SH, { R: 26, dome: .7, w: 0, cast: 8, ...S }, () => { lip(e, 7, LIT); streak([[1246, 1026], [1212, 1046], [1184, 1058]], 13); cut([[1284, 1076], [1256, 1084], [1224, 1104]], 14, SH[1]); }); cut([[1230, 1006], [1262, 1012], [1284, 1030]], 11, ink); line(e, 11); }
    layer('fore_foot'); const toe = (p, c, k) => { const t = tube(p), n = tube(c);
        part(hull(n, 0, 1, 1, -1, 14, true), T.tooth, { R: 20, dome: .6, w: 11, cast: 0, ...S }, () => { fl([n.pt(-.02, 3, 1), n.pt(.34, 1.4, 1), n.pt(.26, 0), n.pt(.36, -1.6, 1), n.pt(-.02, -3, 1)], DARK); cut([n.pt(.36, -.5), n.pt(.62, -.5), n.pt(.97, -.2)], 11, '#fbf5e6'); fl([n.pt(.36, .25, 1), n.pt(.7, .3), n.pt(1, 0, 1), n.pt(.8, 2, 1), n.pt(.3, 2, 1)], P.shell_sand); });
        for (const [a, b] of k === 3 ? [[.44, 1], [-.02, .58]] : [[-.02, .96]]) { const e = [t.pt(b - .04, 1.12, 1), t.pt(b + .07, .2, 1), t.pt(b - .02, -1.14, 1)]; part([t.pt(a, .9, 1), ...e, t.pt((a + b) / 2, -1.02, 1), t.pt(a, -.9, 1)], SH, { R: 18, dome: .7, w: 10, cast: 8, lift: -.04, k, ...S }, () => { lip(e, 5, LIT, ink, 4); streak([t.pt(a + .08, -.5), t.pt((a + b) / 2, -.62), t.pt(b - .1, -.56)], 12); }); } };
    toe([[1222, 1070, 31], [1232, 1092, 28], [1230, 1114, 23]], [[1234, 1098, 24], [1232, 1120, 20], [1212, 1138, 11], [1180, 1151, 1]], 1); toe([[1198, 1068, 33], [1168, 1094, 30], [1146, 1108, 25]], [[1160, 1098, 26], [1128, 1110, 22], [1096, 1126, 13], [1060, 1151, 1]], 2); toe([[1194, 1054, 34], [1140, 1064, 31], [1100, 1080, 26]], [[1116, 1070, 27], [1068, 1080, 24], [1020, 1104, 14], [978, 1150, 1]], 3);
}
Object.assign(module.exports, { W, H, unit, LEG, AB_PIV, F, SH, JOINT });
// --- neck between the jaws and the body: three rings in each other
const NECK = [[1196, 566, 1], [1140, 576, 2]];
function neck() { NECK.forEach(([x, y], i) => { layer('neck' + i); const o = (a, r = 1, k) => { const q = [x + cos(a) * 104 * r, y + sin(a) * (322 - i * 8) * r]; if (k) q.push(1); return q; }, e = [-1.5, -1, -.5, 0, .5, 1, 1.5].map(a => o(a)); part([...e, o(2.2), o(3.1), o(4)], JOINT, { R: 44, dome: .7, w: 12, cast: 0, lift: .03 }, () => { lip(e.map(([a, b]) => [a - 2, b]), 8, JOINT[4]); streak([o(-1.05, .66), o(-.6, .7), o(-.1, .72)], 15, '#c0a884'); }); }); }
// --- the eyes: a hollow with a thick rim, the ball in it, a lid above and a roll below
const SOCK = [[-136, 34, 1], [128, -52, 1], [146, 0], [104, 54], [12, 76], [-80, 64]];
function eye(nm, [x, y, r, s], tones = SH) {
    const m = (p) => { const X = p[0] * s, Y = p[1] * s, q = [x + X * cos(r) - Y * sin(r), y + X * sin(r) + Y * cos(r)]; if (p[2]) q.push(1); return q; }, z = p => p.map(m);
    layer(nm + '_sock'); part(z(SOCK), ['#120e0c', '#1b1512', '#1b1512', '#1b1512', '#241b16'], { w: 0, cast: 0, ...S });
    layer(nm + '_ball'); part(ring(...m([2, 6]), 108 * s, 76 * s, 16, 0, r), T.eye, { R: 50 * s, dome: .8, w: 9 * s, cast: 0 }, () => { fill(z([[-120, 30, 1], [-50, 42], [30, 34], [120, 0, 1], [120, 100, 1], [-120, 100, 1]]), '#a8702e'); });
    layer(nm + '_slit'); fill(z([[-2, -74, 1], [10, 0], [-6, 72, 1], [-22, 0]]), ink);
    layer(nm + '_glint'); fill(z([[-62, 20], [-46, 12], [-36, 18], [-50, 32]]), P.porcelain);
    layer(nm + '_lid'); part(z([[-180, -160, 1], [200, -200, 1], [200, -66, 1], [-180, 58, 1]]), tones, { R: 20 * s, dome: .2, w: 12 * s, cast: 0, lift: -.34, ...S }, () => cut(z([[-130, 30], [0, -12], [150, -61]]), 9 * s, EDGE));
    layer(nm + '_low'); part(z([[-180, 160, 1], [-150, 10], [-80, 40], [0, 48], [80, 38], [150, 14], [180, 160, 1]]), tones, { R: 18 * s, dome: .2, w: 10 * s, cast: 0, lift: -.14, ...S }, () => cut(z([[-90, 50], [0, 59], [90, 48]]), 9 * s, EDGE));
    return z(SOCK);
}
// the ridge over an eye: thick at the back, hard below, running out in a beak at the front
function ridge(nm, [x, y, r, s], tones) { const m = p => { const X = p[0] * s, Y = p[1] * s, q = [x + X * cos(r) - Y * sin(r), y + X * sin(r) + Y * cos(r)]; if (p[2]) q.push(1); return q; }, z = p => p.map(m); layer(nm);
    const low = [[-190, 50, 1], [-60, -2, 1], [150, -74, 1]], top = [[-190, 50], [-148, -18], [-76, -76], [30, -126], [120, -140]];
    part(z([...low, [214, -96], [200, -130], [120, -140], [30, -126], [-76, -76], [-148, -18]]), tones, { R: 30 * s, dome: .5, w: 0, cast: 0, lift: .05, ...S }, () => { streak(z([[-140, 0], [-50, -64], [60, -102]]), 17 * s, tones === SH ? P.porcelain : tones[4]); cut(z([[-150, 28], [-50, -16], [150, -86]]), 14 * s, tones[1]); });
    // its upper line dies away in the shell, the lower one is the hard edge over the eye
    const g = ctx(), w = max(4.5, 6.5 * s), run = (p, f) => { const t = tube(z(p).map(([a, b], i) => [a, b, max(.3, w * f(i / (p.length - 1)))])); g.fillStyle = ink; g.fill(path(hull(t, 0, 1, 1, -1, 16))); }; run(top, q => 1.1 - q * 1.05); run([low[0], [-60, -2], [60, -42], [150, -74], [206, -98]], q => q < .7 ? 1.15 : 1.15 - (q - .7) * 3.6); }
// the raised rim round a hollow, one skin with the shell
function rim(E, k = 1.24, tones = SH) { const [x, y, r, s] = E, m = p => { const X = p[0] * s * k, Y = p[1] * s * k * 1.12, q = [x + X * cos(r) - Y * sin(r), y + X * sin(r) + Y * cos(r)]; if (p[2]) q.push(1); return q; }; part(SOCK.map(m), tones, { R: 20, dome: .2, w: 10, cast: 8, lift: -.02, worn: 30 }); }
module.exports.SOCK = SOCK;
const EU = [888, 360, 0, 1], EL = [918, 906, -.06, .84], EN = [862, 606, .02, .50];
// --- the second head: skin still soft, a neck that runs back into the throat
const NK = tube([[1160, 742, 84], [1110, 712, 86], [1050, 682, 84], [985, 655, 80]]), NKN = 5, NROOT = [975, 655];
const RAW = ['#3a2019', '#68382b', '#96604d', '#b67e67', '#deb69a'];
function newHead() {
    for (let i = 0; i < NKN; i++) { layer('nk' + i); const u = (i + .5) / NKN, s = NK.at(u), d = ['#1d100e', '#2c1714', '#45211c', '#5f2c26', '#7d4036'], dark = i / (NKN - 1), o = (a, r = 1, k) => { const X = cos(a) * 40 * r, Y = sin(a) * s.r * r, c = s.a + PI, q = [s.x + X * cos(c) - Y * sin(c), s.y + X * sin(c) + Y * cos(c)]; if (k) q.push(1); return q; }, mix = (a, b) => '#' + [1, 3, 5].map(j => Math.round(parseInt(a.slice(j, j + 2), 16) * (1 - dark) + parseInt(b.slice(j, j + 2), 16) * dark).toString(16).padStart(2, '0')).join('');
        part(ring(0, 0, 1, 1, 14).map(([a, b]) => o(atan2(b, a))), d.map((c, j) => mix(c, RAW[j])), { R: 32, dome: .9, w: 10, cast: 0, lift: -.04 }, () => { streak([o(.95, .74), o(.6, .78), o(.2, .78)], 9, mix(d[4], RAW[4])); }); }
    joints([[861, 545, 15], [830, 486, 11], [770, 464, 9], [704, 486, 7], [680, 534, 5]], 5, RAW, 8, 'nf');

    const tooth = (x, y, a, l, w) => { const f = (q, s) => [x + cos(a) * q - sin(a) * s, y + sin(a) * q + cos(a) * s]; part([[...f(-10, -w), 1], f(l * .5, -w * .5), [...f(l, 0), 1], f(l * .5, w * .5), [...f(-10, w), 1]], T.tooth, { R: 9, w: 7, cast: 0, ...S }); };
    layer('nh_low'); for (const [x, y, l, w] of [[776, 722, 30, 11], [826, 722, 34, 12], [880, 720, 26, 10]]) tooth(x, y, -1.75, l, w);
    part([[1010, 660, 1], [1020, 720], [980, 774], [900, 792], [820, 778], [750, 744], [700, 694, 1], [752, 718], [800, 726], [860, 726], [920, 706]], RAW, { R: 40, dome: .8, w: 11, cast: 8, lift: -.02, ...S }, () => { fl([[690, 680, 1], [776, 708, 1], [756, 728, 1], [774, 744, 1], [758, 770, 1], [680, 740, 1]], P.shell_edge); cut([[706, 700], [726, 718], [756, 732]], 9, P.porcelain); streak([[800, 744], [860, 748], [930, 732]], 12, RAW[4]); });
    layer('nh_top'); for (const [x, y, l, w] of [[756, 640, 30, 11], [806, 646, 36, 13], [860, 652, 28, 11]]) tooth(x, y, 1.45, l, w);
    part([[1030, 660, 1], [1036, 600], [1000, 548], [930, 518], [860, 520], [790, 546], [730, 596], [684, 676, 1], [734, 648], [790, 642], [850, 650], [910, 664], [970, 690]], RAW, { R: 50, dome: .8, w: 11, cast: 10, lift: .02, ...S }, () => {
        fl([[780, 530, 1], [764, 586, 1], [782, 604, 1], [756, 622, 1], [766, 660, 1], [670, 700, 1], [670, 580, 1]], P.shell_edge); cut([[768, 566], [734, 606], [698, 658]], 13, P.porcelain); streak([[806, 556], [868, 534], [940, 540]], 15, RAW[4]); streak([[960, 580], [992, 616], [1000, 650]], 10, RAW[4]);
        // it is already splitting too
        cut([[936, 508], [926, 548], [942, 566], [936, 590]], 12, '#2a1210'); cut([[930, 546], [906, 560], [896, 574]], 7, '#2a1210'); });
    rim(EN, 1.3, RAW); module.exports.SN = eye('en', EN, RAW); ridge('en_brow', EN, RAW); layer('nf_ring'); part(ring(862, 542, 27, 18, 10, 0, -.15), RAW, { R: 8, w: 4, ink: RAW[1], cast: 0 }); fill(ring(861, 539, 18, 11, 10, 0, -.15), ink);
}
// --- the jaws
const UP = tube([[1090, 520, 170], [960, 360, 165], [790, 262, 150], [600, 240, 122], [420, 300, 94], [270, 420, 62], [185, 590, 2]], -1);
const LO = tube([[1120, 800, 150], [980, 900, 135], [820, 965, 118], [640, 975, 108], [470, 925, 86], [330, 830, 56], [235, 680, 2]], -1);
// Teeth sit in a gum: the roots go in behind a roll of flesh that swells round each of them.
function teeth(t, sd, from, to, list) {
    for (const [a, w, u, lean] of list) { const r = [t.pt(a - w, .5 * sd, 1), t.pt(a - w * .62 + lean * .2, (.5 + (u - .5) * .5) * sd), t.pt(a + lean, u * sd, 1), t.pt(a + w * .42 + lean * .4, (.5 + (u - .5) * .45) * sd), t.pt(a + w, .5 * sd, 1)]; part(r, T.tooth, { R: 20, dome: .5, w: 10, cast: 0, ...S }, () => cut([t.pt(a - w * .2 + lean * .1, .7 * sd), t.pt(a + lean * .6, (.6 + (u - .6) * .55) * sd), t.pt(a + lean * .95, (.6 + (u - .6) * .92) * sd)], 9, P.porcelain)); }
    const n = 46, e = [], top = []; for (let i = 0; i <= n; i++) { const a = from + (to - from) * i / n; let b = .78; for (const [c, w] of list) b += .20 * Math.exp(-(((a - c) / (w * 1.0)) ** 2)); const q = min(1, i / 4, (n - i) / 4); e.push(t.pt(a, (.45 + (b - .45) * q) * sd)); top.unshift(t.pt(a, .34 * sd)); } e[0].push(1); e[n].push(1);
    part([...e, ...top], [F[0], F[1], '#86402f', '#a25643', '#c98a76'], { R: 20, dome: .2, w: 9, cast: 8, lift: -.02, ...S }, () => { for (const [c, w] of list) cut([t.pt(c - w * .6, .84 * sd), t.pt(c, .9 * sd), t.pt(c + w * .6, .84 * sd)], 9, '#cf9a86'); });
}
const lining = (t, a, b, u0, u1, k = 0) => part(hull(t, a, b, u0, u1, 16), ['#1d0d0b', '#35150f', '#521f19', '#6a2a22', '#8a3d32'], { R: 40, w: k ? 0 : 11, cast: 0 }, () => { for (let i = k; i < 8; i++) { const q = a + .05 + i * .1; cut([t.pt(q, u0), t.pt(q + .014, (u0 + u1) / 2), t.pt(q - .004, u1)], 12, '#1d0d0b'); } });
// A layer of growth over the one before it: its front edge is broken, thick, and throws a shadow.
function growth(t, t0, t1, uo, ui, front, low, marks, o = {}) { const a = [], n = 6; for (let i = 0; i <= n; i++) a.push(t.pt(t0 + (t1 - t0) * i / n, uo)); a[0].push(1); a[n].push(1); const e = [t.pt(t1, uo, 1)]; front.forEach(([k, d, c]) => e.push(t.pt(t1 + d, uo + (ui - uo) * k, c))); const l = low.map((d, i) => t.pt(t1 + (t0 - t1) * i / (low.length - 1), ui + d, i === 0 ? 1 : 0)); e.push(l[0]);
    part([...a, ...e.slice(1), ...l.slice(1)], SH, { R: 50, dome: .55, w: 12, cast: 22, worn: 16, ...o }, () => { lip(e, 8, LIT); marks && marks(); }); }
const grow = (t, list, w, c) => list.forEach(p => streak(p.map(q => t.pt(...q)), w, c));
function upperJaw() {
    joints([[741, 232, 25], [712, 140, 19], [590, 58, 16], [440, 40, 13], [300, 98, 10], [236, 190, 7]], 9, SH, 9, 'uf');
    layer('upper'); lining(UP, .05, .9, .1, -.74);
    teeth(UP, -1, .26, .9, [[.80, .046, 1.9, .03], [.675, .052, 2.1, .03], [.55, .046, 1.62, .025], [.43, .05, 1.8, .025]]);
    part(hull(UP, .66, 1, 1.12, -.66, 14, true), T.tooth, { R: 46, dome: .6, w: 13, cast: 14 }, () => { grow(UP, [[[.74, .74], [.84, .72], [.95, .6]]], 20, P.porcelain); cut([UP.pt(.74, .14), UP.pt(.85, .06), UP.pt(.96, .1)], 12, P.shell_sand); });
    growth(UP, .54, .79, 1.14, -.5, [[.14, .012], [.27, .066, 1], [.33, .02], [.42, -.012], [.55, .004], [.66, .03, 1], [.73, -.006], [.86, -.02]], [-.02, .04, -.05, .03, 0], () => { grow(UP, [[[.58, .76], [.68, .78], [.77, .74]], [[.60, .46], [.67, .48], [.73, .45]]], 15, LIT); N.cracks([[UP.pt(.80, .1), UP.pt(.745, .02), UP.pt(.715, .14), UP.pt(.67, .08)]], 10); });
    growth(UP, .34, .61, 1.17, -.46, [[.12, .002], [.24, .014], [.36, .048, 1], [.42, .008], [.55, -.014], [.68, -.004], [.80, .032, 1], [.86, .004]], [-.03, .05, -.04, .03, 0], () => { grow(UP, [[[.45, .8], [.52, .82], [.595, .78]], [[.46, .5], [.53, .52], [.58, .49]]], 18, LIT); N.cracks([[UP.pt(.63, .3), UP.pt(.58, .22), UP.pt(.545, .32), UP.pt(.505, .26)], [UP.pt(.56, .26), UP.pt(.545, .12), UP.pt(.515, .06)]], 10); });
    // the cranium: the calm part of the whole animal
    { const back = [UP.pt(.10, 1.16, 1), [1176, 380], [1194, 470], [1176, 552], [1126, 604], [1062, 618, 1]], front = [UP.pt(.455, 1.2, 1), UP.pt(.438, .9), UP.pt(.452, .66), UP.pt(.488, .5, 1), UP.pt(.452, .38), UP.pt(.424, .12), UP.pt(.43, -.12), UP.pt(.41, -.42, 1)];
        part([...back.slice().reverse(), UP.pt(.18, 1.2), UP.pt(.28, 1.21), UP.pt(.38, 1.2), ...front, UP.pt(.34, -.56), [860, 498], [950, 516], [1016, 566]], SH, { R: 76, dome: .8, cx: 900, cy: 380, rx: 290, ry: 270, w: 13, cast: 26, lift: .03, ...S }, () => { lip(back, 11, EDGE); lip(front, 9, LIT);
            grow(UP, [[[.14, .86], [.26, .96], [.41, .9]]], 30, LIT); grow(UP, [[[.2, .66], [.28, .72], [.36, .7]]], 12, LIT);
            // where the split began: a seam that never healed
            const z = [[1172, 372], [1136, 356], [1114, 374], [1072, 352], [1058, 322]]; cut(z.map(([a, b]) => [a + 2, b + 7]), 8, '#8d7152'); cut(z, 14, '#3a271d', 1); cut([[1114, 374], [1108, 404], [1086, 420]], 9, '#3a271d'); streak([[1160, 470], [1146, 532], [1106, 576]], 13, EDGE); }); }
    thorn(...UP.pt(.245, 1.13), -1.0, 190, 58, 52); thorn(...UP.pt(.40, 1.12), -1.42, 104, 42, 30);
    rim(EU); module.exports.SU = eye('eu', EU);
    // the brow: one heavy ridge running back into the cranium
    ridge('up_brow', EU, SH);
    layer('uf_ring'); part(ring(744, 232, 44, 30, 12, 0, -.12), SH, { R: 16, w: 5, ink: '#70553e', cast: 0, lift: .12 }); fill(ring(742, 226, 29, 17, 12, 0, -.12), ink);
}
function lowerJaw() {
    joints([[717, 1040, 23], [664, 1096, 18], [550, 1120, 15], [420, 1112, 12], [340, 1078, 8]], 6, SH, 9, 'lf');
    layer('lower'); lining(LO, .03, .88, .74, -.1, 3); cut([LO.pt(.02, .7), LO.pt(.16, .76), LO.pt(.34, .74)], 15, ink);
    teeth(LO, 1, .24, .86, [[.755, .046, 1.95, .03], [.63, .046, 1.6, .025], [.50, .05, 1.85, .025], [.375, .042, 1.5, .02]]);
    part(hull(LO, .6, 1, .64, -1.12, 14, true), T.tooth, { R: 46, dome: .6, w: 13, cast: 12 }, () => { grow(LO, [[[.76, .3], [.86, .28], [.96, .2]]], 17, P.porcelain); cut([LO.pt(.78, -.34), LO.pt(.87, -.3), LO.pt(.95, -.3)], 11, P.shell_sand); });
    growth(LO, .42, .76, -1.16, .58, [[.14, .0], [.25, .03, 1], [.32, -.004], [.46, -.014], [.60, .012], [.72, .062, 1], [.78, .016], [.90, .004]], [.02, -.04, .04, -.03, 0], () => { grow(LO, [[[.54, .3], [.64, .34], [.74, .3]]], 15, LIT); N.cracks([[LO.pt(.77, -.2), LO.pt(.72, -.12), LO.pt(.69, -.26), LO.pt(.645, -.18)]], 10); }, { lift: -.03 });
    { const front = [LO.pt(.51, .58, 1), LO.pt(.495, .3), LO.pt(.51, .1), LO.pt(.55, -.04, 1), LO.pt(.51, -.18), LO.pt(.485, -.46), LO.pt(.492, -.8), LO.pt(.47, -1.2, 1)], back = [LO.pt(.17, -1.14, 1), [1150, 916], [1208, 800], [1202, 704], [1164, 648], [1118, 650, 1]];
        part([[1076, 706], [1040, 760], LO.pt(.16, .48), LO.pt(.24, .58), LO.pt(.34, .58), LO.pt(.44, .6), ...front, LO.pt(.36, -1.19), LO.pt(.22, -1.15), ...back], SH, { R: 70, dome: .75, cx: 860, cy: 900, rx: 380, ry: 190, w: 13, cast: 20, lift: -.02, ...S }, () => { lip(front, 9, LIT); lip(back, 10, EDGE); streak([[1160, 720], [1160, 790], [1120, 860]], 12, EDGE); cut([LO.pt(.14, -.84), LO.pt(.28, -.88), LO.pt(.42, -.84)], 16, DARK); }); }
    rim(EL); module.exports.SL = eye('el', EL);
    ridge('lo_ridge', EL, SH);
    // and a swelling below the eye
    layer('lo_brow'); { const up = [[752, 974], [796, 988], [872, 968], [960, 930], [1038, 878], [1100, 806]], b = [[...up[0], 1], ...up.slice(1, -1), [...up[5], 1], [1090, 884], [1032, 958], [946, 1008], [860, 1032], [790, 1018]]; const g = ctx(); g.save(); g.translate(0, 18); part(b, ['#70553e', '#8a6e52', '#aa9471', '#c3af8b', '#d8cbae'], { R: 30, dome: .5, w: 0, cast: 0, lift: -.02, ...S }, () => { streak([[806, 1006], [884, 988], [972, 946]], 15, LIT); streak([[1000, 924], [1050, 884], [1080, 842]], 9, EDGE); }); cut(up, 15, ink); cut([[776, 1014], [864, 1040], [956, 1014], [1046, 956], [1098, 880]], 11, DARK); g.restore(); }
    layer('lf_ring'); part(ring(718, 1040, 40, 27, 12, 0, .1), SH, { R: 14, w: 5, ink: '#503629', cast: 0, lift: -.04 }); fill(ring(716, 1047, 27, 16, 12, 0, .1), ink);
}
size(W, H); farLegs(); abdomen(); bodyRings(); locust(); smallLegs(); foreleg(); neck(); newHead(); lowerJaw(); upperJaw(); close();
Object.assign(module.exports, { UP, LO, NECK, NK, NKN, NROOT, EU, EL, EN, RAW });
