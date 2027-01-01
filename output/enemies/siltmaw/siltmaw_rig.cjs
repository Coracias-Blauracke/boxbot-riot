// Siltmaw put together from its layers. Every field of a pose is a difference from the drawing at rest.
const R = require('./rig.cjs'), S = require('./siltmaw_parts.cjs'), K = require('./kit.cjs'), { put, at, bone, knee, leg, turned, ctxg, lerp } = R, { layers, legs, hooks, unit } = S, { createCanvas } = require('@napi-rs/canvas'), { sin, cos, PI, atan2, hypot, max, min, floor, ceil } = Math;
const C = [800, 938], BODY = [960, 620], HEAD = [620, 590];
// ---- bending a hook: its picture hangs on a line of four points
const half = {}; function small(n) { if (half[n]) return half[n]; const l = layers[n], w = ceil(l.im.width / 2), h = ceil(l.im.height / 2), c = createCanvas(w, h), q = c.getContext('2d'); q.imageSmoothingQuality = 'high'; q.drawImage(l.im, 0, 0, l.im.width / 2, l.im.height / 2); return half[n] = { d: q.getImageData(0, 0, w, h).data, w, h, x: l.x, y: l.y }; }
const NT = 30, VS = [-1, -.5, 0, .5, 1];
function grid(p) { const t = K.tube(p.map(v => [v[0], v[1], 1])), e = .004, out = []; for (let i = 0; i <= NT; i++) { const k = -.3 + 1.4 * i / NT, c = max(0, min(1, k)), s = t.at(c), b = t.at(c > .5 ? c - .02 : c + .02), len = hypot(b.x - s.x, b.y - s.y) / .02; out.push([s.x + s.dx * (k - c) * len, s.y + s.dy * (k - c) * len, s.dx, s.dy]); } return out; }
function bend(n, p, cast = 18) {
    const g = ctxg(), src = small(n), A = grid(hooks[n].p), B = grid(p), m = g.getTransform(), w = hooks[n].w * 2.3, pa = [], pb = []; let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
    for (let i = 0; i <= NT; i++) for (const v of VS) { const a = A[i], b = B[i], X = b[0] - b[3] * v * w, Y = b[1] + b[2] * v * w, x = m.a * X + m.c * Y + m.e, y = m.b * X + m.d * Y + m.f; pa.push([(a[0] - a[3] * v * w - src.x) / 2, (a[1] + a[2] * v * w - src.y) / 2]); pb.push([x, y]); x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y); }
    x0 = floor(x0); y0 = floor(y0); const cw = max(1, ceil(x1) - x0 + 1), ch = max(1, ceil(y1) - y0 + 1), cv = createCanvas(cw, ch), q = cv.getContext('2d'), im = q.createImageData(cw, ch), d = im.data;
    const tri = (i, j, k) => { const a = pb[i], b = pb[j], c = pb[k], D = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1]); if (Math.abs(D) < 1e-6) return; const X0 = max(0, ceil(min(a[0], b[0], c[0]) - x0 - .5)), X1 = min(cw - 1, floor(max(a[0], b[0], c[0]) - x0 - .5)), Y0 = max(0, ceil(min(a[1], b[1], c[1]) - y0 - .5)), Y1 = min(ch - 1, floor(max(a[1], b[1], c[1]) - y0 - .5));
        for (let y = Y0; y <= Y1; y++) for (let x = X0; x <= X1; x++) { const px = x + x0 + .5 - a[0], py = y + y0 + .5 - a[1], u = (px * (c[1] - a[1]) - (c[0] - a[0]) * py) / D, v = ((b[0] - a[0]) * py - px * (b[1] - a[1])) / D; if (u < -1e-4 || v < -1e-4 || u + v > 1.0001) continue;
            const sx = pa[i][0] + u * (pa[j][0] - pa[i][0]) + v * (pa[k][0] - pa[i][0]) - .5, sy = pa[i][1] + u * (pa[j][1] - pa[i][1]) + v * (pa[k][1] - pa[i][1]) - .5, ix = floor(sx), iy = floor(sy); if (ix < 0 || iy < 0 || ix >= src.w - 1 || iy >= src.h - 1) continue;
            const fx = sx - ix, fy = sy - iy, s = src.d, o = (iy * src.w + ix) * 4, w0 = (1 - fx) * (1 - fy) * s[o + 3], w1 = fx * (1 - fy) * s[o + 7], w2 = (1 - fx) * fy * s[o + src.w * 4 + 3], w3 = fx * fy * s[o + src.w * 4 + 7], t = w0 + w1 + w2 + w3, e = (y * cw + x) * 4; if (t <= d[e + 3]) continue; for (let z = 0; z < 3; z++) d[e + z] = (s[o + z] * w0 + s[o + 4 + z] * w1 + s[o + src.w * 4 + z] * w2 + s[o + src.w * 4 + 4 + z] * w3) / t; d[e + 3] = t; } };
    for (let i = 0; i < NT; i++) for (let j = 0; j < VS.length - 1; j++) { const a = i * VS.length + j, b = a + 1, c = a + VS.length, e = c + 1; tri(a, b, c); tri(b, e, c); }
    q.putImageData(im, 0, 0); const z = hypot(m.a, m.b); g.save(); g.setTransform(1, 0, 0, 1, 0, 0);
    if (cast) { const s = createCanvas(cw, ch), r = s.getContext('2d'); r.drawImage(cv, 0, 0); r.globalCompositeOperation = 'source-in'; r.fillStyle = '#1b1512'; r.fillRect(0, 0, cw, ch); g.globalCompositeOperation = 'source-atop'; g.globalAlpha = .55; g.drawImage(s, x0 + cast * .7 * z, y0 + cast * z); g.globalCompositeOperation = 'source-over'; g.globalAlpha = 1; }
    g.drawImage(cv, x0, y0); g.restore();
}
// Turn each piece of the line by its own angle; what follows goes with it. Lengths stay.
function curl(p, turns, dx = 0, dy = 0) { const out = [[p[0][0] + dx, p[0][1] + dy]]; let a = 0; for (let i = 1; i < 4; i++) { a += turns[i - 1] || 0; const x = p[i][0] - p[i - 1][0], y = p[i][1] - p[i - 1][1], o = out[i - 1]; out.push([o[0] + x * cos(a) - y * sin(a), o[1] + x * sin(a) + y * cos(a)]); } return out; }
// Between two lines: every piece swings and grows from one to the other. Past 0 and 1 too.
function swing(p, q, t) { const k = min(1.05, max(-.35, t)), out = [[lerp(p[0][0], q[0][0], k), lerp(p[0][1], q[0][1], k)]]; for (let i = 1; i < 4; i++) { const a = atan2(p[i][1] - p[i - 1][1], p[i][0] - p[i - 1][0]), b = atan2(q[i][1] - q[i - 1][1], q[i][0] - q[i - 1][0]); let d = b - a; while (d > PI) d -= 2 * PI; while (d < -PI) d += 2 * PI; const l = lerp(hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]), hypot(q[i][0] - q[i - 1][0], q[i][1] - q[i - 1][1]), k), e = a + d * k, o = out[i - 1]; out.push([o[0] + cos(e) * l, o[1] + sin(e) * l]); } return out; }
// The knuckle of a hook with its eye; it gives a little when the hook swings.
function knuckle(n, turn = 0, shut = 0, look = 0) { const k = S.knuckles[n], g = ctxg(); at(k.x, k.y, { r: turn }, () => { put('kn_' + n, 10); S.eye(g, k.x - cos(k.a) * 26, k.y - sin(k.a) * 26, k.a, .74, shut, look); }); }
const O = {}, p0 = (p, f) => [p[0] + (f?.x || 0), p[1] + (f?.y || 0)];
function fore(n, A, B, f = O, between) {
    const H = B(A.S), W = p0(A.H, f), l1 = hypot(A.E[0] - A.S[0], A.E[1] - A.S[1]), l2 = hypot(A.H[0] - A.E[0], A.H[1] - A.E[1]), e = knee(H, W, l1, l2, -1);
    bone(A.S, A.E, H, e, () => put(n + '_up', 0), n + '_up'); between?.(); at(...A.H, { x: f.x, y: f.y, r: f.r || 0 }, () => put(n + '_hand', 14)); bone(A.E, A.H, e, W, () => put(n + '_lo', 14), n + '_lo'); return e;
}
function small2(k, B, F) { const r = legs[k], A = B(r[0]), Z = p0(r[2], F[k]), kn = knee(A, Z, hypot(r[1][0] - r[0][0], r[1][1] - r[0][1]), hypot(r[2][0] - r[1][0], r[2][1] - r[1][1]), -1); bone(r[1], r[2], kn, Z, () => put(k + '_lo', 12), k + '_lo'); bone(r[0], r[1], A, kn, () => put(k + '_up', 12), k + '_up'); }
const EYED = { k1: 'h4', k2: 'h5', k3: 'h6', k4: 'h3' }, TURNS = { k1: 'h4', k2: 'h5', k3: 'h6', k4: 'h3', b1: 'h1', b2: 'h7', b3: 'h8', b4: 'h2' };
function creature(p = O) {
    const body = { x: 0, y: 0, r: 0, ...p.body }, B = q => turned(q, BODY, body), inBody = fn => at(...BODY, body, fn), F = p.feet || O, h = { ...p.hooks }, bl = p.blink || O, head = p.head || O, inHead = (fn, k = 1) => inBody(() => at(...JOINT, { x: (head.x || 0) * k, y: (head.y || 0) * k, r: (head.r || 0) * k }, fn)), pl = p.plates || [0, 0, 0];
    const less = a => a && a.map(v => v * .6); h.h6 ||= less(h.h3); h.h7 ||= less(h.h1); h.h8 ||= less(h.h2);
    fore('fa', S.farArm, B, F.fa); small2('f2', B, F); small2('f3', B, F);
    inBody(() => { at(1380, 640, { r: p.tail || 0 }, () => put('tail', 0)); put('belly'); });
    small2('n1', B, F); small2('n2', B, F);
    inBody(() => { at(1290, 560, { r: pl[0] }, () => put('pl3', 22)); at(1190, 500, { r: (pl[0] + pl[1]) / 2 }, () => put('pl2', 22)); at(1060, 450, { r: pl[1] }, () => put('pl1', 22)); put('neck1', 10); }); inHead(() => put('neck2', 14), .5);
    const headNow = () => inHead(() => { for (const k of ['b1', 'b4', 'b2', 'b3']) bend(k, curl(hooks[k].p, h[TURNS[k]] || O3), 0); put('gum', 0); put('helm', 22); for (const k of ['k4', 'k1', 'k3', 'k2']) { const t = h[TURNS[k]] || O3; bend(k, curl(hooks[k].p, t), 14); knuckle(k, t[0] * .35, bl[EYED[k]] || 0, p.look || 0); } });
    fore('na', S.arm, B, F.na, () => { inBody(() => at(760, 420, { r: pl[2] }, () => put('pl0', 24))); headNow(); });
}
const O3 = [0, 0, 0], JOINT = [750, 590];
// t: { hooks: [8 x how far shut], rise: how far it is still under, blink, back, gulp }
function trap(t) {
    const g = ctxg(), M = S.mouth;
    g.save(); { const c = new R.Path2D(); c.moveTo(-400, -700); c.lineTo(2000, -700); c.lineTo(2000, 711); for (let i = 0; i <= 40; i++) { const u = 1 - i / 20; c.lineTo(780 + 500 * (t.pit ?? 1) * u, 711 + (13 + 200 * (t.pit ?? 1)) * Math.sqrt(max(0, 1 - u * u))); } c.lineTo(-400, 711); c.closePath(); g.clip(c); }
    at(...M, { y: t.rise * 640, r: t.r || 0, sx: t.sx ?? 1, sy: t.sy ?? 1 }, () => {
        const h = i => { const a = S.trapHook(i), q = swing(a, S.trapHook(i, true), t.hooks[i]); let d = atan2(q[1][1] - q[0][1], q[1][0] - q[0][0]) - atan2(a[1][1] - a[0][1], a[1][0] - a[0][0]); d = atan2(sin(d), cos(d)); bend('t' + i, q, 12); knuckle('t' + i, d * .6, t.blink[i], t.look || 0); };
        put('ring', 0); put('gums', 0); at(M[0], M[1] + 14, { sx: 1 + (t.gulp || 0), sy: 1 + (t.gulp || 0) }, () => put('gullet', 0)); for (const i of [0, 7, 1, 6]) h(i); for (const i of [5, 2, 4, 3]) h(i);
    }); g.restore();
}
module.exports = { R, S, creature, trap, curl, C, BODY, unit, TC: S.mouth, BOX: [-420, -560, 2500, 1900] };
