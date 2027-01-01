// Gazewing: a moth whose eyespots became real eyes. Its own head is overgrown; what the wings look at, the eyes go after.
const { layer, close, size } = require('./kit.cjs');
const N = require('./nest.cjs'), { P, ink, T, CALM, begin, ctx, part, fill, line, cut, tube, hull, spike, limb, cracks, lip, feeler, ring, punch, finish } = N, { sin, cos, PI, max, min } = Math, L = require('./gaze_legs.cjs'), FR = require('./gazewing_front.cjs');
const W = 1480, H = 1480, ground = 1420, unit = 190 / 1260;
const { worn } = require('./gaze_legs.cjs');
const sh = { cell: 90, jit: .18, facet: .92 };
// a torn opening: soft, uneven, three rags of skin hanging into it
const HOLE = (x, y, r, k) => { const p = []; for (let i = 0; i < 26; i++) { const a = i * PI / 13 + k * 2.1, rag = { 5: .56, 15: .6 }[i], q = rag || .74 + .06 * sin(2 * a + k) + .035 * sin(3 * a + 1); p.push(rag ? [x + cos(a) * r * q, y + sin(a) * r * q, 1] : [x + cos(a) * r * q, y + sin(a) * r * q]); } return p; };
const EYES = [[742, 420, 128], [1086, 800, 100]];
// An eye in a ragged ring of shell. s: 'open', 'swollen' or 'gone'.
function eye(x, y, r, s, k) {
    const low = a => 1 - .2 * max(0, min(1, (-sin(a) - .05) * 2.2)), ragged = () => { const p = []; for (let i = 0; i < 9; i++) for (const h of [0, 1]) { const a = k * .3 + (i + h / 2) * 2 * PI / 9, q = 1.2 * (h ? 1.22 + .1 * sin(i * 2.7 + k) : 1) * low(a); p.push([x + cos(a) * r * q, y + sin(a) * r * q, 1]); } return p; }, petals = (q, n, off, m = 1.24) => { const p = []; for (let i = 0; i < n; i++) { const a = off + i * 2 * PI / n; p.push([x + cos(a) * r * q, y + sin(a) * r * q, 1], [x + cos(a + PI / n) * r * q * (m + .12 * sin(i * 2.7 + k)), y + sin(a + PI / n) * r * q * (m + .12 * sin(i * 2.7 + k)), 1]); } return p; };
    layer('ragged' + k); part(ragged(), T.shade, { ...sh, cell: 50, R: r * .2, w: 12, cast: 12, lift: .1 });
    { layer('gone' + k); part(ring(x, y, r * 1.06, r * 1.02, 16, .2).map((p, i) => { const q = 1 + .045 * sin(i * 2.4 + k); return [x + (p[0] - x) * q, y + (p[1] - y) * q]; }), T.flesh, { facet: .5, cell: 30, R: r * .2, w: 11, cast: 0 }, () => { for (let i = 0; i < 9; i++) { const a = i * .7; cut([[x + cos(a) * r * 1.06, y + sin(a) * r * 1.06], [x + cos(a + .1) * r * .92, y + sin(a + .1) * r * .92], [x + cos(a) * r * .78, y + sin(a) * r * .78]], 11, T.flesh[0]); } }); const h = HOLE(x, y, r, k); layer('hole' + k); fill(h, '#000'); layer('edge' + k); line([...h, h[0]], 10); }
    layer('torn' + k); part(petals(1.34, 8, .4, 1.1).map(p => [p[0], p[1]]), T.flesh, { facet: .6, cell: 40, R: r * .3, w: 12, cast: 14 }, () => { for (let i = 0; i < 12; i++) { const a = i * .53; cut([[x + cos(a) * r * 1.5, y + sin(a) * r * 1.5], [x + cos(a + .06) * r * 1.38, y + sin(a + .06) * r * 1.38], [x + cos(a) * r * 1.2, y + sin(a) * r * 1.2]], 12, T.flesh[i % 3 ? 0 : 4]); } });
    orb(x, y, r, k, false); orb(x, y, r, k, true); skin(x, y, r, k); layer('lid' + k); lid(x, y, r, k, false);
}
function lid(x, y, r, k, big) {
    // Lids are slabs of the wing: a hood above, a splinter below. Swelling pushes them apart.
    const l = (u, v, c) => [x + u * r, y + (v - (big ? .44 : 0)) * r, c];
    part([l(-1.34, -.22, 1), l(-1.02, -.86, 1), l(-.3, -1.3, 1), l(.5, -1.24, 1), l(1.2, -.84, 1), l(1.36, -.3, 1), l(.8, -.52, 1), l(.2, -.44), l(-.5, -.12, 1), l(-.86, -.16, 1)], T.bleach, { ...sh, cell: 60, k: k + 4, R: r * .24, w: 12, cast: 20, rim: P.porcelain, lift: -.02, up: .12 }, () => cracks([[l(-.3, -1.3), l(-.16, -.9), l(-.28, -.5)], [l(.5, -1.24), l(.56, -.9), l(.44, -.66)]], 10, T.bleach[0], P.porcelain));
}
function orb(x, y, r, k = 0, hot = false) {
    // No white and no lid of its own: a bead of burning stuff with a ring in a ring.
    const c0 = ink, rays = (q0, q1, n, w, col) => { for (let i = 0; i < n; i++) { const a = i * 2 * PI / n + k; cut([[x + cos(a) * r * q0, y + sin(a) * r * q0], [x + cos(a + .05) * r * (q0 + q1) / 2, y + sin(a + .05) * r * (q0 + q1) / 2], [x + cos(a) * r * q1, y + sin(a) * r * q1]], w, col, 1); } };
    layer((hot ? 'hot' : 'orb') + k); part(ring(x, y, r, r * .97, 12, k), T.brew, { facet: .6, cell: r * .4, R: r * .9, dome: .8, w: 13, cast: 16, lift: hot ? -.02 : -.34 }, () => rays(1.02, .62, 11, r * .13, hot ? T.brew[1] : T.brew[0]));
    const ix = x - r * .12, iy = y + r * .06;
    if (hot) return; layer('iris' + k); part(ring(ix, iy, r * .6, r * .62, 12), T.deep, { facet: 0, w: 0, cast: 0, lift: -.6 });
    part(ring(ix, iy, r * .46, r * .48, 12), T.eye, { facet: 0, R: r * .5, dome: .6, w: 0, cast: 0 });
    fill([[ix, iy - r * .42, 1], [ix + r * .13, iy - r * .1], [ix + r * .36, iy, 1], [ix + r * .13, iy + r * .12], [ix, iy + r * .42, 1], [ix - r * .13, iy + r * .12], [ix - r * .36, iy, 1], [ix - r * .13, iy - r * .1]], c0);
    layer('glint' + k); fill([[x - r * .62, y - r * .28], [x - r * .46, y - r * .56], [x - r * .32, y - r * .58], [x - r * .46, y - r * .3]], P.porcelain);
}
function wing(out, root, ribs, tones, o) {
    part(out, tones, { ...CALM, cell: 150, R: 26, dome: .5, w: 14, cast: 26, ...o }, () => { for (const [q, w] of ribs) { cut([root, [(root[0] + q[0]) / 2 + 14, (root[1] + q[1]) / 2], q], w + 10, tones[0], 1); cut([root, [(root[0] + q[0]) / 2 + 10, (root[1] + q[1]) / 2 - 4], q], w, tones[4], 1); } for (const [p, w] of o.streaks || []) cut(p, w, tones[3]); });
}
function farWing() { layer('far_wing'); wing([[470, 920, 1], [380, 700], [350, 480], [400, 280], [520, 150, 1], [540, 250, 1], [640, 260, 1], [700, 420], [700, 700], [620, 900, 1]], [470, 920], [], T.shade, { lift: .12 }); }
function hindWing() {
    layer('hind_wing'); wing([[560, 900, 1], [700, 740], [900, 590], [1120, 550], [1260, 600, 1], [1250, 690], [1216, 740, 1], [1310, 790], [1390, 900, 1], [1290, 930], [1240, 990, 1], [1250, 1100, 1], [1130, 1050], [1060, 1010, 1], [1000, 1080, 1], [900, 1040], [700, 1000, 1]], [560, 920], [[[1340, 960], 24]], T.bleach, { k: 3, lift: -.2, streaks: [[[[960, 606], [1060, 584], [1170, 586]], 18], [[[820, 880], [900, 850], [960, 838]], 14], [[[1200, 880], [1270, 850], [1330, 880]], 14], [[[860, 985], [960, 1010], [1040, 1000]], 14]] });
}
function foreWing() {
    layer('fore_wing'); wing([[470, 940, 1], [420, 760], [420, 560], [480, 360], [600, 190], [790, 50, 1], [800, 130], [850, 190, 1], [930, 180, 1], [920, 250], [880, 330, 1], [960, 350], [1050, 420, 1], [1010, 490], [1000, 560, 1], [1036, 660, 1], [920, 690], [760, 800], [640, 950, 1]], [500, 930], [[[760, 480], 30], [[1040, 430], 30], [[1020, 650], 24]], T.bleach, { k: 2, lift: -.06, streaks: [[[[560, 330], [620, 250], [740, 160]], 24], [[[520, 720], [516, 560], [548, 420]], 20], [[[900, 400], [950, 400], [1000, 424]], 14], [[[640, 800], [740, 690], [850, 610]], 16], [[[860, 690], [930, 650], [985, 590]], 12]] });
    // The leading edge is a limb gone stiff.
    layer('edge_limb'); const t = tube([[500, 950, 58], [440, 760, 50], [436, 560, 42], [500, 350, 34], [640, 176, 26], [806, 36, 4]]);
    spike(412, 556, 3.5, 92, 52, 20, T.tooth, { w: 11, cast: 0 }); spike(494, 316, 3.9, 80, 44, 16, T.tooth, { w: 11, cast: 0 });
    part(hull(t, 0, 1, 1, -1, 14, true), T.bleach, { ...sh, stretch: [3, 1, -1.2], w: 13, cast: 18, lift: .06, up: .12 });
}

