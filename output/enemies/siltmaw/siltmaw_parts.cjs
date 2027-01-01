// Siltmaw: a digger with eight hooks round its mouth. Every layer in its resting place, canvas units.
const K = require('./kit.cjs'), N = require('./nest.cjs'), L = require('./elegs.cjs'), { layer, close, size, layers } = K, { P, ink, T, part, fill, line, cut, tube, hull, spike, lip, ring, frame, ctx, path } = N, { sin, cos, PI, atan2, hypot, abs } = Math;
const W = 1560, H = 1000, ground = 940, unit = 212 / 1440, O = T.ochre;
const WINE = ['#1b0c0b', '#37140f', '#56211a', '#733026', '#8f4535'], DARK = ['#1f1712', '#32261b', '#4a3927', '#614c33', '#7b6342'], HIDE = ['#1d1510', '#2b1f17', '#40301f', '#55412b', '#6c5437'];
const BC = { near: ['#35261a', '#5f462c', '#987648', '#d2b27c'], far: ['#1c1510', '#30241a', '#49382a', '#67523a'] }, SKIN = { near: ['#35261a', '#4b3724'], far: ['#1c1510', '#272018'] }, CLAW = [P.shell_sand, P.shell_edge, P.porcelain], FCLAW = ['#6b5b47', '#8d7a60', '#a8957a'];
// ---- rest joints: hip, knee, foot
const legs = { n2: [[1096, 706], [1216, 808], [1106, 936]], n1: [[1300, 700], [1432, 790], [1316, 936]], f2: [[1150, 700], [1262, 794], [1156, 930]], f3: [[1346, 690], [1470, 776], [1360, 930]] };
const arm = { S: [930, 652], E: [1028,833], H: [790, 846] }, farArm = { S: [820, 640], E: [914,821], H: [680, 824] };
const streak = (p, w = 16, col = O[4]) => cut(p, w, col);
const groove = (p, w = 13) => { cut(p.map(q => [q[0] - 7, q[1] + 3]), w * .7, '#b8955f'); cut(p, w, O[1]); };
function foreArm(n, A, far) {
    const { S, E, H } = A, C = far ? BC.far : BC.near, w = far ? 8 : 10, tooth = far ? ['#57493a', ...FCLAW, FCLAW[2]] : T.tooth, mid = (a, b, t, dx = 0, dy = 0) => [a[0] + (b[0] - a[0]) * t + dx, a[1] + (b[1] - a[1]) * t + dy];
    const body = (pts, lines) => { const g = ctx(), t = tube(pts), o = L.outline(t), e = t.at(0), lt = L.litOf(t); o.push(...[-.6, 0, .6].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u - e.dx * e.r * z * .9, e.y + e.ny * e.r * u - e.dy * e.r * z * .9]; })); const p = path(o); g.strokeStyle = ink; g.lineWidth = w * 2; g.stroke(p); g.fillStyle = C[2]; g.fill(p); g.save(); g.clip(p); L.shade(t, C, lt); lines(t, lt); g.restore(); return t; };
    layer(n + '_up'); body([[...S, 62], [...mid(S, E, .42, 14, -8), 78], [...E, 47]], (t, l) => { for (const [u, a, b] of [[.5, .12, .55], [.1, .1, .62], [-.35, .12, .56]]) cut([t.pt(a, u), t.pt((a + b) / 2, u * .9), t.pt(b, u * .75)], 15, C[1]); cut([t.pt(.86, -.9), t.pt(.91, 0), t.pt(.86, .9)], 9, C[0]); });
    // the shovel: one broad blade with short thick claws along its edge, each in a socket of its own
    const [x, y] = H, TH = [1.5, 1.94, 2.38, 2.82, 3.24], LN = [60, 80, 98, 100, 84], o = (a, r, k) => k ? [x + cos(a) * r, y + sin(a) * r, 1] : [x + cos(a) * r, y + sin(a) * r], tn = far ? DARK : O;
    layer(n + '_hand'); TH.forEach((a, i) => spike(...o(a, 94), a - .06, LN[i], 72, 14, tooth, { w: w + 1, cast: i ? 8 : 0, up: far ? 0 : .06 }));
    { const rim = TH.flatMap((a, i) => [o(a - .16, 108), o(a + .02, 115), o(a + .2, 108)]); part([[x + 92, y + 46], [x + 40, y + 74], ...rim, o(3.62, 92), [x - 30, y - 74], [x + 40, y - 76], [x + 96, y - 52]], tn, { sharp: 1, R: 40, dome: .8, w: w + 1, cast: 10, up: far ? -.08 : .04 }, () => {
        for (const [a, b] of [[1.6, 112], [2.16, 116], [2.6, 116], [3.03, 114]]) cut([o(a + .5, 14), o(a + .06, b * .55), o(a, b * .86)], 12, C[0]); streak([o(3.3, 88), o(3.7, 74), o(4.35, 66)], 16, C[3]); streak([o(2.86, 84), o(2.95, 60), o(3.3, 34)], 9, C[3]); }); }
    // the shin: three sleeves of shell with a keel, the last one over the root of the shovel; a spur behind the elbow
    layer(n + '_lo'); { const g = ctx(), t = tube([[...E, 48], [...mid(E, H, .3, 2, 4), 62], [...mid(E, H, .62, 0, 0), 70], [H[0] + 30, H[1] - 4, 76]]), lt = L.litOf(t), e = t.at(0), back = atan2(-e.dy, -e.dx) - .3, r = frame(e.x, e.y, back), q = (u, v, c) => t.pt(u, v * lt, c);
        spike(...r(22, 2), back, 128, 56, -20, tooth, { w: w + 1, cast: 0, up: far ? 0 : .05 });
        part([r(20, -40), r(50, -34), r(70, -20), r(62, 0), r(74, 18), r(52, 32), r(20, 38)], tn, { sharp: 1, R: 22, dome: .6, w: w, cast: 0, up: far ? -.08 : .06 });
        // the keel stands up over the upper edge in two blunt steps; below, one smooth curve. The plates end in a point towards the hand
        const top = [q(0, 1), q(.16, 1.06), q(.34, 1.16), q(.47, 1.3, 1), q(.5, 1.02, 1), q(.7, 1.1), q(.87, 1.2), q(1.02, 1.3, 1)], end = [q(.98, .8), q(1.1, .2), q(1.02, -.5), q(.94, -1, 1)], low = [q(.7, -1.04), q(.4, -1.02), q(.16, -1)], cap = [-.72, 0, .72].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u * lt - e.dx * e.r * z, e.y + e.ny * e.r * u * lt - e.dy * e.r * z]; });
        const p = path([...top, ...end, ...low, ...cap]); g.strokeStyle = ink; g.lineWidth = w * 2; g.stroke(p); g.fillStyle = C[2]; g.fill(p); g.save(); g.clip(p); L.shade(t, C, lt);
        const seam = [q(.47, 1.4), q(.5, .9), q(.6, .2), q(.52, -.4), q(.44, -1.2)]; fill([q(.49, 1), q(.6, .2), q(.52, -.4), q(.44, -1.2), q(.56, -1.2), q(.68, -.3), q(.72, .2), q(.6, 1)], C[1]); line(seam, 11, ink); cut(seam.slice(1, 4).map(z => [z[0] - t.at(.5).dx * 12, z[1] - t.at(.5).dy * 12]), 10, C[3]);
        for (const [a, b] of [[.1, .5], [.64, 1.0]]) { cut([q(a, .5), q((a + b) / 2, .5), q(b, .66)], 15, C[0]); cut([q(a + .03, .72), q((a + b) / 2, .74), q(b - .03, .92)], 15, C[3]); cut([q(a + .08, -.34), q((a + b) / 2, -.3), q(b - .1, -.36)], 9, C[0]); }
        const z = [q(.99, .8), q(1.06, .2), q(.98, -.5)]; cut(z, 9, C[3]); cut([r(4, -40), r(18, 0), r(4, 38)], 11, C[0]); g.restore(); }
    return 0;
}
function body() {
    layer('tail'); for (const [a, b, bend] of [[[1532, 610], -.1, -22], [[1522, 656], .4, 18]]) spike(...a, b, 128, 46, bend, T.tooth, { w: 11, cast: 0 });
    part([[1340, 530], [1450, 540], [1530, 582], [1562, 630], [1536, 672], [1450, 702], [1320, 700]], DARK, { R: 40, dome: .7, w: 13, cast: 12, sharp: 1 }, () => { cut([[1518, 560], [1536, 630], [1508, 700]], 11, DARK[0]); streak([[1500, 582], [1524, 592], [1542, 612]], 9, O[3]); });
    layer('belly'); part([[700, 520], [900, 400], [1200, 420], [1400, 600], [1420, 690], [1330, 760], [1150, 796], [940, 800], [780, 780], [690, 700]], HIDE, { R: 90, dome: .6, w: 13, lift: -.1, sharp: 1 }, () => { for (let i = 0; i < 8; i++) { const x = 790 + i * 82; cut([[x, 640], [x + 20, 720], [x + 4, 800]], 13, HIDE[0]); cut([[x - 26, 748], [x - 12, 764], [x - 16, 784]], 9, HIDE[4]); } });
    // The shell: a hunch over the shoulders and three bands behind it, each over the next. Every one bulges, and ends below in a blunt lobe.
    const TOP = [[1186, 92], [1318, 232], [1426, 362], [1506, 496]], LOW = [[1118, 698], [1244, 704], [1366, 696], [1458, 668]], KEEL = [[790, 500], [1172, 512], [1306, 560], [1414, 592], [1494, 606]];
    const edge = i => { const [a, b] = [TOP[i], LOW[i]], h = b[1] - a[1], x = t => a[0] + (b[0] - a[0]) * t; return [[a[0], a[1], 1], [x(.13) - 46 + i * 4, a[1] + h * .13], [x(.3) + 8, a[1] + h * .3], [x(.56) + 48 - i * 5, a[1] + h * .56], [x(.8) + 44 - i * 5, a[1] + h * .8], [b[0], b[1], 1]]; };
    const plate = (i, pts, extra, o = {}) => { const e = edge(i); const c = i && LOW[i - 1], low = i ? [[LOW[i][0] - 46, LOW[i][1] - 10], [(c[0] + LOW[i][0]) / 2 - 10, (c[1] + LOW[i][1]) / 2 - 6], [c[0] - 60, c[1] - 30, 1]] : [[1062, 656], [1000, 618], [920, 602], [856, 622]]; part([...pts, ...e.slice(1), ...low], O, { R: 90, dome: .95, cx: 980, cy: 560, rx: 520, ry: 380, w: 14, cast: 26, sharp: 1, up: .05, ...o }, () => {
        const k0 = i ? KEEL[i] : KEEL[0], k1 = KEEL[i + 1]; extra();
        const q = e.slice(1); line(q, 34, ink); line(q, 20, '#b8955f'); line(q.map(p => [p[0] + 5, p[1] + 2]), 9, O[2]); }); };
    const mid = (a, b, t, d = 0) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + d];
    for (let i = 3; i >= 1; i--) { layer('pl' + i); const a = TOP[i - 1], b = TOP[i], c = LOW[i - 1], d = LOW[i];
        plate(i, [[a[0] - 110, a[1] + 120, 1], [a[0] - 34, a[1] + 54], mid(a, b, .45, 4), b.concat(1)].slice(0, 3).concat([[...b, 1]]), () => {
            streak([mid(a, b, .34, 64), mid(a, b, .6, 52), mid(a, b, .84, 62)], 18 - i * 2); streak([mid(KEEL[i], KEEL[i + 1], .4, -84), mid(KEEL[i], KEEL[i + 1], .62, -88), mid(KEEL[i], KEEL[i + 1], .84, -78)], 12, '#b8955f');
            const k = [mid(KEEL[i], KEEL[i + 1], .34), mid(KEEL[i], KEEL[i + 1], .62, -6), mid(KEEL[i], KEEL[i + 1], .95, 2)]; cut(k.map(p => [p[0], p[1] + 9]), 9, O[3]); cut(k, 13, O[0]); }, { lift: -.03 * i });
    }
    layer('pl0'); plate(0, [[818, 664, 1], [792, 560], [790, 430], [822, 310], [892, 222], [980, 166], [1076, 132], [1186, 92, 1]], () => {
        streak([[842, 350], [890, 262], [1010, 196]], 30); streak([[884, 348], [928, 296], [980, 266]], 13); streak([[1040, 226], [1078, 210], [1108, 212]], 12); streak([[960, 412], [1030, 398], [1100, 410]], 14, '#b8955f'); streak([[852, 452], [890, 436], [926, 434]], 11, '#b8955f');
        const k = [[826, 520], [960, 486], [1160, 520]]; cut(k.map(p => [p[0], p[1] + 10]), 11, O[3]); cut(k, 17, O[0]);
        line([[866, 200], [806, 320], [786, 440], [790, 560], [812, 680]], 34, ink); line([[866, 200], [806, 320], [786, 440], [790, 560], [812, 680]], 20, '#b8955f'); });
}
// A hook along four points, root to tip, w wide at the root. Its picture is bent along a new line every frame.
const hooks = {};
function hook(n, p, w, o = {}) {
    layer(n); const q = [1, .95, .62, .02], sg = o.sg || 1, t = tube(p.map((v, i) => [v[0], v[1], w * q[i]]), sg), rt = t.at(0), lt = L.litOf(t), col = o.far ? ['#4a3c2b', '#7a6850', '#9a866a', '#b5a283', '#c9b797'] : T.tooth; hooks[n] = { p, w, sg };
    const pts = hull(t, 0, 1, 1, -1, 14, true); pts[0].length = 2; pts[pts.length - 1].length = 2; pts.push([rt.x - rt.dx * w * .62, rt.y - rt.dy * w * .62]);
    part(pts, col, { R: w * .8, dome: .4, w: 12, cast: 0, lift: -.04, sharp: 1, ...o }, () => { const S = (a, b, u0, u1, c) => fill(L.ribbon(t, a, b, lt * u0, lt * u1, 12), c); S(0, .97, -.5, -1.5, col[1]); S(.1, .92, .3, .72, o.far ? col[4] : '#f6edd8'); cut([t.pt(.16, -.14 * lt), t.pt(.46, -.16 * lt), t.pt(.82, -.1 * lt)], w * .15, o.far ? col[1] : '#a08a69'); });
}
// The knuckle a hook stands in: a swelling of the head with a fold of gum between shell and tooth. The eye sits on it.
const knuckles = {};
function knuckle(n, tones = O, o = {}) {
    const { p, w } = hooks[n], a = atan2(p[1][1] - p[0][1], p[1][0] - p[0][0]) + (o.turn || 0), f = frame(p[0][0], p[0][1], a), b = o.back || 78, e = o.wide || 16; knuckles[n] = { x: p[0][0], y: p[0][1], a };
    const shape = d => [f(40 + d, -w - e + 6), f(20 + d, -w * .62), f(34 + d, -w * .2), f(30 + d, w * .25), f(18 + d, w * .64), f(38 + d, w + e - 6), f(4, w + e + 4), f(-50, w + e - 14), f(-b, 12), f(-b + 2, -18), f(-50, -w - e + 12), f(4, -w - e - 4)];
    layer('kn_' + n); part(shape(15).slice(0, 7).concat([f(-20, 0)]), WINE, { R: 20, w: 11, cast: 0, sharp: 1, lift: .25 }); const sh3 = shape(-3); part(sh3, tones, { R: 40, dome: .5, w: 0, cast: 0, sharp: 1, up: .04, ...o }, () => { const s = [f(-4, -w - 2), f(-34, -w + 2), f(-60, -22)], u = [f(-4, w + 2), f(-34, w - 2), f(-60, 26)]; const m = s[1][1] + s[1][0] * .5 < u[1][1] + u[1][0] * .5 ? s : u; cut(m, 11, tones[4]); }); line([f(-58, w + e - 20), f(-30, w + e - 7), ...[6, 5, 4, 3, 2, 1, 0].map(i => sh3[i]), sh3[11], f(-30, -w - e + 6), f(-58, -w - e + 20)], 11);
}
const HK = { k1: [[574, 398], [428, 282], [230, 352], [116, 552]], k2: [[632, 506], [480, 434], [282, 486], [112, 622]], k3: [[636, 640], [474, 640], [286, 690], [96, 712]], k4: [[592, 766], [452, 882], [268, 866], [132, 752]], b1: [[520, 436], [420, 366], [272, 424], [176, 566]], b2: [[500, 560], [410, 530], [290, 570], [180, 640]], b3: [[506, 690], [420, 740], [300, 752], [186, 690]], b4: [[546, 790], [430, 852], [300, 840], [196, 750]] };
function head() {
    for (const k of ['b1', 'b2', 'b3', 'b4']) hook(k, HK[k], 36, { far: 1, sg: k < 'b3' ? -1 : 1 });
    layer('neck1'); part([[690, 430], [780, 400], [856, 480], [862, 640], [810, 748], [690, 750]], HIDE, { R: 50, dome: .6, w: 13, sharp: 1, lift: .2 }, () => { for (const x of [812]) { line([[x - 30, 400], [x + 6, 500], [x + 10, 630], [x - 24, 750]], 13, HIDE[0]); line([[x - 44, 400], [x - 7, 500], [x - 3, 630], [x - 38, 750]], 8, '#8a6d49'); } });
    layer('neck2'); part([[640, 376], [706, 392], [766, 490], [774, 640], [730, 756], [640, 790]], DARK, { R: 44, dome: .7, w: 13, cast: 16, sharp: 1, lift: .12 }, () => { line([[714, 400], [757, 500], [763, 630], [718, 752]], 11, '#a3855a'); });
    const el = (rx, ry, x = 556, y = 594) => ring(x, y, rx, ry, 18, 0, -.05);
    // one dark hollow behind the hooks. Red only deep at the back and where a hook grows.
    layer('gum'); fill([[560, 376], [520, 424], [504, 500], [510, 560], [500, 640], [508, 710], [530, 780], [566, 822], [640, 780], [670, 600], [640, 420]], '#120a09');
    fill([[650, 470], [590, 506], [566, 560], [574, 604], [560, 650], [584, 710], [630, 740], [690, 600]], '#260e0b'); fill([[650, 510], [612, 540], [590, 580], [602, 620], [594, 660], [640, 700], [690, 600]], '#40150f');
    layer('helm'); part([[544, 372, 1], [614, 344], [680, 372], [722, 460], [736, 590], [718, 712], [668, 802], [600, 840], [548, 826, 1], [600, 780], [636, 690], [644, 590], [626, 480], [590, 410]], O, { R: 60, dome: .9, w: 13, cast: 24, sharp: 1, up: .03, cx: 690, cy: 600, rx: 130, ry: 260 }, () => { streak([[630, 362], [680, 396], [706, 466]], 15); });
    for (const k of ['k1', 'k2', 'k3', 'k4']) { hook(k, HK[k], 45, { sg: k < 'k3' ? -1 : 1 }); knuckle(k); }
}
// ---- dug in: the mouth looks up at (780, 750)
const cx = 780, cy = 700, rx = 290, ry = 118, y0 = cy + 50, el = (q, n = 26, dy = 0) => ring(cx, cy + dy, 720 * q, 270 * q, n);
const EARTH = { deep: '#211913', hollow: '#2d231b', dark: '#3f3328', mid: '#594a3a', lit: '#6f5d48', top: '#8a7458', line: '#2a2119' }, SAND = ['#33271b', '#4f3d2a', '#6d563b', '#8a6f4c', '#a78c64'];
const trapHook = (i, shut) => { const a = -PI / 2 + PI / 8 + i * PI / 4, c = cos(a), s = sin(a), x = cx + c * rx, y = y0 + s * ry, g = s > 0 ? .8 : 1.08; return shut ? [[x, y], [x + c * 90, y - 150], [x + c * 10, y - 330], [cx + c * 16, y0 - 440 + s * 60 + (abs(c) > .6 ? -24 : 30) + (c > 0 ? 12 : 0)]] : [[x, y], [x + c * 150 * g, y - 110 * g], [x + c * 210 * g, y - 270 * g], [x + c * 90 * g, y - 410 * g]]; };
// The ring of sand by angle, 0 to the right, a quarter turn to the front: foot outside, crest, foot inside. High on the left, nearly gone in three places.
const nz = (a, k) => .5 * sin(a * 3 + k) + .3 * sin(a * 7 + k * 2.3) + .2 * sin(a * 13 + k * 4.1), near = (a, b, w) => { let d = abs(a - b) % (2 * PI); d = Math.min(d, 2 * PI - d); return Math.exp(-d * d / w / w); };
const gap = a => 1 - .5 * near(a, .95, .1) - .75 * near(a, 2.45, .11) - .7 * near(a, 4.3, .13), high = a => (40 + 62 * Math.max(0, cos(a - 3.45)) ** 1.5 + 16 * nz(a, 1)) * gap(a);
const ringO = a => [780 + cos(a) * (612 + 30 * nz(a, 2) - 50 * (1 - gap(a))), 715 + sin(a) * (272 + 20 * nz(a, 5)) ], ringC = a => [780 + cos(a) * (552 + 18 * nz(a, 3)), 715 + sin(a) * 242 - high(a)], ringI = a => [780 + cos(a) * (468 + 24 * nz(a, 4)), 726 + sin(a) * (176 + 12 * nz(a, 6))];
function sandRing() {
    const E = EARTH, span = (a, b, n, q) => Array.from({ length: n + 1 }, (_, i) => q(a + (b - a) * i / n)), r = (i, k) => K.hash(i, k, 77), mix = (p, q, t) => [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t], f = (p, c) => fill(p, c);
    const clod = (x, y, q, i) => { const n = 5 + i % 3, p = Array.from({ length: n }, (_, j) => { const a = j / n * 2 * PI + i, u = q * (.72 + .45 * r(i, j)); return [x + cos(a) * u * 1.15, y + sin(a) * u * .85]; }), g = ctx(), pp = path(p); g.fillStyle = [E.mid, E.lit, E.dark][i % 3]; g.fill(pp); g.save(); g.clip(pp); f(p.map(z => [z[0] - q * .3, z[1] - q * .45]), i % 3 === 2 ? E.mid : i % 3 ? E.top : E.lit); g.restore(); if (q > 11) { g.strokeStyle = E.line; g.lineWidth = Math.min(6, q * .24); g.stroke(pp); } };
    // torn line: pieces of it along a curve, thin at both ends
    const torn = (a, b, q, w, col, k) => { let u = a, i = 0; while (u < b) { const l = .07 + .2 * r(i, k), g = .05 + .2 * r(i, k + 1); cut([q(u), q(u + l / 2), q(Math.min(b, u + l))], w * (.6 + .7 * r(i, k + 2)), col); u += l + g; i++; } };
    layer('pit'); f(span(0, 2 * PI, 60, a => mix(ringC(a), ringO(a), sin(a) < 0 ? .1 : .3)).slice(0, -1), E.dark); f(span(0, 2 * PI, 48, a => mix(ringC(a), ringI(a), .35)).slice(0, -1), E.hollow); f(span(0, 2 * PI, 40, a => mix(ringI(a), [780, 750], .12)).slice(0, -1), E.deep);
    // the far side shows its inner slope
    { const a = PI - .35, b = 2 * PI + .35, back = [...span(a, b, 50, a => { const c = ringC(a); return [c[0] + cos(a) * 26, c[1] - 6 * gap(a)]; }), ...span(b, a, 50, a => mix(ringC(a), ringI(a), .62 + .3 * nz(a * 2, 9)))]; f(back, E.mid); f([...span(a, b, 50, a => { const c = ringC(a); return [c[0] + cos(a) * 20, c[1] - 4]; }), ...span(b, a, 50, a => mix(ringC(a), ringI(a), .22 + .2 * nz(a * 2, 3)))], E.lit);
        torn(a, b, a => { const c = ringC(a); return [c[0] + cos(a) * 10, c[1] + 3]; }, 11, E.top, 20); torn(a, b, a => { const c = ringC(a); return [c[0] + cos(a) * 28, c[1] - 7 * gap(a)]; }, 8, E.line, 30); torn(a, b, a => mix(ringC(a), ringI(a), .66), 7, E.line, 40);
        for (let i = 0; i < 46; i++) { const u = a + (b - a) * r(i, 50), t = .15 + .5 * r(i, 51), p = mix(ringC(u), ringI(u), t), q = mix(ringC(u), ringI(u), t + .25); cut([p, mix(p, q, .5), q], 5 + 4 * r(i, 52), i % 2 ? E.top : E.dark); }
        for (let i = 0; i < 40; i++) { const u = a + (b - a) * (i + r(i, 60)) / 40, t = -.12 + 1.15 * r(i, 61) ** 1.4; clod(...mix(ringC(u), ringI(u), t), 7 + 19 * r(i, 62) ** 2, i); } }
    // the near side stands in front of the animal and shows its outer slope
    layer('front'); { const a = -.3, b = PI + .3, lowO = a => mix(ringC(a), ringO(a), .25 + .75 * gap(a)); f([...span(a, b, 56, ringC), ...span(b, a, 56, lowO)], E.mid); f([...span(a, b, 56, ringC), ...span(b, a, 56, a => mix(ringC(a), lowO(a), .34 + .25 * nz(a * 2, 7)))], E.lit); f([...span(a, b, 56, a => mix(ringC(a), lowO(a), .78 + .2 * nz(a * 2, 2))), ...span(b, a, 56, lowO)], E.dark);
        torn(a, b, a => { const c = ringC(a); return [c[0], c[1] + 9]; }, 12, E.top, 120); torn(a, b, ringC, 9, E.line, 130); torn(a, b, lowO, 7, E.line, 140);
        for (let i = 0; i < 40; i++) { const u = a + (b - a) * r(i, 150), t = .15 + .5 * r(i, 151), p = mix(ringC(u), lowO(u), t), q = mix(ringC(u), lowO(u), t + .3); cut([p, mix(p, q, .5), q], 5 + 4 * r(i, 152), i % 2 ? E.top : E.dark); }
        for (let i = 0; i < 52; i++) { const u = a + (b - a) * (i + r(i, 160)) / 52, t = -.05 + 1.45 * r(i, 161); clod(...mix(ringC(u), ringO(u), t), 7 + 20 * r(i, 162) ** 2, i + 3); } }
}
function trap() {
    sandRing(); const E = { dome: .1, cast: 0, sharp: 1 };
    const R2 = (a, b, dy = 0, n = 24) => ring(cx, y0 + dy, rx * a, ry * b, n);
    layer('ring'); part(R2(1.2, 1.3), O, { R: 50, dome: .8, w: 13, cast: 0, sharp: 1 });
    layer('gums'); part(R2(.98, .98, 4), WINE, { R: 34, w: 12, cast: 0, sharp: 1, lift: .2 }, () => { for (let i = 0; i < 24; i++) { const a = i * PI / 12; cut([[cx + cos(a) * rx * .97, y0 + sin(a) * ry * .97], [cx + cos(a + .04) * rx * .82, y0 + sin(a + .04) * ry * .8], [cx + cos(a) * rx * .66, y0 + sin(a) * ry * .62]], 11, WINE[0]); } });
    layer('gullet'); part(R2(.66, .62, 10), ['#0f0908', '#0f0908', '#120a09', '#120a09', '#160c0a'], { R: 30, w: 10, cast: 0, sharp: 1 }, () => { fill(R2(.44, .38, 24), '#2c0f0c'); fill(R2(.28, .23, 30), '#4a1a14'); fill(R2(.15, .11, 34), '#0f0908'); });
    for (let i = 0; i < 8; i++) { const a = -PI / 2 + PI / 8 + i * PI / 4; hook('t' + i, trapHook(i), 52, { lift: sin(a) > 0 ? 0 : -.1, sg: cos(a) > 0 ? -1 : 1 }); knuckle('t' + i, O, { lift: sin(a) > 0 ? 0 : -.16, back: 70 }); }
}
// An eye in its socket, drawn live: dark pit, ball with the lid's shadow on it, two lids with thickness. shut 0..1
const P1 = pts => path(pts);
function eye(g, x, y, a, s, shut = 0, look = 0) {
    const flip = cos(a) < 0 ? -1 : 1, f = (pts, c) => { g.fillStyle = c; g.fill(P1(pts)); };
    const arcs = (w, hi, lo, n = 8) => { const p = []; for (let i = 0; i <= n; i++) { const t = i / n; p.push([-w + 2 * w * t, -hi * Math.sin(PI * t) ** .85 * (1.08 - .16 * t) + 2 - 3 * t]); } for (let i = n - 1; i > 0; i--) { const t = i / n; p.push([-w + 2 * w * t, lo * Math.sin(PI * t) ** .9 + 2 - 3 * t]); } p[0].push(1); p[n].push(1); return p; };
    const al = arcs(46, 27, 23), big = arcs(58, 41, 34), k = shut, edge = Array.from({ length: 9 }, (_, i) => { const t = i / 8; return [-56 + 112 * t, (-27 + 41 * k) * Math.sin(PI * t) + 2 - 3 * t]; });
    g.save(); g.translate(x, y); g.rotate(a); g.scale(s, s * flip); g.lineJoin = g.lineCap = 'round';
    // the folds of skin round it: a lit one above, a dull one below, dark between them and the ball
    g.strokeStyle = ink; g.lineWidth = 8; g.stroke(P1(big)); f(big, O[3]); g.save(); g.clip(P1(big)); f([[-60, 2, 1], [60, -1, 1], [60, 50, 1], [-60, 50, 1]], '#8a6a42'); const hi = big.slice(1, 8).map(p => [p[0] * .96, p[1] * .9]); g.strokeStyle = O[4]; g.lineWidth = 6; g.stroke(path(hi, false)); g.restore();
    const q = P1(al); if (k < .85) { g.strokeStyle = ink; g.lineWidth = 9; g.stroke(q); g.save(); g.clip(q); g.fillStyle = '#d9a03a'; g.fillRect(-60, -40, 120, 80); f([[-50, 10], [0, 12], [50, 4], [40, 40], [-40, 40]], '#eec25e');
        g.fillStyle = ink; g.beginPath(); g.ellipse(2 + look, 0, 9, 27, .12, 0, 7); g.fill(); f([...edge.map(p => [p[0], p[1] + 12]), [60, -60, 1], [-60, -60, 1]], 'rgba(70,32,10,.55)'); f([[-16 + look, -8], [-10 + look, -12], [-6 + look, -6], [-13 + look, -2]], '#fbf0cf');
        if (k > .02) { f([...edge, [60, -60, 1], [-60, -60, 1]], O[3]); g.lineWidth = 8; g.strokeStyle = ink; g.stroke(path(edge, false)); } g.restore(); }
    else { const c = edge.map(p => [p[0] * .86, p[1] * .9]); g.strokeStyle = ink; g.lineWidth = 8; g.stroke(path(c, false)); g.strokeStyle = O[1]; g.lineWidth = 4; g.stroke(path(c.slice(2, 7).map(p => [p[0], p[1] - 15]), false)); }
    g.restore();
}
size(W, H);
foreArm('fa', farArm, true); for (const k of ['f2', 'f3']) L.leg(k, legs[k], { r: 54, shin: 1.05, C: BC.far, skin: SKIN.far, w: 9, claw: FCLAW, bow: 12, shinBow: 16 });
for (const k of ['n1', 'n2']) L.leg(k, legs[k], { r: 62, shin: 1.05, C: BC.near, skin: SKIN.near, w: 10, claw: CLAW, bow: 14, shinBow: 20 });
body(); head(); foreArm('na', arm, false); trap(); close();
module.exports = { layers, O, legs, arm, farArm, hooks, knuckles, eye, trapHook, ringC, ringI, W, H, ground, unit, mouth: [cx, y0], HK };
