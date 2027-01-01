// Three warnings for the charge. All are polygons in the lane's own axes: s runs from the boss to the end, v across, -108 to 108.
// Every outline point has an anchor on the spine of its piece: pulled there, the same polygon is the fill, the burst and the rip.
const R = require('./rig.cjs'), K = R.K, { sin, cos, PI, min, max, abs, hypot } = Math, { clamp, lerp } = R, E = 108, L = 770, h = (i, k) => K.hash(i, k, 91);
const near = (p, sp) => { let b = [1e9]; for (let i = 0; i < sp.length - 1; i++) { const [a, c] = [sp[i], sp[i + 1]], dx = c[0] - a[0], dy = c[1] - a[1], t = clamp(((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy || 1)), q = [a[0] + dx * t, a[1] + dy * t], d = hypot(p[0] - q[0], p[1] - q[1]); if (d < b[0]) b = [d, q]; } return b[1]; };
const piece = (pts, spine, o) => ({ pts, spine, an: pts.map(p => near(p, spine)), ...o });
// One torn arrowhead: two arms, split by a crack. Its two barbs end exactly on the edges of the danger.
function arrow(tip, len, thick, seed, at) {
    return [1, -1].map(g => { const off = g > 0 ? 3 : -4, S = t => tip - len * t ** 1.12, J = i => h(i, seed + (g > 0 ? 0 : 40)), out = [[tip + (g > 0 ? 0 : -16), off]];
        for (let i = 1; i < 4; i++) { const t = i * .25 - .06 + J(i) * .09; out.push([S(t) + 3, g * E * t], [S(t) - 15 - 9 * J(i + 9), g * E * (t - .035)]); } out.push([S(1) - 34, g * E]);
        const inn = []; for (let i = 3; i > 0; i--) { const t = i * .25 - .05 + J(i + 20) * .08, k = thick * (1.02 - t * .36); inn.push([S(t) - k + 9, g * E * (t + .02)], [S(t) - k - 12 * J(i + 30), g * E * (t - .05)]); } inn.push([tip - thick * (g > 0 ? 1 : 1.2), off]);
        const sp = [[tip - thick * .35, off], [S(.5) - thick * .33, g * E * .5], [S(1) - 30, g * E]]; return piece([...out, ...inn], sp, { at, s: tip - len * .6 }); });
}
// A claw furrow: thin where the claw went in, broad where it tore out. Barbs point the way of the charge; on the edge side their tips touch it.
function gash(a, b, vOf, w, seed, edge = 0) { const n = Math.max(3, Math.round((b - a) / 74)), fat = u => .22 + .78 * sin(PI * clamp(u * .62 + .02) ) ** 1.1, W = u => w * (u > .8 ? fat(.8) * (1 - (u - .8) / .2 * .55) : fat(u)), sp = Array.from({ length: 9 }, (_, i) => { const s = lerp(a, b, i / 8); return [s, vOf(s)]; });
    const side = g => { const o = []; for (let i = 0; i < n; i++) { const u = clamp((i + .2 + .65 * h(i, seed + g)) / n, .08, .92), s = lerp(a, b, u), c = vOf(s), r = W(u) * (.8 + .4 * h(i, seed + 9 * g)), lim = v => clamp(v, -E, E); const k = .75 + .7 * h(i, seed + 3 * g); o.push([s - 34 * k, lim(c + g * r * .58)], [s + 24 * k, edge === g && u > .2 ? g * (i % 2 ? E : E - 9 * k) : lim(c + g * r * (1 + .5 * k))], [s + 5 * k, lim(c + g * r * .56)]); } return o; };
    return piece([[a, vOf(a)], ...side(-1), [b, vOf(b)], ...side(1).reverse()], sp, { s: (a + b) / 2, rip: 1 }); }
// A tooth out of the edge, leaning the way the charge goes.
function tooth(g, s, w, lean, reach, at) { const e = g * E, v = k => g * (E - (E - reach) * k); return piece([[s, e, 1], [s + w * .30, v(.10)], [s + w * .62 + lean * .2, v(.30)], [s + w * .72 + lean * .62, v(.68)], [s + w * .55 + lean, v(1), 1], [s + w * .95 + lean * .66, v(.52)], [s + w * 1.02 + lean * .22, v(.20)], [s + w * 1.04, g * (E - 5), 1], [s + w * .8, v(.07)], [s + w * .62, v(.17), 1], [s + w * .36, v(.05)]], [[s + w * .2, e], [s + w, e]], { at, s: s + w, smooth: 1 }); }
const A = [[142, 92, 60, 1], [276, 88, 58, 2], [428, 122, 78, 3], [586, 98, 62, 4], [L, 150, 96, 5]].flatMap((q, i) => arrow(...q, i * .115));
const head = (() => { const [a, b] = arrow(L, 142, 84, 15, 0); return [a, b].map(p => ({ ...p, rip: 1 })); })();
const B = [gash(20, 372, s => -62 - 20 * sin(s / 150), 30, 1, -1), gash(352, 690, s => -84 + 16 * sin((s - 350) / 190), 36, 2, -1), gash(60, 560, s => 10 - 16 * sin(s / 130), 25, 3), gash(590, 700, s => 4, 15, 4), gash(0, 250, s => 66 + 18 * sin(s / 110), 28, 5, 1), gash(226, 668, s => 84 - 14 * sin((s - 226) / 240), 38, 6, 1), ...head];
const C = (() => { const up = [[52, 84, 52, -14], [160, 60, 44, 30], [236, 102, 66, -26], [362, 66, 48, 20], [446, 112, 74, -30]], lo = [[10, 70, 46, 24], [98, 98, 62, -22], [218, 62, 46, 26], [298, 108, 70, -28], [428, 64, 46, 22], [508, 96, 60, -16]], o = [...up.map(q => [-1, ...q]), ...lo.map(q => [1, ...q])].map(([g, s, w, l, r]) => tooth(g, s, w, l, r, s / L * .5));
    // at the end the two jaws themselves
    const jaw = (g, d) => piece([[612 + d, g * E, 1], [660 + d, g * 101], [712 + d, g * 74], [746, g * 36], [L, g * -2 + d * .2, 1], [734, g * 15], [706 + d, g * 30, 1], [704 + d, g * 41], [676 + d, g * 40, 1], [672 + d, g * 58], [640 + d, g * 62, 1], [640 + d, g * 80]], [[612 + d, g * E], [690 + d, g * 74], [748, g * 24]], { at: .5, s: 690, smooth: 1 }); return [...o, jaw(-1, 0), jaw(1, 12)]; })();
const LANES = { a: A, b: B, c: C };
const RED = [211, 70, 72], LIGHT = [240, 160, 143], mixc = (a, b, t) => a.map((v, i) => Math.round(lerp(v, b[i], t))), rgb = (c, a) => `rgba(${c.join()},${a})`;
// G, which, place(s,v) -> screen, z pixels to a unit, p 0..1 of the warning; then since = frames after the start and front(f) = how far the boss has come.
function draw(G, key, place, z, p, frames = 22, since = -1, front = () => 0) {
    const P = LANES[key], poly = (c, k, extra) => { const pts = c.pts.map((q, i) => { const a = c.an[i], w = typeof k === 'function' ? k(a, i) : k; return [...place(lerp(a[0], q[0], w), lerp(a[1], q[1], w)), ...(q[2] || !c.smooth ? [1] : [])]; }); return K.path(pts); };
    const live = [], dead = []; for (const c of P) { let d = -1; if (since >= 0) for (let i = 0; i <= since; i++) if (front(i) > (c.rip ? c.an[0][0] : c.s)) { d = since - i; break; } if (c.rip && d >= 0) { dead.push([c, d]); if (front(since) < L - 20) live.push([c, d]); } else (d < 0 ? live : dead).push([c, d]); }
    G.save(); G.lineJoin = G.lineCap = 'round';
    const hot = since >= 0 ? (since === 0 ? 1 : .35) : clamp((p - .86) / .14) * .1, tear = clamp(p / .46), run = lerp(60, L + 90, tear);
    for (const [c] of live) { // what is not out yet is a hair crack, so the whole reach is known at once
        const hair = (from = 0) => { for (const [col, w] of [['rgba(24,22,20,.9)', 5], ['rgba(190,70,68,.95)', 1.8]]) { G.strokeStyle = col; G.lineWidth = w * z; G.beginPath(); c.spine.forEach((q, i) => { const o = c.spine[i - 1]; if (i && hypot(q[0] - o[0], q[1] - o[1]) > 34) { G.lineTo(...place((q[0] + o[0]) / 2 + 7, (q[1] + o[1]) / 2 + 4)); } G[i ? 'lineTo' : 'moveTo'](...place(...q)); }); G.stroke(); } };
        let open = 1; if (c.rip) { if (run <= c.spine[0][0] && c.spine[0][0] < c.spine[c.spine.length - 1][0]) { hair(); continue; } open = a => clamp((run - a[0]) / 80); if (since < 0) hair(); else { const fr = front(since); open = a => clamp((a[0] - fr + 20) / 70); } } else { const age = (p - c.at) * frames; if (since < 0 && age <= 0) { hair(); continue; } open = since >= 0 ? 1 : [.55, .85][Math.floor(age)] ?? 1; }
        const full = poly(c, open), fk = c.rip ? p ** 1.5 : clamp((p - c.at * .5) / (1 - c.at * .5)) ** 1.5, g = typeof open === 'function' ? a => open(a) * min(1, .12 + .88 * fk) : open * min(1, .12 + .88 * fk);
        G.save(); if (c.rip && since >= 0) { const fr = front(since) - 4; G.clip(K.path([[fr, -400], [L + 300, -400], [L + 300, 400], [fr, 400]].map(q => [...place(...q), 1]))); }
        G.strokeStyle = '#181614'; G.lineWidth = 6.5 * z; G.stroke(full); G.fillStyle = rgb([101, 34, 35], .78); G.fill(full);
        G.save(); G.clip(full); G.fillStyle = rgb(mixc(RED, LIGHT, hot), .95); G.fill(poly(c, since >= 0 ? 1 : g)); G.restore(); G.strokeStyle = rgb(mixc(LIGHT, [255, 232, 214], hot), 1); G.lineWidth = 2.4 * z; G.stroke(full); G.restore(); }
    // gone over: every piece falls into the triangles it is made of
    for (const [c, a0] of dead) { const n = c.pts.length; let a = a0, k = a / 8; if (!c.rip && a > 7) continue; for (let i = 0; i < n; i += 1) { if (c.rip) { a = -1; for (let j = 0; j <= since; j++) if (front(j) > c.an[i][0]) { a = since - j; break; } if (a < 0 || a > 7) continue; k = a / 8; } const q = c.pts[i], r = c.pts[(i + 1) % n], an = c.an[i], m = [(q[0] + r[0] + an[0]) / 3, (q[1] + r[1] + an[1]) / 3], t = a - a * a / 22, dx = (-3 - 6 * h(i, 3)) * t + (h(i, 8) - .5) * 5 * t, dy = (m[1] / E) * 7 * t * h(i, 4) + (h(i, 5) - .5) * 5 * t, turn = (h(i, 6) - .5) * .5 * a, sc = (1 - k) * .95;
            const pts = [q, r, an].map(w => { const X = (w[0] - m[0]) * sc, Y = (w[1] - m[1]) * sc; return place(m[0] + dx + X * cos(turn) - Y * sin(turn), m[1] + dy + X * sin(turn) + Y * cos(turn)); }); G.beginPath(); pts.forEach((w, j) => G[j ? 'lineTo' : 'moveTo'](...w)); G.closePath(); G.strokeStyle = '#181614'; G.lineWidth = 2.5 * z * sc; G.stroke(); G.fillStyle = rgb(mixc(RED, [138, 118, 96], clamp(k * 1.5)), 1); G.fill(); }
        a = a0; if (a < 7) for (let i = 0; i < 3; i++) { const w = c.pts[(i * 4 + 1) % n], [x, y] = place(w[0] - 5 * a, w[1]); R.puff(G, x, y, (6 + 7 * h(i, n + 2)) * z, (a + .6) / 7.6, i); } }
    G.restore();
    // and as each comes out it throws up a little of the floor
    if (since < 0) P.forEach((c, j) => { const t0 = c.rip ? .46 * clamp((c.spine[c.spine.length - 1][0] - 60) / (L + 30)) : c.at, a = (p - t0) * frames; if (a >= 0 && a < 5) for (let i = 0; i < 2; i++) { const w = c.pts[(i * 5 + j) % c.pts.length], [x, y] = place(w[0], w[1] * .9); R.puff(G, x, y - a * z, (5 + 5 * h(i, j)) * z, (a + .5) / 5.6, i + j); } });
}
module.exports = { draw, LANES, L, E };
