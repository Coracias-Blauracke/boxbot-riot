// Hollowmaul put together from its layers. Every field of a pose is a difference from the concept drawing.
const R = require('./rig.cjs'), { put, at, bone, knee, leg, chain, turned, ctxg, lerp } = R, N = require('./nest.cjs'), { ground, unit, LEGS, J, BACK } = require('./hollowmaul_parts.cjs'), { sin, cos, PI, atan2, hypot } = Math;
const C = [1000, 1570], BODY = [1330, 1000], HEAD = [590, 880], O = {};
const lg = k => [LEGS[k].hip, LEGS[k].knee, [LEGS[k].foot[0], LEGS[k].foot[1] - 10]], F1 = lg('f1'), F2 = lg('f2'), R1 = lg('r1'), R2 = lg('r2'), ARM = [[470, 1010], [440, 1176], [370, 1300]];
const SH = [720, 770], EL = [640, 1040], FACE = [632, 1570];
const L3 = [[1220, 730], [1492, 410]], L2 = [[1492, 410], [1185, 125]], L1 = [[1185, 125], [508, 205]], len = b => hypot(b[1][0] - b[0][0], b[1][1] - b[0][1]), ang = b => atan2(b[1][1] - b[0][1], b[1][0] - b[0][0]);
const REST = { a3: ang(L3), a2: ang(L2) , a1: ang(L1), am: PI / 2 + .1, s: 1 };
const p0 = (p, f) => [p[0] + (f?.x || 0), p[1] + (f?.y || 0)];
// The long limb. The clips say where its maul goes in the measures of the first drawing (a3, a2, a1, am, s);
// the arm of this one takes the wrist there by folding and unfolding, and its bones keep their length.
const A3 = [J.sh, J.el], A2 = [J.el, J.el2], A1 = [J.el2, J.wr], LEN = [len(A3), len(A2), len(A1)], SUM = LEN[0] + LEN[1] + LEN[2], fold = (a, b) => { let d = ang(b) - ang(a); while (d > 0) d -= 2 * PI; return -d; }, RATIO = fold(A2, A1) / fold(A3, A2);
const wristOf = (B, l) => { const s = l.s ?? 1, S = B(L3[0]), step = (p, a, d) => [p[0] + cos(a) * d, p[1] + sin(a) * d]; return step(step(step(S, l.a3, len(L3) * (1 + (s - 1) * .8)), l.a2, len(L2) * s), l.a1, len(L1) * (1 + (s - 1) * 1.1)); };
// Both elbows share the folding in the measure they have at rest.
function unfold(S, W, s) {
    const end = t => [LEN[0] + cos(t) * LEN[1] + cos(t * (1 + RATIO)) * LEN[2], -sin(t) * LEN[1] - sin(t * (1 + RATIO)) * LEN[2]], D = hypot(W[0] - S[0], W[1] - S[1]) / s; let a = 0, b = 2.75; for (let i = 0; i < 40; i++) { const m = (a + b) / 2, e = end(m); if (hypot(...e) > D) a = m; else b = m; }
    const t = (a + b) / 2, e = end(t), a3 = atan2(W[1] - S[1], W[0] - S[0]) - atan2(e[1], e[0]); return [a3, a3 - t, a3 - t * (1 + RATIO)];
}
const BROW = [[84, 770], [150, 715], [250, 725], [96, 912], [196, 816], [320, 768], [450, 790], [590, 760]], CLUB = [[20, -46], [70, -92], [70, 92], [150, -108], [150, 108], [235, -130], [235, 130], [290, -60], [290, 60], [292, 0]], EDGE = 9 + 6;
// Smallest space between the long maul and the head with its feelers, contours counted.
function gapOf(W, am, B, h) {
    const H = BROW.map(q => B(turned(q, HEAD, h))), M = CLUB.map(([l, v]) => [W[0] + cos(am) * l - sin(am) * v, W[1] + sin(am) * l + cos(am) * v]); let m = 1e9;
    const seg = (p, a, b) => { const x = b[0] - a[0], y = b[1] - a[1], t = Math.max(0, Math.min(1, ((p[0] - a[0]) * x + (p[1] - a[1]) * y) / (x * x + y * y))); return hypot(p[0] - a[0] - x * t, p[1] - a[1] - y * t); };
    const chain = [[0, 1], [1, 2], [3, 4], [4, 5], [5, 6], [6, 7]], rim = [[0, 1], [1, 3], [3, 5], [5, 7], [7, 9], [9, 8], [8, 6], [6, 4], [4, 2], [2, 0]]; for (const [a, b] of chain) for (const p of M) m = Math.min(m, seg(p, H[a], H[b])); for (const [a, b] of rim) for (const p of H) m = Math.min(m, seg(p, M[a], M[b]));
    let sh = 1e9; const SB = SHELL.map(B); for (const p of SB) for (const [a, b] of rim) sh = Math.min(sh, seg(p, M[a], M[b])); for (let i = 1; i < SB.length; i++) for (const p of M) sh = Math.min(sh, seg(p, SB[i - 1], SB[i]));
    // inside one another
    const inside = p => { let c = 0; rim.forEach(([a, b]) => { const A = M[a], Z = M[b]; if ((A[1] > p[1]) !== (Z[1] > p[1]) && p[0] < (Z[0] - A[0]) * (p[1] - A[1]) / (Z[1] - A[1]) + A[0]) c ^= 1; }); return c; }; if (H.some(inside)) m = -20; if (SB.some(inside)) sh = -20;
    return [m - EDGE, sh - EDGE];
}
const SHELL = [.02, .08, .14, .2, .26, .32, .38].map(t => BACK.pt(t, t > .17 && t < .3 ? 1.2 : 1.14)), AIR = 62, AIRB = 40, LOG = { gap: 1e9, back: 1e9, s: 1, pulled: 0, fold: [] };
function muscle(S, a, F) {
    // Raw flesh from the torn edge, where its fibres stay, to the cuff of the arm, which moves.
    const g = ctxg(), R0 = 100, K = N, d = [cos(a), sin(a)], n = [-d[1], d[0]], P0 = (l, u) => [S[0] + d[0] * l + n[0] * u, S[1] + d[1] * l + n[1] * u], c = n[0] * -.58 + n[1] * -.81, out = [[196, -104], [110, -116], [20, -104], [-62, -78], [-98, 0], [-62, 78], [20, 104], [110, 116], [196, 104]].map(q => P0(...q)), path = K.path(out), T = K.T.flesh;
    g.save(); g.lineJoin = g.lineCap = 'round'; g.strokeStyle = K.ink; g.lineWidth = 26; g.stroke(path); g.fillStyle = T[2]; g.fill(path); g.clip(path);
    const side = (sg, k, w, col) => { if (k <= .03) return; const e = sg * 118, i = sg * (118 - w * k); g.fillStyle = col; g.fill(K.path([[...P0(-110, e), 1], [...P0(-110, i * .7), 1], P0(0, i * .9), P0(100, i), [...P0(210, i * .9), 1], [...P0(210, e), 1]])); };
    side(c > 0 ? -1 : 1, Math.abs(c), 96, T[1]); side(c > 0 ? -1 : 1, Math.abs(c) - .35, 60, T[0]); side(c > 0 ? 1 : -1, Math.abs(c) - .1, 62, T[3]);
    // Strands keep their place in the shell and wind into the cuff: a few broad, most thin, some lost half way.
    const STR = [[24, 0, 1], [10, 0, .7], [44, 1, 1], [9, 0, .5], [15, 0, 1], [36, 2, 1], [11, 0, .62], [26, 1, .9], [9, 0, 1], [21, 0, .8], [40, 1, 1], [10, 0, 1], [14, 0, .55], [34, 2, .9], [9, 0, 1], [18, 0, 1], [30, 1, .8], [11, 0, .7], [13, 0, 1], [38, 2, 1]];
    for (const pass of [1, 2, 0]) STR.forEach(([w, tone, far], i) => { if (pass !== tone) return; const u = F + (i + .45 * sin(i * 5.1)) * 2 * PI / STR.length, x = cos(u), y = sin(u), ll = x * d[0] + y * d[1], v = x * n[0] + y * n[1], show = Math.min(1, (.8 - ll) * 2); if (show <= 0) return; const tw = Math.sin(Math.asin(Math.max(-1, Math.min(1, v))) * .9 + .5), end = 40 + 170 * far, mid = v * 112 * .55 + tw * 112 * .45; const t = K.tube([[S[0] + x * R0, S[1] + y * R0, w * .25 * show], [...P0(end * .45, mid * 1.05), w * .5 * show], [...P0(end, (v + (tw - v) * far) * 92), Math.max(1.2, w * (far < 1 ? .1 : .34) * show)]]); g.fillStyle = tone === 1 ? T[v * c > .05 ? 3 : 1] : tone === 2 ? T[1] : T[0]; g.fill(K.path(K.hull(t, 0, 1, 1, -1, 8))); });
    // wet: it stays where the light is
    { const k = Math.min(1, Math.abs(c) * 1.6), sg = c > 0 ? 1 : -1; for (const [a, b, u, w] of [[-20, 70, .62, 9], [84, 128, .5, 6], [20, 104, .26, 5]]) { const t = K.tube([[...P0(a, sg * u * 104), 1], [...P0((a + b) / 2, sg * (u + .05) * 112), w * k], [...P0(b, sg * (u - .05) * 104), 1]]); g.fillStyle = T[4]; g.fill(K.path(K.hull(t, 0, 1, 1, -1, 8))); } }
    g.restore();
}
function limb(B, l, body, h) {
    const S = B(J.sh), W0 = wristOf(B, l), W = [...W0], am = l.am, head = { x: 0, y: 0, r: 0, ...h }; { const k = Math.max(0, Math.min(1, W[0] / 300)); W[0] -= 40 * k; W[1] -= 22 * k; } for (let i = 0; i < 60; i++) { const [m, b] = gapOf(W, am, B, head); if (m >= AIR && b >= AIRB) break; if (m < AIR) W[1] -= Math.max(1, (AIR - m) * .5); if (b < AIRB) { const e = Math.max(1, (AIRB - b) * .5); W[0] -= e * .7; W[1] -= e * .7; } }
    let D = hypot(W[0] - S[0], W[1] - S[1]), s = 1; const most = .975 * SUM; if (D > most) { if (l.fast) s = Math.min(1.1, D / most); if (D > most * s) { const k = most * s / D; LOG.pulled = Math.max(LOG.pulled, D - most * s); W[0] = S[0] + (W[0] - S[0]) * k; W[1] = S[1] + (W[1] - S[1]) * k; } }
    const [a3, a2, a1] = unfold(S, W, s), step = (p, a, d) => [p[0] + cos(a) * d, p[1] + sin(a) * d], k3 = step(S, a3, LEN[0] * s), k2 = step(k3, a2, LEN[1] * s), w = step(k2, a1, LEN[2] * s); { const q = gapOf(w, am, B, head); LOG.gap = Math.min(LOG.gap, q[0]); LOG.back = Math.min(LOG.back, q[1]); } LOG.s = Math.max(LOG.s, s); LOG.last = { S, k3, k2, w };
    const ball = (n, rest, p) => at(...rest, { x: p[0] - rest[0], y: p[1] - rest[1] }, () => put(n, 12));
    at(...J.wr, { x: w[0] - J.wr[0], y: w[1] - J.wr[1], r: am - PI / 2, sx: 1, sy: l.ms ?? 1 }, () => put('limb_maul'));
    ball('ball1', J.wr, w); bone(...A1, k2, w, () => put('limb1'), 'limb1'); ball('ball2', J.el2, k2); bone(...A2, k3, k2, () => put('limb2'), 'limb2'); ball('ball3', J.el, k3);
    muscle(S, a3, body.r + .2); bone(...A3, S, k3, () => put('limb3', 24), 'limb3'); return step(w, am, 294 * (l.ms ?? 1));
}
// Angles that put the face of the long maul at F with the maul pointing am, for a given a3.
function reach(B, a3, F, am, s, up = 1, ms = 1) {
    const S = B(L3[0]), l3 = len(L3) * (1 + (s - 1) * .8), k3 = [S[0] + cos(a3) * l3, S[1] + sin(a3) * l3], w = [F[0] - cos(am) * 298 * ms, F[1] - sin(am) * 298 * ms], k2 = knee(k3, w, len(L2) * s, len(L1) * (1 + (s - 1) * 1.1), up), miss = hypot(w[0] - k2[0], w[1] - k2[1]) / (len(L1) * (1 + (s - 1) * 1.1));
    return { a3, a2: atan2(k2[1] - k3[1], k2[0] - k3[0]), a1: atan2(w[1] - k2[1], w[0] - k2[0]), am, s, ms, miss };
}
function creature(p) {
    const body = { x: 0, y: 0, r: 0, ...p.body }, B = q => turned(q, BODY, body), inBody = fn => at(...BODY, body, fn), f = p.feet || O, h = p.head || O, fl = p.feel || (() => 0), t = p.tail || [0, 0, 0], ribs = p.ribs || [0, 0, 0, 0], g = ctxg();
    leg(F1, ['f1_up', 'f1_lo'], B(F1[0]), p0(F1[2], f.f1)); leg(F2, ['f2_up', 'f2_lo'], B(F2[0]), p0(F2[2], f.f2));
    inBody(() => { const q = p.glow || O; at(1050, 760, { x: q.x, y: q.y, sx: q.s ?? 1, sy: q.s ?? 1 }, () => { put('glow'); if (q.hot > 0) { g.save(); g.globalAlpha = Math.min(1, q.hot); put('glow_hot', 0); g.restore(); } });
        [[870, 1], [968, 2], [1064, 3], [1152, 4]].forEach(([x, k]) => at(x, 690, { r: ribs[k - 1] }, () => put('rib' + k, 14))); });
    if (p.orb) inBody(() => at(1000, 400, { x: p.orb.x, y: p.orb.y, sx: p.orb.s, sy: p.orb.s * (p.orb.q ?? 1), r: p.orb.r }, () => put('orb', 0)));
    const near = (L, n, o) => { const H = B(L[0]), F = p0(L[2], o), d = R.dist, kn = knee(H, F, d(L[0], L[1]), d(L[1], L[2]), R.sideOf(...L)); bone(L[1], L[2], kn, F, () => put(n + '_lo'), n + '_lo'); bone(L[0], L[1], H, kn, () => put(n + '_up'), n + '_up'); };
    inBody(() => { put('back_flesh', 24); at(1368, 800, { r: .032 * Math.tanh((t[2] || 0) / .07) }, () => put('abdomen', 18)); });
    // each near leg comes out from under the rim of the ring drawn after it
    const tail2 = inBody; near(R2, 'r2', f.r2); tail2(() => put('back2', 20)); near(R1, 'r1', f.r1); inBody(() => { put('back3', 20); put('back4', 20); put('back5', 24); put('sh_hole', 0); });
    const inHead = fn => inBody(() => at(...HEAD, h, fn));
    inHead(() => { at(...ARM[0], { r: p.arm || 0 }, () => { put('arm_up'); at(...ARM[1], { r: (p.arm2 ?? p.arm) || 0 }, () => put('arm_lo')); }); });
    inBody(() => at(560, 880, { r: (h.r || 0) * .35, x: (h.x || 0) * .4, y: (h.y || 0) * .4 }, () => put('neck1'))); inBody(() => at(560, 880, { r: (h.r || 0) * .7, x: (h.x || 0) * .8, y: (h.y || 0) * .8 }, () => put('neck2')));
    inHead(() => { chain('fe', N.roots.fe, i => fl(1, i)); at(240, 1050, { r: p.needle || 0 }, () => put('needle')); put('head'); });
    { const m = { x: 0, y: 0, r: 0, ...f.maul }, F = [FACE[0] + m.x, FACE[1] + m.y], E = [F[0] + (EL[0] - FACE[0]) * cos(m.r) - (EL[1] - FACE[1]) * sin(m.r), F[1] + (EL[0] - FACE[0]) * sin(m.r) + (EL[1] - FACE[1]) * cos(m.r)], S = B(SH);
        const a = atan2(E[1] - S[1], E[0] - S[0]) - atan2(EL[1] - SH[1], EL[0] - SH[0]);
        bone(SH, EL, S, E, () => put('maul_flesh', 24), 'maul_flesh'); at(...FACE, m, () => put('maul', 22)); at(...EL, { x: E[0] - EL[0], y: E[1] - EL[1], r: (a + m.r) / 2 }, () => put('elbow', 20)); at(...SH, { x: S[0] - SH[0], y: S[1] - SH[1], r: body.r * .4 + a * .6 }, () => put('pauldron', 22)); inBody(() => put('sh_arch', 22)); }
    inBody(() => put('socket', 0)); const face = limb(B, { ...REST, ...p.limb }, body, h); inBody(() => put('socket_lip', 18)); return face;
}
module.exports = { creature, reach, B: b => q => turned(q, BODY, { x: 0, y: 0, r: 0, ...b }), C, REST, LOG, unit, BOX: [-1200, -1450, 3900, 3200], SH };
