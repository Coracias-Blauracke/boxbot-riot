// The front half of Gazewing: a plated thorax with a closed belly, a neck, a blind head with a mouth, and two feelers that sit in sockets.
const K = require('./kit.cjs'), N = require('./nest.cjs'), { layer } = K, { P, ink, T, ctx, part, fill, line, cut, tube, hull, spike, frame } = N, { sin, cos, PI } = Math, { outline } = require('./gaze_legs.cjs');
const B = T.bleach, MID = '#a3977f', LOW = '#6f6353', DEEP = '#43392f', LIT = '#d3c6ac', sq = { sharp: 1 };
const SOFT = ['#3a3028', '#5d5143', '#8a7d68', '#a89a82', '#c3b69d'];
// the light rim a plate ends in
const rimmed = (pts, w = 20) => { line(pts, w * 2 + 12, ink); line(pts, w * 2, LIT); line(pts.map(([x, y]) => [x + 2, y + 9]), w * 1.1, MID); };
function thorax() {
    layer('under'); part([[384, 1000, 1], [376, 1072], [408, 1128], [486, 1164], [590, 1164], [668, 1122], [694, 1040], [690, 980, 1]], B, { R: 50, dome: .7, w: 13, cast: 18, lift: -.62 }, () => { for (const [x, d] of [[462, -8], [566, 6]]) cut([[x, 1090], [x + d, 1130], [x + d * .6, 1176]], 12, ink); cut([[420, 1116], [484, 1142], [548, 1146]], 9, LOW); });
    // three plates, each over the next; every one ends in its own rim
    layer('plates'); const plate = (out, back, low, lights) => part(out, B, { R: 60, dome: .8, w: 13, cast: 16, lift: -.04, up: .02, sharp: 1 }, () => { rimmed(low, 11); for (const [p, w] of lights) cut(p, w, LIT); });
    // the rear one hangs as a narrow lappet, the middle one as a broad shield that ends over the middle leg, the front one is half under the fur
    plate([[580, 900, 1], [650, 912], [698, 962], [710, 1030], [692, 1108, 1], [650, 1100], [600, 1070], [576, 1040, 1]], [], [[692, 1108], [650, 1100], [600, 1070]], [[[[660, 950], [684, 1000], [684, 1056]], 12]]);
    plate([[440, 880, 1], [540, 868], [620, 894], [656, 960], [652, 1036], [618, 1092], [556, 1142, 1], [500, 1130], [446, 1104, 1]], [], [[656, 1000], [650, 1040], [618, 1092], [556, 1142], [500, 1130], [446, 1104]], [[[[626, 1000], [616, 1046], [574, 1092]], 15], [[[596, 1004], [586, 1036], [560, 1066]], 8]]);
    plate([[398, 902, 1], [456, 890], [506, 940], [516, 1016], [492, 1074], [438, 1116, 1], [400, 1104], [376, 1076, 1], [372, 1000], [378, 940]], [], [[516, 1000], [512, 1030], [492, 1074], [438, 1116], [400, 1104]], [[[[482, 980], [480, 1022], [456, 1062]], 13]]);
    // the hinge: a small saddle of shell over the roots of both wings, closed all round
    layer('hinge'); part([[432, 962], [444, 922], [492, 896], [560, 890], [628, 906], [690, 946, 1], [640, 968], [580, 984], [516, 992], [462, 986]], B, { R: 34, dome: .8, w: 13, cast: 16, up: .1, sharp: 1 }, () => { cut([[462, 958], [540, 960], [668, 942]], 10, DEEP); cut([[468, 940], [512, 920], [590, 918]], 14, LIT); cut([[500, 974], [548, 972], [600, 964]], 8, LIT); });
}
// Short fur, in locks. base: where it is rooted; dir: where it points.
function fur(base, len, n, tones, k, w = 11) {
    const t = tube(base.map(p => [...p, 1]), -1), tips = [], pts = [];
    for (let i = 0; i < n; i++) { const a = t.at((i + .5) / n), b = t.at(i / n), h = K.hash(i, k, 7), l = len(i / (n - 1)) * (.82 + .36 * h), dx = a.nx * .94 + a.dx * .42, dy = a.ny * .94 + a.dy * .42; pts.push([b.x + b.nx * l * .28, b.y + b.ny * l * .28, 1], [a.x + a.nx * l * .5 - a.dx * 5, a.y + a.ny * l * .5 - a.dy * 5], [a.x + dx * l, a.y + dy * l, 1]); tips.push([[a.x - a.nx * 20, a.y - a.ny * 20], [a.x + a.nx * l * .4, a.y + a.ny * l * .4], [a.x + dx * l * .86, a.y + dy * l * .86]]); }
    const e = t.at(1), s = t.at(0); pts.push([e.x + e.nx * 8, e.y + e.ny * 8, 1], [e.x - e.nx * 12, e.y - e.ny * 12]); for (let i = 5; i > 0; i--) { const q = t.at(i / 6); pts.push([q.x - q.nx * 34, q.y - q.ny * 34]); } pts.push([s.x - s.nx * 34, s.y - s.ny * 34, 1]);
    part(pts, [tones[0], tones[1], tones[1], tones[1], tones[1]], { R: 20, w, cast: 14, sharp: 1, fin: { th: [-.3, 2, 3, 4] } }, () => { for (const q of tips) { cut(q.map(([x, y]) => [x + 3, y + 9]), 12, tones[0], 1); cut(q.map(([x, y]) => [x - 1, y - 5]), 12, tones[2], 1); } });
}
function collar() {
    layer('fur'); const c = [[414, 1098], [388, 1068], [374, 1010], [380, 946], [420, 898], [468, 884]].reverse();
    const b = c.map(([x, y]) => [x + 22, y]); fur(b, u => 58 - 22 * Math.abs(u - .5), 9, [LOW, '#8d806a', MID], 3); fur(b.map(([x, y]) => [x + 30, y + 4]), u => 50 - 14 * Math.abs(u - .5), 8, ['#94876f', '#bfb199', '#e0d5bf'], 5);
}
// Three soft rings. The rig lets each take a share of what the head does.
const NECK = [[372, 1000, 70, 84], [338, 996, 62, 76], [306, 990, 56, 70]];
function neck() { NECK.forEach(([x, y, rx, ry], i) => { layer('neck' + i); part(Array.from({ length: 14 }, (_, j) => { const a = j * PI / 7; return [x + cos(a) * rx * .62 - sin(a) * 8, y + sin(a) * ry]; }), SOFT, { R: 34, dome: .9, w: 12, cast: 12, lift: -.2 }, () => { cut([[x - 24, y - ry * .5], [x - 32, y - ry * .05], [x - 26, y + ry * .35]], 9, SOFT[4]); }); }); }
const SOCKET = [188, 934], FAR = [246, 900], AX = 2.08, MOUTH = [104, 1092];
function feelers() {
    const comb = (p, tones, lens, w) => { const t = tube(p, -1); lens.forEach((l, j) => { const i = lens.length - 1 - j, q = t.at(.16 + i * .17); spike(q.x, q.y, q.a + .95, lens[i], 30, -14, tones, { w: 9, cast: 0, k: i, lift: .05 }); }); part(hull(t, 0, 1, 1, -1, 12, true), tones, { w: 11, cast: 6 }); };
    const scape = (a, b, r0, r1, tones, o) => { const t = tube([[...a, r0], [(a[0] + b[0]) / 2 - 4, (a[1] + b[1]) / 2, r1 * 1.06], [...b, r1 * .9]]), q = hull(t, 0, 1, 1, -1, 8); part(outline(t), tones, { w: 11, cast: 8, sharp: 1, ...o }); };
    const DK = ['#2a2420', '#473e36', '#5d5246', '#5d5246', '#7a6d5c'];
    layer('feeler_far'); comb([[228, 852, 14], [190, 786, 12], [112, 744, 10], [14, 776, 3]], DK, [44, 56, 46], 9); scape([250, 906], [224, 846], 22, 21, DK, {});
    layer('ring_far'); part(N.ring(FAR[0], FAR[1] - 4, 36, 20, 12, 0, .1), DK, { w: 11, cast: 0, lift: -.05 });
    layer('feeler'); comb([[160, 876, 15], [102, 822, 13], [22, 822, 11], [-58, 888, 3]], B, [66, 92, 88, 70, 44], 9); scape([192, 934], [156, 872], 22, 22, B, { up: .08 }); { const t = [[190, 900], [176, 908], [162, 916]]; cut(t, 7, DEEP); }
    layer('ring'); const [x, y] = SOCKET; part(N.ring(x, y, 42, 31, 14, 0, -.25), B, { R: 16, dome: .8, w: 12, cast: 14, up: .16 }); fill(N.ring(x - 1, y - 2, 26, 17, 12, 0, -.25), ink);
    // the front half of the ring, over the foot of the feeler
    layer('ring_front'); { const g = ctx(); g.save(); g.beginPath(); g.rect(x - 80, y + 5, 160, 80); g.clip(); part(N.ring(x, y, 42, 31, 14, 0, -.25), B, { R: 16, dome: .8, w: 12, cast: 0, up: .16 }); g.globalCompositeOperation = 'destination-out'; g.fill(K.path(N.ring(x - 1, y - 2, 26, 17, 12, 0, -.25))); g.restore(); }
}
function head() {
    const [mx, my] = MOUTH, F = frame(mx, my, AX);
    // the far jaw and the raw hollow of the mouth
    layer('jaw_far'); part([[96, 1030, 1], [56, 1036], [22, 1070], [8, 1116], [16, 1156, 1], [40, 1118], [70, 1094], [110, 1080, 1]], B, { R: 20, w: 12, cast: 0, lift: -.3 });
    layer('cheek'); part([[322, 942, 1], [336, 1010], [318, 1082], [262, 1130], [196, 1150], [140, 1142], [84, 1100], [72, 1050], [110, 1010, 1]], B, { R: 50, dome: .8, w: 13, cast: 20, lift: -.34, sharp: 1 }, () => { cut([[214, 1112], [256, 1100], [290, 1066]], 10, LOW); });
    layer('maw'); part([F(-50, -52), F(4, -68), F(40, -50), F(54, 0), F(36, 54), F(-4, 68), F(-48, 48), F(-62, 0)], T.flesh, { R: 24, dome: -.5, w: 12, cast: 0 }, () => { fill([F(-16, -44), F(24, -40), F(36, 2), F(22, 42), F(-16, 42), F(-28, 0)], '#2b1712'); for (const s of [-46, -24, 24, 46]) cut([F(44, s * .9), F(20, s * .84), F(-6, s * .7)], 8, T.flesh[4]); });
    // the sting in its two sheaths; the rig pushes it out along AX
    layer('sting'); { const t = tube([[...F(40, 0), 17], [...F(120, -4), 14], [...F(200, 6), 9], [...F(268, 34), 2]]); part(hull(t, 0, 1, 1, -1, 12, true), T.tooth, { R: 14, w: 12, cast: 0 }, () => cut([t.pt(.1, .3), t.pt(.5, .35), t.pt(.86, .2)], 7, P.porcelain)); }
    layer('sheath1'); { const t = tube([[...F(10, 0), 20], [...F(76, -3), 20], [...F(126, -3), 15]]); part(outline(t), SOFT, { R: 18, w: 12, cast: 8, up: .06 }, () => cut([t.pt(.2, .5), t.pt(.5, .55), t.pt(.86, .5)], 8, SOFT[4])); }
    layer('sheath0'); { const t = tube([[...F(-24, 0), 27], [...F(18, 0), 30], [...F(56, -2), 22]]); part(outline(t), T.flesh, { R: 20, w: 12, cast: 10 }, () => { cut([t.pt(.3, .6), t.pt(.6, .6), t.pt(.9, .5)], 9, T.flesh[4]); for (const k of [.42, .74]) cut([t.pt(k, 1), t.pt(k + .1, .1), t.pt(k, -1)], 8, T.flesh[0]); }); }
    // a lip of shell below, and the near jaw that closes round the sting
    layer('jaw'); part([[206, 1070, 1], [176, 1068], [158, 1094], [144, 1130], [118, 1160], [74, 1186, 1], [126, 1188], [178, 1164], [212, 1126], [230, 1086]], B, { R: 22, dome: .7, w: 12, cast: 12, up: .1 }, () => { cut([[192, 1086], [176, 1122], [140, 1160]], 11, LIT); });
    layer('hood'); part([[318, 918, 1], [272, 888], [212, 890], [150, 920], [98, 972], [66, 1028], [56, 1072, 1], [92, 1058], [128, 1056], [170, 1078], [214, 1084], [258, 1058], [306, 1052], [344, 1030, 1], [346, 972]], B, { R: 46, dome: .9, w: 13, cast: 18, rim: P.porcelain, up: .12, sharp: 1 }, () => {
        line([[344, 1030], [306, 1052], [258, 1058], [214, 1084], [170, 1078], [128, 1056], [92, 1058], [56, 1072]].map(([x, y]) => [x, y - 15]), 8, LOW); N.cracks([[[120, 962], [146, 1000], [134, 1036]], [[254, 892], [272, 944], [254, 1002]]], 12, B[0], P.porcelain); cut([[284, 916], [316, 950], [322, 990]], 14, LIT); });
}
module.exports = { thorax, collar, neck, feelers, head, NECK, SOCKET, FAR, AX };
