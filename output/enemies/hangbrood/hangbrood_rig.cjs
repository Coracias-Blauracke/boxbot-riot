// Hangbrood put together from its layers. Every field of a pose is a difference from the drawing at rest.
const R = require('./rig.cjs'), S = require('./hangbrood_parts.cjs'), { put, at, bone, knee, turned, ctxg, warped, stats } = R, { legs, holes, mj, J, unit } = S, { sin, cos, PI, hypot, max, min, exp } = Math;
const HANG = [-.1, -.07, -.05, -.04, .1], O = {}, C0 = [S.midx, S.ground], BOX = [-420, -420, 2700, 1800], GB = [480, -360, 1480, 1500], none = () => [0, 0];
const A = (p, d) => [p[0] + d[0], p[1] + d[1]], d2 = (a, b) => hypot(a[0] - b[0], a[1] - b[1]);
function walker(k, w, F) { const [h, kn, t] = legs[k], f = F[k] || O, H = A(h, w(...h)), Z = [t[0] + (f.x || 0), t[1] + (f.y || 0)], j = knee(H, Z, d2(h, kn), d2(kn, t), R.sideOf(h, kn, t)); const s = k[0] === 'f' ? 8 : 14; bone(kn, t, j, Z, () => put(k + '_lo', s), k + '_lo'); bone(h, kn, H, j, () => put(k + '_up', s), k + '_up'); }
// s: open 0..1.2, push: how far the pod is out 0..1 (null: none), fat: swelling of the whole crater
function opening(n, s = O) {
    const { x, y, a, h, w } = holes[n], o = s.open || 0, f = (l, q) => [x + cos(a) * l - sin(a) * q, y + sin(a) * l + cos(a) * q], g = ctxg(), P = S.POD;
    g.save(); g.translate(x, y); g.rotate(a); g.scale(1 + (s.fat || 0) * .35, 1 + (s.fat || 0)); g.rotate(-a); g.translate(-x, -y);
    put(n + '_back', 0); at(...f(0, 0), { x: -cos(a) * o * h * .25, y: -sin(a) * o * h * .25 }, () => put(n + '_bk', 0));
    if (s.push != null) { const k = (w / 216) * 1.12 * (s.grow || 1), l = -h * .95 + s.push * h * 1.25, p = f(l, 0); g.save(); { const c = new R.Path2D(), q = [f(-h * .1, -w), f(h * 4, -w), f(h * 4, w), f(-h * .1, w)]; q.forEach((v, i) => i ? c.lineTo(...v) : c.moveTo(...v)); g.clip(c); } g.translate(...p); g.rotate(a - P.a); g.scale(k, k); g.translate(-P.x, -P.y); put('pod', 0); g.restore(); }
    for (const e of [-1, 1]) at(...f(-h * .05, e * w * .3), { r: e * o * .5 + (s.twist || 0), x: -sin(a) * e * o * w * .07, y: cos(a) * e * o * w * .07 }, () => put(n + (e < 0 ? '_l' : '_r'), 10));
    g.save(); { const c = new R.Path2D(); [f(-h * .2, -w), f(h * 4, -w), f(h * 4, w), f(-h * .2, w)].forEach((v, i) => i ? c.lineTo(...v) : c.moveTo(...v)); g.clip(c); } at(...f(0, 0), { x: -cos(a) * o * h * .3, y: -sin(a) * o * h * .3, sx: 1 + o * .05, sy: 1 + o * .05 }, () => put(n + '_m', 10)); g.restore(); put(n + '_front', 12); g.restore();
}
function creature(p = O) {
    const w = p.warp || none, F = p.feet || O, h = p.holes || O, q = p.pods || (() => O), g = ctxg();
    for (const k of ['f4', 'f3', 'f2', 'f1']) walker(k, w, F);
    warped(() => put('belly', 0), GB, w); for (const k of ['t3', 't2', 't1', 's4', 's3', 's2', 's1']) walker(k, w, F);
    const pod = (k, n, v) => { const o = q(k); at(v[0], v[1], { x: o.x, y: o.y, r: o.r, sx: o.s, sy: o.s }, () => put(n + v[4], 14)); };
    warped(() => { put('rear', 18); put('rearplate', 18); opening('o3', h.o3); put('upper', 18); opening('o2', h.o2); put('main', 24); for (const v of [S.inFilm[4], ...S.inFilm.slice(0, 4)]) pod(v[4], 'pf', v); put('film', 0); for (const v of [...S.through].reverse()) { pod(v[4] + 6, 'pt', v); put('sl' + v[4], 8); } put('shellrear', 20); opening('o1', h.o1); put('shellfront', 20); put('front', 22); }, GB, w, 22);
    // she hangs from the front: one chain from the root, each link turning on the one before
    const m = p.mother || O, ch = m.chain || [0, 0, 0, 0, 0], dr = w(...J.root), T = [[...J.root, ch[0]], [...J.s3, ch[1]], [...J.s2, ch[2]], [...J.s1, ch[3]], [...J.head, ch[4]]], lk = [];
    g.save(); g.translate(dr[0] + (m.x || 0), dr[1] + (m.y || 0)); T.forEach(([x, y, r], i) => { g.translate(x, y); g.rotate(r + HANG[i]); g.translate(-x - (i ? (m.pull || 0) / 4 : 0), -y); lk.push(g.getTransform()); });
    const on = (i, fn) => { g.setTransform(lk[i]); fn(); }, base = ctxg(), dang = (k, i) => on(i, () => { const a = (m.legs || none3)(k), j = mj[k]; const M = []; for (let n = 0; n < 3; n++) { g.translate(...j[n]); g.rotate(a[n] + (n ? 0 : .2)); g.translate(-j[n][0], -j[n][1]); M.push(g.getTransform()); } for (const n of [2, 1, 0]) { g.setTransform(M[n]); put(k + '_' + n, 8); } const t = M[2], e = j[3]; low(t.b * e[0] + t.d * e[1] + t.f); });
    for (const [k, i] of [['b3', 1], ['b2', 2], ['b1', 3]]) dang(k, i);
    { const a = lk[1], B = BASE, home = (x, y) => { const X = a.a * x + a.c * y + a.e, Y = a.b * x + a.d * y + a.f; return [(X - B.e) / B.a - x, (Y - B.f) / B.a - y]; }; g.setTransform(B); // its front end moves with her, its rear end with the growth, all between runs smoothly over
        warped(() => put('stalk', 0), [380, 400, 640, 700], (x, y) => { let t = Math.min(1, Math.max(0, (x - 596) / 150)); t = t * t * (3 - 2 * t); const p = home(x, y), q = w(x, y); return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]; }, 14, 9); }
    on(2, () => put('under', 0)); for (const [k, i] of [['a3', 1], ['a2', 2], ['a1', 3]]) dang(k, i);
    on(1, () => put('seg3', 10));
    on(2, () => put('seg2', 14));
    const thr = m.throat || 0; on(4, () => put('neck', 10)); on(4, () => at(300, 826, { sx: .5 + .5 * thr, sy: .36 + .64 * thr, r: (1 - thr) * -.1 }, () => { put('throat', 10); if (thr > .02) { g.save(); g.globalAlpha = Math.min(1, thr * 1.3); g.drawImage(R.K.layers['throat' + (m.kind || 'a')].im, R.K.layers['throat' + (m.kind || 'a')].x, R.K.layers['throat' + (m.kind || 'a')].y); g.restore(); } })); on(3, () => put('seg1', 14));
    on(4, () => { const ja = m.jaws || 0, fe = m.feeler || (() => 0); g.save(); g.translate(44, 12); R.chain('ff', S.feel, i => fe(i + .8) + (i ? 0 : .16), 0); g.restore(); at(110, 826, { r: ja * .5 }, () => put('jawfar', 0)); at(200, 820, { sx: 1 + ja * .15, sy: 1 + ja * 1.5, y: ja * 12 }, () => put('mouth', 0)); at(290, 846, { r: -ja * .8 }, () => put('chin', 8)); put('head', 14);
        const e = m.eyes || [0, 0, 0]; S.eye(g, 276, 781, .2, .32, e[2]); S.eye(g, 216, 777, .05, .48, e[1]); S.eye(g, 122, 804, -.2, .88, e[0]); put('brow', 10); R.chain('fn', S.feel, fe, 0); put('socket', 0); at(140, 858, { r: -ja }, () => put('jawnear', 10)); const t = g.getTransform(); last.mouth = [(t.a * 66 + t.c * 930 + t.e - BASE.e) / BASE.a, (t.b * 66 + t.d * 930 + t.f - BASE.f) / BASE.a]; });
    g.restore(); warped(() => put('frontplate', 18), GB, w, 18);
}
const none3 = () => [0, 0, 0], last = { low: 0, mouth: [80, 890] }; let BASE; const low = y => { last.low = max(last.low, (y - BASE.f) / BASE.a); };
const draw = p => { BASE = ctxg().getTransform(); creature(p); };
// where the pod of an opening stands, and its turn, when it lets go
const muzzle = (n, l = .55) => { const { x, y, a, h } = holes[n]; return [x + cos(a) * h * l, y + sin(a) * h * l]; };
const world = (q, x, y) => [x + (q[0] - S.midx) * unit, y + (q[1] - S.ground) * unit];
module.exports = { R, S, creature: draw, C0, BOX, unit, last, muzzle, world };
