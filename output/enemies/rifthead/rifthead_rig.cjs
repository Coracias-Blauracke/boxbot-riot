// Rifthead put together from its layers. Every field of a pose is a difference from the resting drawing.
const R = require('./rig.cjs'), { put, at, bone, knee, chain, turned, ctxg, K } = R, N = require('./nest.cjs'), D = require('./rifthead_parts.cjs'), { unit, LEG, F } = D, { sin, cos, PI, atan2, hypot, max, min } = Math;
const C = [1020, 1145], BODY = [1330, 720], NECK = [1180, 640], JAW = [1150, 640], O = {}, LOG = {};
const p0 = (p, f) => [p[0] + (f?.x || 0), p[1] + (f?.y || 0)];
// The bones of a leg for hip H and foot f: thigh, shin and a foot that keeps its own angle.
function leg(k, B, f, order) { const r = LEG[k], H = B(r[0]), A = p0(r[2], f), full = R.dist(r[0], r[1]) + R.dist(r[1], r[2]); { const d = R.dist(H, A), m = full * .985; if (d > m && (f?.y || 0) < -1) { A[0] = H[0] + (A[0] - H[0]) * m / d; A[1] = H[1] + (A[1] - H[1]) * m / d; } } const kn = knee(H, A, R.dist(r[0], r[1]), R.dist(r[1], r[2]), R.sideOf(...r)); const reach = R.dist(H, A) / (R.dist(r[0], r[1]) + R.dist(r[1], r[2])); LOG[k] = max(LOG[k] || 0, reach);
    return { up: s => bone(r[0], r[1], H, kn, () => put(k + '_up', s), k + '_up'), lo: s => bone(r[1], r[2], kn, A, () => put(k + '_lo', s), k + '_lo'), heel: s => at(...r[2], { x: A[0] - r[2][0], y: A[1] - r[2][1], r: f?.r || 0 }, () => put(k + '_heel', s)), foot: s => at(...r[2], { x: A[0] - r[2][0], y: A[1] - r[2][1], r: f?.r || 0 }, () => put(k + '_foot', s)) }; }
