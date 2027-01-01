// Legs of the elites, grown and not bolted on: thigh, knee, tapering shin, claw. Each segment is a layer of the rig.
const N = require('./nest.cjs'), { ink, ctx, path, cut, tube, layer } = N, { PI } = Math, { Path2D } = require('@napi-rs/canvas');
function outline(t, n = 14, a = 0, b = 1) { const l = [], r = []; for (let i = 0; i <= n; i++) { const k = a + (b - a) * i / n; l.push(t.pt(k, 1)); r.unshift(t.pt(k, -1)); } const e = t.at(b), cap = [.72, 0, -.72].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u + e.dx * e.r * z, e.y + e.ny * e.r * u + e.dy * e.r * z]; }); return [...l, ...cap, ...r]; }
function ribbon(t, a, b, u0, u1, n = 10) { const p = [], q = []; for (let i = 0; i <= n; i++) { const k = a + (b - a) * i / n, z = Math.sin(PI * Math.min(1, i / n)) ** .7, m = (u0 + u1) / 2; p.push(t.pt(k, m + (u1 - m) * z)); q.unshift(t.pt(k, m + (u0 - m) * z)); } p[0].push(1); p[n].push(1); return [...p, ...q.slice(1, -1)]; }
const f = (p, c) => { const g = ctx(); g.fillStyle = c; g.fill(path(p)); };
const litOf = t => { const s = t.at(.5); return s.nx * -.5 + s.ny * -.75 > 0 ? 1 : -1; };
function shade(t, C, lit) {
    f([...Array.from({ length: 11 }, (_, i) => t.pt(i / 10, -lit * (.18 + .12 * Math.sin(i * 1.1)))), ...Array.from({ length: 11 }, (_, i) => t.pt(1 - i / 10, -lit * 1.7))], C[1]);
    f(ribbon(t, .22, .98, -lit * .62, -lit * 1.5), C[0]); f(ribbon(t, .2, .9, lit * .34, lit * .8), C[3]);
}
const inside = (shape, w, C, fn) => { const g = ctx(), p = path(shape); if (w) { g.strokeStyle = ink; g.lineWidth = w; g.stroke(p); } g.fillStyle = C; g.fill(p); g.save(); g.clip(p); fn(); g.restore(); };
const sideOf = (a, k, b) => ((b[0] - a[0]) * (k[1] - a[1]) - (b[1] - a[1]) * (k[0] - a[0])) > 0 ? 1 : -1;
// rest: hip, knee, foot. r: widest of the thigh. skin: [dark, light] of the body it grows from. merge: the root has no line at all.
function leg(name, [hip, knee, foot], { r, C, skin, claw, w = 9, bow = 14, shinBow = 20, shin = 1, merge = false, root = .86, kn = .6, ridge = false }) {
    const mid = (a, b, s, n) => { const dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy); return [a[0] + dx * s + dy / l * n, a[1] + dy * s - dx / l * n]; }, side = sideOf(hip, knee, foot);
    const th = tube([[...hip, r * root], [...mid(hip, knee, .40, bow * side), r], [...mid(hip, knee, .8, bow * .5 * side), r * (kn + .16)], [...knee, r * kn]]), q = r * shin;
    const sn = tube([[...knee, q * .46], [...mid(knee, foot, .22, shinBow * side), q * .56], [...mid(knee, foot, .55, shinBow * 1.25 * side), q * .42], [...mid(knee, foot, .8, shinBow * .9 * side), q * .28], [...foot, 1.5]]), lt = litOf(th), ls = litOf(sn), g = () => ctx();
    layer(name + '_up'); { const o = outline(th), G = g(); if (!merge) { const e = th.at(0); o.push(...[-.6, 0, .6].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u - e.dx * e.r * z * .9, e.y + e.ny * e.r * u - e.dy * e.r * z * .9]; })); }
        if (merge) { // the line begins as a crease in the skin and grows to full width where the leg leaves the body
            const e = th.at(0); G.fillStyle = skin[0]; G.beginPath(); G.arc(e.x, e.y, e.r, 0, 7); G.fill();
            for (const s of [1, -1]) { const n = 26, a = s > 0 ? merge[0] : merge[1]; G.fillStyle = ink; const p = [], z = []; for (let i = 0; i <= n; i++) { const k = a + (1 - a) * i / n, ww = w * Math.min(1, i / 9) / Math.max(1, th.at(k).r); p.push(th.pt(k, s * (1 + ww))); z.unshift(th.pt(k, s * .8)); } p[0].push(1); z[n].push(1); p[n].push(1); z[0].push(1); G.fill(path([...p, ...z])); }
            const e1 = th.at(1); G.beginPath(); G.arc(e1.x, e1.y, e1.r + w * .97, 0, 7); G.fill(); }
        inside(o, merge ? 0 : w * 2, C[2], () => { shade(th, C, lt);
            // no line at the root: only the skin of the belly running out along the thigh in tongues
            const arc = (u, v) => { const p = []; for (let i = 0; i <= 6; i++) { const q = i / 3 - 1; p.push(th.pt(u - v * q * q, -q * 1.3)); } return p; }, R0 = merge ? .24 : .30;
            if (0) f([[...th.pt(0, 1.6), 1], ...arc(R0, .12), [...th.pt(0, -1.6), 1]], skin[0]); if (!merge && 0) f([[...th.pt(0, lt > 0 ? .2 : 1.6), 1], ...arc(R0, .12).filter((_, i) => lt > 0 ? i < 4 : i > 2).reverse(), [...th.pt(0, lt > 0 ? 1.6 : -.2), 1]], skin[1]);
            if (!merge) for (const [u, l, k] of [[.72, .44, .40], [.36, .52, .44], [0, .46, .46], [-.34, .54, .44], [-.72, .42, .42]]) cut([th.pt(R0 - .14, u), th.pt((l + R0 - .14) / 2, u * .95), th.pt(l, u * .8)], r * k * (merge ? 1 : .62), merge ? skin[0] : u * lt > -.1 ? C[1] : C[0], merge ? 1 : 0);
            cut([th.pt(.84, -.9), th.pt(.9, -.1), th.pt(.84, .9)], w * .8, C[0]); });
        if (merge) { const e = th.at(0); G.fillStyle = skin[0]; G.beginPath(); G.arc(e.x, e.y, e.r, 0, 7); G.fill(); } }
    layer(name + '_lo'); { const o = outline(sn, 16); o.splice(16, 5, [...foot, 1]); inside(o, w * 2, C[2], () => { shade(sn, C, ls);
        if (claw) { const t = sn, c = .66; f([[...t.pt(c, 1.5), 1], [...t.pt(c + .1, .5), 1], [...t.pt(c + .02, .1), 1], [...t.pt(c + .12, -.4), 1], [...t.pt(c, -1.5), 1], [...t.pt(1, -6), 1], [...t.pt(1, 6), 1]], claw[0]); f([[...t.pt(c - .04, ls * 1.5), 1], [...t.pt(c + .08, ls * .5), 1], [...t.pt(c + .03, ls * .0), 1], [...t.pt(1, 0), 1], [...t.pt(1, ls * 6), 1]], claw[1]); cut([t.pt(c + .1, ls * .6), t.pt(c + .18, ls * .5), t.pt(.98, 0)], q * .13, claw[2]);
            const z = [[...t.pt(c, 1.2), 1], [...t.pt(c + .1, .5), 1], [...t.pt(c + .02, .1), 1], [...t.pt(c + .12, -.4), 1], [...t.pt(c, -1.2), 1]], G = g(); G.strokeStyle = ink; G.lineWidth = Math.min(w * .75, q * .15); G.stroke(path(z, false)); } }); }
}
function worn(pts, r = 24) { const n = pts.length, out = []; pts.forEach((p, i) => { if (p[2] !== 1) return out.push(p); const a = pts[(i + n - 1) % n], b = pts[(i + 1) % n], la = Math.hypot(a[0] - p[0], a[1] - p[1]), lb = Math.hypot(b[0] - p[0], b[1] - p[1]); if (la < 1 || lb < 1) return out.push(p);
    const u = [(a[0] - p[0]) / la, (a[1] - p[1]) / la], v = [(b[0] - p[0]) / lb, (b[1] - p[1]) / lb], g = Math.acos(Math.max(-1, Math.min(1, u[0] * v[0] + u[1] * v[1]))); if (g < 1.25) return out.push(p);
    const d = Math.min(r, la * .36, lb * .36), h = d * .3; out.push([p[0] + u[0] * d, p[1] + u[1] * d], [p[0] + (u[0] + v[0]) * h * .55, p[1] + (u[1] + v[1]) * h * .55], [p[0] + v[0] * d, p[1] + v[1] * d]); }); return out; }
module.exports = { worn, leg, outline, ribbon, shade, litOf };
