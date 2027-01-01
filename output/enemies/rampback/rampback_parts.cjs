// Rampback: the back sank into a chute, the tail end became a socket. It moults into a ball and sends it down over its head.
const { layer, close, size } = require('./kit.cjs');
const N = require('./nest.cjs'), { P, ink, T, CALM, begin, ctx, part, fill, line, cut, tube, hull, spike, path, limb, cracks, lip, feeler, ring, frame, finish } = N, { sin, cos, PI } = Math, L = require('./elegs.cjs'), FR = require('./rampback_front.cjs');
const W = 1560, H = 1256, ground = 1200, unit = 200 / 1330;
const sh = { cell: 90, jit: .18, facet: .92 };
const BALL = [960, 330, 205];
// The husk, rolled up as a woodlouse rolls: its plates lie round a hub, each over the next, each ending in a hook.

// The ball is drawn without any light of its own, in its palest tone. The rig lays the light over it, so that the light stays while the ball turns.
const SKINS = '#dfd2b2';
function ball(x, y, r, a = 0, count = 7) {
    const o = (t, q, k) => { const p = [x + cos(t) * r * q, y + sin(t) * r * q]; if (k) p.push(1); return p; }, n = 7, st = 2 * PI / n, g = ctx();
    const flat = (pts, c, inside) => { const pp = path(pts); g.fillStyle = c; g.fill(pp); g.save(); g.clip(pp); inside && inside(); g.restore(); g.strokeStyle = ink; g.lineWidth = 12; g.stroke(pp); };
    flat(ring(x, y, r * .9, r * .9, 24), '#4a3328');
    const plate = (i, half) => { const t = a + i * st, e = t + st, sw = [[1.0, 0], [.84, -.05], [.62, -.24], [.38, -.66], [.16, -1.5]], seam = (b, from) => sw.slice(from).map(([q, d]) => o(b + d, q)), far = seam(e, 0);
        const pts = [...seam(t - .16, 0).reverse().slice(0, 4), o(t, 1.0), o(t + st * .5, 1.02), o(e - .16, 1.04), o(e + .12, 1.42, 1), ...far]; pts[0].push(1);
        flat(half ? [o(t + st * .45, 1.02, 1), o(e - .16, 1.04), o(e + .12, 1.42, 1), ...far, o(t + st * .3 - .6, .4)] : pts, SKINS, () => {
            // each plate dips under the next: one dark band along its root, the same on all seven
            if (!half) line(seam(t + .02, 0), r * .2, '#b39f7c'); lip([o(e + .1, 1.34), ...far], r * .04, '#f4ead2', ink, 5); }); };
    for (let i = 0; i < count; i++) plate(i); 
}
// Hips stand in one row in the belly; the rim of the flank covers the near ones.
const LEG = {"f1":[[812,884],[732,1008],[822,1110]],"f2":[[1004,852],[1096,981],[1016,1110]],"f3":[[1168,822],[1374,884],[1232,1108]],"n1":[[716,893],[624,1014],[722,1114]],"n2":[[906,870],[1018,990],[930,1114]],"h":[[1100,822],[1382,777],[1336,1114]]};
const BC = { near: ['#1e1a18', '#3a332e', '#665d54', '#a1968a'], far: ['#1b1714', '#2c2622', '#413a34', '#5d5349'] }, SKIN = { near: ['#332d28', '#3d3630'], far: ['#1d1917', '#272220'] }, CLAW = [P.shell_sand, P.shell_edge, P.porcelain], FCLAW = ['#6b5b47', '#8d7a60', '#a8957a'];
function farLegs() { for (const k of ['f1', 'f2', 'f3']) L.leg(k, LEG[k], { r: k === 'f3' ? 62 : 44, C: BC.far, skin: SKIN.far, w: 8, claw: FCLAW, shinBow: 12, shin: k === 'f3' ? .9 : 1, bow: k === 'f3' ? 24 : 12 }); }
function belly() {
    layer('belly'); part([[400, 880, 1], [560, 780], [780, 640], [1000, 590], [1200, 640], [1265, 740], [1180, 850], [1020, 928], [820, 944], [640, 952], [480, 950]], T.basalt, { R: 80, dome: .7, w: 13, lift: -.5 });
}
// Four calm plates, each over the next, fixed to the body. Together they end in one rim.
const TOP = [[470, 900], [640, 770], [800, 660], [960, 630], [1120, 640]], LOW = [[452, 938], [636, 884], [836, 838], [1036, 796], [1270, 726]];
function flank() {
    layer('flank'); for (let i = 3; i >= 0; i--) { const a = TOP[i], b = TOP[i + 1], c = LOW[i], d = LOW[i + 1], last = i === 3, back = last ? [[1204, 628], [1262, 668]] : [[b[0] + 46, (b[1] * 2 + d[1]) / 3], [d[0] + 34, (b[1] + d[1] * 2) / 3 - 6]];
        const low = [[d[0] + (last ? -6 : 14), d[1], 1], [(c[0] + d[0] * 2) / 3, (c[1] + d[1] * 2) / 3 + (last ? 44 : 20)], [(c[0] * 2 + d[0]) / 3, (c[1] * 2 + d[1]) / 3 + (last ? 36 : 16)], [c[0] - 10, c[1] + 8, 1]];
        part([[a[0], a[1] - 60, 1], [b[0], b[1] - 60, 1], ...back, ...low], T.basalt, { R: 62, dome: .6, w: 13, cast: 18, up: .06, sharp: 1 }, () => {
            const up = (k, from = 0) => low.slice(from).map(([x, y], j) => [x + (j ? 0 : 20), y - k]); line(up(0), 50, ink); line(up(0), 34, '#8d8274'); line(up(-8), 22, '#5d554d');
            line(back.concat([low[0]]).map(([x, y]) => [x - 13, y]), 7, '#8d8274');
            const m = (u, v) => [a[0] + (b[0] - a[0]) * u + (c[0] - a[0] + (d[0] - b[0] - c[0] + a[0]) * u) * v, a[1] + (b[1] - a[1]) * u + (c[1] - a[1] + (d[1] - b[1] - c[1] + a[1]) * u) * v];
            cut([m(.3, .36), m(.6, .33), m(.95, .36)], 15, '#ab9f8d'); if (i) cut([m(.42, .5), m(.64, .49), m(.84, .51)], 8, '#8d8274'); }); }
}
function socket() {
    // A crescent of shell round the place where the ball grows, lined with the skin it grows from.
    const [x, y] = BALL, o = (a, r, k) => { const q = [x + cos(a) * r, y + sin(a) * r]; if (k) q.push(1); return q; };
    for (const [nm, a0, a1] of [['lin4', .12, 1.75], ['lin3', -.58, .36], ['lin2', -1.16, -.36]]) layer(nm) || part([o(a0, 222, 1), o(a0 + (a1 - a0) * .33, 216), o(a0 + (a1 - a0) * .66, 216), o(a1, 222, 1), o(a1 - .06, 340, 1), o((a0 + a1) / 2, 385), o(a0 + .04, 350, 1)], T.flesh, { facet: .5, cell: 50, R: 50, w: 12, lift: .02 }, () => { for (let i = 0; i < 9; i++) cut([o(-1.1 + i * .31, 204), o(-1.06 + i * .31, 250), o(-1.1 + i * .31, 304)], 13, T.flesh[i % 2 ? 4 : 0]); });
    // Half a bowl, blunt at the lip: a cup for the ball and never a sting.
    const seg = (a, b, r0, r1, k) => part([o(a, 268, 1), o((a + b) / 2, 272), o(b, 268, 1), o(b + .05, (268 + r1) / 2), o(b - .03, r1 + 30, 1), o((a + b) / 2, (r0 + r1) / 2 + 12), o(a, r0, 1)], T.basalt, { ...sh, k, R: 60, dome: .7, w: 13, cast: 20, rim: T.basalt[4] }, () => { for (const [q, w] of [[.34, 20], [.48, 10]]) cut([.2, .5, .8].map(u => o(a + (b - a) * u, 268 + ((r0 + r1) / 2 - 268) * (q + .05 * sin(u * 3)))), w, T.basalt[4]); lip([o(b, 256), o(b + .05, (268 + r1) / 2), o(b - .03, r1 + 44)], 10, T.basalt[4]); });
    layer('seg2'); seg(-.42, -1.02, 436, 408, 2); layer('seg3'); seg(.3, -.5, 452, 436, 3); layer('seg4'); seg(1.45, .22, 390, 452, 4);
}
const NEAR = [[104, 926], [230, 905], [380, 850], [540, 750], [690, 640], [830, 560], [960, 545], [1080, 570]];
function chute() { FR.collar(); }
function nearRim() {}
function head() { FR.neck(); FR.head(); FR.tailEnd(); }
function nearLegs() {
    L.leg('n1', LEG.n1, { shinBow: 13, r: 52, C: BC.near, skin: SKIN.near, claw: CLAW }); L.leg('n2', LEG.n2, { shinBow: 13, r: 56, C: BC.near, skin: SKIN.near, claw: CLAW });
    L.leg('h', LEG.h, { r: 86, C: BC.near, skin: SKIN.near, claw: CLAW, bow: 30, shinBow: 26, shin: .86, root: .8 });
}
size(W, H); farLegs(); socket(); belly(); flank(); chute(); nearRim(); head(); nearLegs();
// The ball at 24 angles, so that the light stays above while it turns; and the same skin while it winds up.
const TURNS = 1, WIND = 14; for (let i = 0; i < TURNS; i++) { layer('ball' + i); ball(...BALL, .25 + i * 2 * PI / TURNS); }
for (let i = 0; i < WIND; i++) { const g = i / WIND; layer('wind' + i); ball(BALL[0], BALL[1], BALL[2] * (.34 + .66 * (1 - (1 - g) ** 1.7)), .25 - (1 - g) ** 1.4 * 4.4, Math.min(7, 2 + Math.floor(g * 6.5))); }
// A loose strip of skin on its way out of the lining.
layer('strip'); { const t = tube([[1010, 560, 46], [900, 590, 54], [800, 540, 50], [740, 440, 34], [760, 350, 4]]); part(hull(t, 0, 1, 1, -1, 12, true), T.sand, { cell: 80, jit: .16, facet: .9, stretch: [2, 1, 3], w: 12, lift: -.1 }, () => lip([t.pt(0, .8), t.pt(.5, .85), t.pt(1, .4)], 8, P.shell_edge, ink, 5)); }
close(); module.exports = { W, H, ground: 1118, unit, LEG, BALL, TURNS, WIND };