function eye(n, sock, look = [0, 0], lid = 0) {
    const g = ctxg(), e = D[{ eu: 'EU', el: 'EL', en: 'EN' }[n]], s = e[3], d = (x, y) => ({ x: (x * cos(e[2]) - y * sin(e[2])) * s, y: (x * sin(e[2]) + y * cos(e[2])) * s }), P = K.path(sock), c = R.clamp(lid, -.25, 1);
    put(n + '_sock', 0); g.save(); g.clip(P); put(n + '_ball', 0); const q = d(...look); at(0, 0, q, () => put(n + '_slit', 0)); at(0, 0, { x: q.x * .3, y: q.y * .3 }, () => put(n + '_glint', 0));
    at(0, 0, d(4 * c, 108 * c - 8), () => put(n + '_lid', 21 * s)); at(0, 0, d(0, -26 * max(0, c)), () => put(n + '_low', 0)); g.restore(); g.save(); g.strokeStyle = K.ink; g.lineWidth = 12 * s + 2; g.lineJoin = 'round'; g.stroke(P); g.restore();
}
function creature(p) {
    const g = ctxg(), body = { x: 0, y: 0, r: 0, ...p.body }, B = q => turned(q, BODY, body), inBody = fn => at(...BODY, body, fn), feet = p.feet || {}, head = { x: 0, y: 0, r: 0, ...p.head }, j = { up: 0, lo: 0, ...p.jaw }, nh = { x: 0, y: 0, r: 0, beak: 0, ...p.nh }, fl = p.feel || (() => 0), look = p.look || O, lid = p.lid || O;
    for (const k of ['f1', 'f2']) { const l = leg(k, B, feet[k]); l.up(0); l.lo(8); }
    // the abdomen bends from ring to ring, all one way
    inBody(() => { const a = p.abd || 0, m = []; g.save(); D.AB_PIV.forEach((q, i) => { g.translate(...q); g.rotate(a * [.3, .3, .3, .25, .2][i]); g.translate(-q[0], -q[1]); m.push(g.getTransform()); }); for (let i = 4; i >= 0; i--) { g.setTransform(m[i]); put('ab' + i, i === 4 ? 0 : 16); } g.restore(); put('belly', 14); at(1400, 860, { sx: 1 + (p.swell || 0), sy: 1 + (p.swell || 0) }, () => { put('p3', 18); put('p3t', 0); }); });
    { const l = leg('loc', B, feet.loc); l.foot(0); l.lo(14); l.up(18); } inBody(() => put('cup', 16));
    { const l = leg('sm', B, feet.sm); l.up(12); l.lo(12); } inBody(() => at(1300, 870, { sx: 1 + (p.swell || 0), sy: 1 + (p.swell || 0) }, () => put('p2', 20)));
    { const l = leg('fore', B, feet.fore); l.foot(14); l.lo(14); l.up(14); } inBody(() => { at(1220, 870, { sx: 1 + (p.swell || 0), sy: 1 + (p.swell || 0) }, () => { put('p1', 22); put('p1t', 0); }); });
    // the rings of the neck share out what the head does
    inBody(() => D.NECK.forEach((_, i) => { const k = [.33, .68][i], open = (j.up * .5 + j.lo * .5) * k * .5; at(...NECK, { x: head.x * k, y: head.y * k, r: head.r * k + open }, () => put('neck' + i, 14)); }));
    const inHead = fn => inBody(() => at(...NECK, head, fn)), U = q => turned(q, JAW, { r: j.up }), Lw = q => turned(q, JAW, { r: j.lo });
    const poly = (pts, c, w) => { const P = K.path(pts); g.fillStyle = c; g.fill(P); if (w) { g.strokeStyle = K.ink; g.lineWidth = w; g.lineJoin = 'round'; g.stroke(P); } }, mid = (a, b, t, x) => [a[0] + (b[0] - a[0]) * t + x, a[1] + (b[1] - a[1]) * t];
    const taper = (pts, w, c) => { const t = K.tube(pts.map((q, i) => [q[0], q[1], Math.max(.5, w * sin(PI * (i + .15) / (pts.length - .7)))])); g.fillStyle = c; g.fill(K.path(K.hull(t, 0, 1, 1, -1, 8))); };
    // the mouth of the second head: dark, red far back, as wide as the beak is open
    const mouth = b => { const a = turned([790, 640], [985, 660], { r: b * .8 }), d = turned([800, 730], [985, 700], { r: -b * .7 }); poly([[...a, 1], mid(a, d, .5, 34), [...d, 1], [1000, 740, 1], [1000, 630, 1]], '#1a0c0a', 10); const e = turned([870, 655], [985, 660], { r: b * .8 }), f = turned([870, 722], [985, 700], { r: -b * .7 }); poly([[...e, 1], mid(e, f, .5, 24), [...f, 1], [1000, 730, 1], [1000, 640, 1]], '#4a1a15'); };
    inHead(() => {
        // the throat: the far side of both halves, and dark behind it
        { const a = U([900, 470]), b = Lw([900, 830]); poly([[...a, 1], mid(a, b, .28, 62), mid(a, b, .5, 84), mid(a, b, .72, 62), [...b, 1], [1140, 860, 1], U([1110, 500, 1]).concat(1)], '#4a1a15', 12); const c = U([960, 480]), d = Lw([960, 830]); poly([[...c, 1], mid(c, d, .28, 54), mid(c, d, .5, 72), mid(c, d, .72, 54), [...d, 1], [1150, 850, 1], U([1120, 500]).concat(1)], '#1a0c0a'); }
        // the second head on its neck: every ring goes a part of the way, the last one is the throat itself
        const hd = { x: nh.x, y: nh.y, r: nh.r }; for (let i = 0; i < D.NKN; i++) { const k = (i / (D.NKN - .4)) ** 1.1; at(...D.NROOT, { x: hd.x * k, y: hd.y * k, r: 0 }, () => { const s = D.NK.at((i + .5) / D.NKN); at(s.x, s.y, { r: hd.r * k }, () => put('nk' + i, i ? 12 : 0)); }); }
        at(...D.NROOT, { ...hd, x: hd.x - 14, sx: .88, sy: .88 }, () => {
            mouth(nh.beak); at(985, 700, { r: -nh.beak * .7 }, () => put('nh_low', 0));
            at(985, 660, { r: nh.beak * .8 }, () => { put('nh_top', 14); eye('en', D.SN, [look.nx || 0, look.ny || 0], lid.n || 0); put('en_brow', 6); put('nf_ring', 0); chain('nf', N.roots.nf, i => fl(3, i), 0); });
        });
        // the corner of the mouth: skin drawn from one half to the other
        { const a = U([1010, 560]), b = Lw([1000, 846]), W0 = [[...a, 1], mid(a, b, .25, 62), mid(a, b, .5, 86), mid(a, b, .75, 62), [...b, 1], [1150, 880], [1206, 800], [1220, 690], [1206, 590], U([1130, 510]).concat(1)], sh = [18, 14]; g.save(); g.globalCompositeOperation = 'source-atop'; g.globalAlpha = .55; poly(W0.map(q => [q[0] - sh[0], q[1] + sh[1], ...(q[2] ? [1] : [])]), '#1b1512'); g.restore(); poly(W0, F[1], 12); g.save(); g.clip(K.path(W0));
            poly([mid(a, b, 0, 60), mid(a, b, .25, 100), mid(a, b, .5, 120), mid(a, b, .75, 104), mid(a, b, 1, 90), [1260, 880, 1], [1260, 480, 1]], F[0]);
            // fibres gather at the hinge
            [[.16, 62], [.34, 80], [.52, 92]].forEach(([t, x], i) => { const q = mid(a, b, t, x), z = [1206, 640 + i * 34]; taper([z, [(q[0] + z[0] * 2) / 3, (q[1] + z[1] * 2) / 3 + 6], [(q[0] * 2 + z[0]) / 3, (q[1] * 2 + z[1]) / 3 + 7], q], 11, i % 2 ? F[1] : '#84402f'); }); g.restore(); }
    });
    inHead(() => at(...JAW, { r: j.lo }, () => { put('lower', 18); eye('el', D.SL, [look.lx || 0, look.ly || 0], lid.l || 0); put('lo_brow', 0); put('lo_ridge', 8); put('lf_ring', 0); chain('lf', N.roots.lf, i => fl(2, i), 0); }));
    inHead(() => at(...JAW, { r: j.up }, () => { put('upper', 20); eye('eu', D.SU, [look.ux || 0, look.uy || 0], lid.u || 0); at(1090, 268, { r: -max(-6, p.brow || 0) * .0065 }, () => put('up_brow', 9)); put('uf_ring', 0); chain('uf', N.roots.uf, i => fl(1, i), 0); }));
}
const SHELLS = [D.SH, D.JOINT, D.RAW, F, N.T.tooth, N.T.eye].flat(), KEEP = [...new Set([K.ink, '#1b1512', '#F0A08F', '#4a3326', '#70553e', '#a58d69', '#cdb994', '#a8702e', '#4a1a15', '#1a0c0a', '#b4a07d', '#cdbc9b', ...SHELLS])];
module.exports = { creature, C, unit, BODY, LEG, LOG, KEEP, BOX: [-400, -440, 3000, 1760] };