// Six hips, all in the underside of the thorax, 95 apart.
const LEG = {"f1":[[450,1085],[361,1212],[430,1412]],"f2":[[556,1095],[669,1208],[645,1412]],"f3":[[652,1075],[824,1177],[862,1412]],"n1":[[405,1072],[293,1193],[330,1418]],"n2":[[522,1098],[623,1229],[547,1418]],"n3":[[628,1070],[793,1206],[750,1418]]};
const BC = { near: ['#4d4337', '#6f6353', '#a3977f', '#dccfb6'], far: ['#1c1815', '#332c26', '#4a4138', '#675b4c'] }, SKIN = { near: ['#6f6353', '#6f6353'], far: ['#2a2420', '#2a2420'] }, CLAW = [P.shell_sand, P.shell_edge, P.porcelain], FCLAW = ['#7a6a55', '#94846b', '#b0a085'];
function legs(far) {
    if (far) { for (const k of ['f1', 'f2', 'f3']) L.leg(k, LEG[k], { r: 28, C: BC.far, skin: SKIN.far, w: 8, claw: FCLAW, shin: 1.05, bow: 8, shinBow: 14 }); return; }
    for (const k of ['n1', 'n2', 'n3']) L.leg(k, LEG[k], { r: 30, C: BC.near, skin: SKIN.near, claw: CLAW, merge: [.06, .06], shin: 1.05, bow: 8, shinBow: 16, root: 1.1, kn: .62 });
}
function body() {
    // Abdomen: three sagging rings.
    for (const [x, y, rx, ry, k] of [[940, 1150, 96, 78, 1], [830, 1110, 124, 100, 2], [700, 1060, 140, 122, 3]]) layer('ab' + k) || part(ring(x, y, rx, ry, 10, .3, .3), T.bleach, { ...sh, k, R: 60, dome: .8, w: 13, cast: 18, lift: -.22 }, () => lip([[x + rx * .5, y - ry * 1.1], [x + rx * .84, y], [x + rx * .3, y + ry * 1.1]], 9, T.bleach[3]));
    FR.thorax();
}
function head() { FR.collar(); FR.neck(); FR.feelers(); FR.head(); }
// Closed: a lid of the wing's own shell over the bead, with a seam where it will open.
function skin(x, y, r, k) { layer('skin' + k); part(ring(x, y, r * 1.02, r, 12, k), T.bleach, { ...sh, cell: r * .5, R: r * .8, dome: .9, w: 12, cast: 0, lift: -.16, k: k + 8 }, () => { cut([[x - r * .95, y + r * .18], [x - r * .2, y + r * .46], [x + r * .9, y + r * .12]], r * .15, T.bleach[0]); }); }
function strands() { const x = 742, y = 420, r = 128; [[-.5, 1.5, .3, -.5], [.55, 1.7, .32, .5], [0, 2.3, .42, .12]].forEach(([dy, l, w, e], i) => { layer('strand' + i); const t = tube([[x + r * .55, y + r * dy, r * w], [x + r * (.6 + l * .3), y + r * (dy * 1.2), r * w * .9], [x + r * (.6 + l * .66), y + r * (dy + e * .5), r * w * .45], [x + r * (.6 + l), y + r * (dy + e * .2), 2]]); part(hull(t, 0, 1, 1, -1, 12, true), T.flesh, { facet: .7, cell: 34, stretch: [3, 1, 0], R: r * .3, w: 12, k: l * 9 | 0, cast: 0, lift: -.06 }, () => cut([t.pt(.1, -.3), t.pt(.5, -.4), t.pt(.9, 0)], r * .08, T.flesh[0])); }); }
size(W, H); legs(true); farWing(); hindWing(); eye(...EYES[1], 0, 2); body(); foreWing(); eye(...EYES[0], 0, 1); legs(); head(); strands(); close();
module.exports = { W, H, ground: 1416, unit, LEG, HOLE, EYES };
