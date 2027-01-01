// The legs under Brimshell. Each grows out of the belly at one fixed hip: a strong thigh, a knee, a shin that tapers, a claw dipped in tar.
const N = require('./nest.cjs'), R = require('./rig.cjs'), { P, ink, T, ctx, path, part, cut, tube } = N, { sideOf } = R, spr = fn => fn, { PI } = Math;
const U = { near: { root: ['#73342b', '#98493b'], tone: [T.stone[0], T.stone[1], T.stone[2], T.stone[4]] }, far: { root: ['#3d2420', '#542e28'], tone: ['#1e1a17', '#2d2823', '#3f3932', '#524a41'] } };
// Outline of a limb whose far end is round. Light comes from the top left.
function outline(t, n = 14, a = 0, b = 1) { const l = [], r = []; for (let i = 0; i <= n; i++) { const k = a + (b - a) * i / n; l.push(t.pt(k, 1)); r.unshift(t.pt(k, -1)); } const e = t.at(b), cap = [.55, 0, -.55].map(u => { const z = Math.sqrt(1 - u * u); return [e.x + e.nx * e.r * u + e.dx * e.r * z * .9, e.y + e.ny * e.r * u + e.dy * e.r * z * .9]; }); return [...l, ...cap, ...r]; }
function ribbon(t, a, b, u0, u1, n = 10) { const p = [], q = []; for (let i = 0; i <= n; i++) { const k = a + (b - a) * i / n, z = Math.sin(PI * Math.min(1, i / n)) ** .7, m = (u0 + u1) / 2; p.push(t.pt(k, m + (u1 - m) * z)); q.unshift(t.pt(k, m + (u0 - m) * z)); } p[0].push(1); p[n].push(1); return [...p, ...q.slice(1, -1)]; }
const body = (shapes, w, C, inside) => { const g = ctx(), pp = shapes.map(s => path(s)); g.strokeStyle = ink; g.lineWidth = w; pp.forEach(p => g.stroke(p)); g.fillStyle = C; pp.forEach(p => g.fill(p)); g.save(); const all = new (require('@napi-rs/canvas').Path2D)(); pp.forEach(p => all.addPath(p)); g.clip(all); inside(g); g.restore(); };
const f = (g, p, c) => { g.fillStyle = c; g.fill(path(p)); };
function shade(g, t, C, lit) {
    f(g, [...Array.from({ length: 11 }, (_, i) => t.pt(-.0 + i / 10 * 1.0, -lit * (.18 + .12 * Math.sin(i * 1.1)))), ...Array.from({ length: 11 }, (_, i) => t.pt(1 - i / 10, -lit * 1.7))], C[1]);
    f(g, ribbon(t, .22, .98, -lit * .62, -lit * 1.5), C[0]); f(g, ribbon(t, .2, .9, lit * .34, lit * .8), C[3]);
}
const litOf = t => { const s = t.at(.5); return s.nx * -.5 + s.ny * -.75 > 0 ? 1 : -1; };
// hip, knee, foot; r: widest of the thigh; bow: how the thigh and the shin curve
function leg({ hip, knee, foot, r, bow = 14, shinBow = 24, horn = false, hornTurn = -.62, root = .86, end = .6, far = false, k = 1 }) {
    const C = far ? U.far : U.near, c = C.tone, mid = (a, b, s, n) => { const dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy); return [a[0] + dx * s + dy / l * n, a[1] + dy * s - dx / l * n]; }, side = sideOf(hip, knee, foot), w = far ? 8 : 9, tip = [foot[0], foot[1] - 10];
    const th = tube([[...hip, r * root], [...mid(hip, knee, .42, bow * side), r], [...mid(hip, knee, .8, bow * .5 * side), r * (.18 + end)], [...knee, r * end]]);
    const sn = tube([[...knee, r * .46], [...mid(knee, foot, .24, shinBow * side), r * .56], [...mid(knee, foot, .56, shinBow * 1.25 * side), r * .44], [...mid(knee, foot, .8, shinBow * 1.1 * side), r * .31], [...tip, 2]]), lt = litOf(th), ls = litOf(sn);
    const up = spr(() => { const shapes = [outline(th)]; let h; if (horn) { const s = th.at(1), a = s.a + hornTurn, q = (l, v) => [knee[0] + Math.cos(a) * l - Math.sin(a) * v, knee[1] + Math.sin(a) * l + Math.cos(a) * v]; h = [[...q(-20, -r * .5)], q(r * .62, -r * .44), q(r * 1.3, -r * .34), [...q(r * 2.35, -r * .5), 1], q(r * 1.4, r * .02), q(r * .72, r * .4), q(-10, r * .5)]; shapes.unshift(h); h.q = q; }
        body(shapes, w * 2, c[2], g => { shade(g, th, c, lt);
            if (h) { const q = h.q; f(g, [[...q(r * .62, -r * .7), 1], [...q(r * 1.02, -r * .2), 1], [...q(r * .8, r * .08), 1], [...q(r * 1.12, r * .5), 1], [...q(r * 2.6, r * .1), 1], [...q(r * 2.5, -r), 1]], P.shell_edge); f(g, [[...q(r * .9, -r * .7), 1], [...q(r * 1.5, -r * .27), 1], [...q(r * 2.4, -r * .5), 1], [...q(r * 2, -r), 1]], P.bone); }
            // raw where it has just come through: no line, only the skin changing into shell
const z = horn ? 1.34 : 1, arc = (u, v) => { const p = []; for (let i = 0; i <= 6; i++) { const q = i / 3 - 1; p.push(th.pt((u - v * q * q) * z, -q * 1.3)); } return p; }; f(g, [[...th.pt(0, 1.6), 1], ...arc(.25, .1), [...th.pt(0, -1.6), 1]], C.root[1]); f(g, [[...th.pt(0, lt > 0 ? .2 : 1.6), 1], ...arc(.25, .1).filter((_, i) => lt > 0 ? i > 2 : i < 4), [...th.pt(0, lt > 0 ? -1.6 : -.2), 1]], C.root[0]);
            for (const [u, l0, q, l = .2 + (l0 - .2) * .62] of [[.72, .46, .40], [.36, .53, .44], [0, .50, .46], [-.34, .56, .44], [-.72, .46, .42]]) cut([th.pt(.14 * z, u), th.pt((l + .14) / 2 * z, u * .95), th.pt(l * z, u * .8)], r * q, u * lt > 0 ? C.root[1] : C.root[0], 1);
            // the crease above the knee
            cut([th.pt(.84, -.9), th.pt(.9, -.1), th.pt(.84, .9)], far ? 5 : 8, c[0]); }); });
    const low = spr(() => { const o = outline(sn, 16); o.splice(16, 5, [...tip, 1]); body([o], w * 2, c[2], g => shade(g, sn, c, ls));
        const t = sn; part([t.pt(.72, 1.0, 1), t.pt(.79, .3), t.pt(.74, -1.0, 1), t.pt(.8, -1.2), t.pt(.9, -1.3), [...tip, 1], t.pt(.9, 1.3), t.pt(.8, 1.2)], far ? ['#4a4036', '#5f5346', '#786a58', '#786a58', '#93846e'] : T.tooth, { R: 20, w: 11, cast: 0 }, () => cut([t.pt(.8, ls * .4), t.pt(.86, ls * .5), t.pt(.94, ls * .3)], 7, far ? '#93846e' : P.porcelain)); });
    return { hip, knee, foot, up, low, far, r, l1: Math.hypot(knee[0] - hip[0], knee[1] - hip[1]), l2: Math.hypot(foot[0] - knee[0], foot[1] - knee[1]), side };
}
let TAR, glow, SHINE; const use = o => ({ TAR, glow, SHINE } = o);
const round = (pts, tones, o) => part(outline(tube(pts)), tones, { facet: .9, cell: 40, stretch: [2.6, 1, tube(pts).at(.5).a], w: 11, ...o });
// A leg it once walked on: dry, thin, curled over the basin, tar running down it. Three joints: hip, knee, ankle.
const DRY = { near: ['#261d18', '#46372d', '#68574a', '#8f7e6b'], far: ['#1c1714', '#302722', '#473b33', '#5f5146'] };
function dead([hip, knee, ankle, tip], r, { far = false, broken = false, runs = [] } = {}) {
    const c = far ? DRY.far : DRY.near, w = far ? 7 : 8, mid = (a, b, s, n) => { const dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy); return [a[0] + dx * s + dy / l * n, a[1] + dy * s - dx / l * n]; }, sd = sideOf(hip, knee, ankle);
    const dl = Math.hypot(knee[0] - hip[0], knee[1] - hip[1]), th = tube([[hip[0] - (knee[0] - hip[0]) / dl * 46, hip[1] - (knee[1] - hip[1]) / dl * 46, r * .8], [...hip, r * .82], [...mid(hip, knee, .4, r * .35 * sd), r], [...mid(hip, knee, .78, r * .2 * sd), r * .66], [...knee, r * .62]]), sn = tube([[...knee, r * .46], [...mid(knee, ankle, .3, r * .4 * sd), r * .58], [...mid(knee, ankle, .7, r * .4 * sd), r * (broken ? .56 : .36)], [...ankle, r * (broken ? .54 : .3)]]);
    // from b, where it is thin, down to a drop at a
    const flow = (t, a, b, u, k) => { const pts = [t.pt(a, u), t.pt((a + b) / 2, u * .7), t.pt(b, u)], g = ctx(), d = t.pt(a, u); for (const [c, x] of [[EMB[0], 5], [TAR[2], 1]]) { cut(pts, k + x, c, 1); g.fillStyle = c; g.beginPath(); g.ellipse(d[0], d[1], (k + x) * .56, (k + x) * .74, 0, 0, 7); g.fill(); } cut([[d[0] - k * .18, d[1] - k * .5], [d[0] - k * .24, d[1]], [d[0] - k * .1, d[1] + k * .4]], k * .24, SHINE); };
    const upper = spr(() => body([outline(th)], w * 2, c[2], g => { shade(g, th, c, litOf(th)); cut([th.pt(.8, -.9), th.pt(.87, 0), th.pt(.8, .9)], 7, c[0]); cut([th.pt(.3, .1), th.pt(.5, .3), th.pt(.62, .15)], 6, c[0]); for (const q of runs) if (q[0] === 0) flow(th, ...q.slice(1)); }));
    const lower = spr(() => { let o = outline(sn); if (broken) { o = outline(sn, 12, 0, .74); o.splice(13, 3, [...sn.pt(.92, .55), 1], [...sn.pt(.72, .2), 1], [...sn.pt(.86, -.25), 1], [...sn.pt(.7, -.6), 1]); o[12].push(1); o[17] && (o[17][2] = 1); }
        body([o], w * 2, c[2], g => { shade(g, sn, c, litOf(sn)); if (broken) { f(g, [[...sn.pt(1, 1.4), 1], [...sn.pt(.66, 1.3), 1], [...sn.pt(.60, .4), 1], [...sn.pt(.66, -.2), 1], [...sn.pt(.55, -1.4), 1], [...sn.pt(1, -1.4), 1]], '#74402f'); f(g, [[...sn.pt(1, .5), 1], [...sn.pt(.72, .6), 1], [...sn.pt(.66, 0), 1], [...sn.pt(.74, -.5), 1], [...sn.pt(1, -.6), 1]], '#261612'); } for (const q of runs) if (q[0] === 1) flow(sn, ...q.slice(1)); }); });
    const a = Math.atan2(tip[1] - ankle[1], tip[0] - ankle[0]), l = Math.hypot(tip[0] - ankle[0], tip[1] - ankle[1]), q = (x, y) => [ankle[0] + Math.cos(a) * x - Math.sin(a) * y * sd, ankle[1] + Math.sin(a) * x + Math.cos(a) * y * sd], k = r * .3;
    const claw = broken ? spr(() => part([[...q(-4, -3), 1], q(3, 0), q(-4, 4)], [c[0]], { facet: 0, w: 0, cast: 0 })) : spr(() => { const h = [q(-k, -k * .8), q(l * .3, -k * 1.5), q(l * .72, -k * .9), [...q(l, k * .6), 1], q(l * .62, k * .5), q(l * .25, k * .8), q(-k, k)]; body([h], w * 2, far ? c[2] : T.tooth[1], g => { f(g, [[...q(-k * 2, -k * 3), 1], [...q(l * .34, -k * 3), 1], [...q(l * .2, 0), 1], [...q(l * .36, k * 3), 1], [...q(-k * 2, k * 3), 1]], c[2]); if (!far) cut([q(l * .3, -k * .7), q(l * .6, -k * .5), q(l * .9, k * .2)], k * .7, T.tooth[3]); }); });
    return { j: [hip, knee, ankle], s: [upper, lower, claw], broken };
}
const EMB = ['#6b3517', '#c2681f'];
// An upper arm whose elbow runs out into a spur: one skin, no line between them, bone only towards the point.
function spurred(pts, tones, o, a, r) {
    return spr(() => { const t = tube(pts), n = 14, all = outline(t, n), [x, y] = pts[pts.length - 1], q = (l, v) => [x + Math.cos(a) * l - Math.sin(a) * v, y + Math.sin(a) * l + Math.cos(a) * v], g = ctx();
        const shape = [...all.slice(0, n + 3), q(r * .62, -r * .62), q(r * 1.2, -r * .62), q(r * 1.9, -r * .86), [...q(r * 3.0, -r * 1.5), 1], q(r * 2.1, -r * .44), q(r * 1.35, r * .2), q(r * .9, r * .95), ...all.slice(n + 4 + Math.round(n * .42))];
        part(shape, tones, { w: 11, ...o, facet: 0, soft: .22, th: [.06, .34, .6, .93], lift: -.02 }, () => { const u = litOf(t); cut([t.pt(.2, u * .5), t.pt(.5, u * .55), t.pt(.86, u * .5)], r * .5, tones[4]); cut([t.pt(.3, u * .1), t.pt(.5, u * .16), t.pt(.7, u * .1)], r * .2, tones[4]);
            f(g, [q(r * .35, r * 1.9), q(r * .5, r * .9), q(r * 1.1, 0), q(r * 1.9, -r * .62), [...q(r * 3.0, -r * 1.5), 1], [...q(r * 2.8, r), 1], [...q(r, r * 2.4), 1]], tones[1]); cut([q(r * .1, -r * .3), q(r * .8, -r * .4), q(r * 1.7, -r * .74)], r * .3, tones[4]);
            f(g, [[...q(r * 1.5, -r * 1.4), 1], [...q(r * 1.75, -r * .7), 1], [...q(r * 1.5, -r * .45), 1], [...q(r * 1.85, 0), 1], [...q(r * 3.4, -r * .8), 1], [...q(r * 3.4, -r * 2.4), 1]], P.shell_edge); f(g, [[...q(r * 1.8, -r * 1.6), 1], [...q(r * 2.1, -r * .84), 1], [...q(r * 3, -r * 1.46), 1], [...q(r * 2.9, -r * 2.4), 1]], P.porcelain); }); });
}
module.exports = { outline, leg, use, round, dead, spurred };
