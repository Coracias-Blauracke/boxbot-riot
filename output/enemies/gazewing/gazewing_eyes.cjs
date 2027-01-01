const R = require('./rig.cjs'), { creature, loose, C, unit, BOX, EYES, KEEP } = require('./gazewing_rig.cjs'), { track, ring, kick, T, clamp, lerp, puff, shard } = R, { sin, cos, PI, abs, max, min, hypot, atan2 } = Math, q = sin;
const Z = 1.8, W = 1016, H = 792, N = 112, X = 424, gy = 234, TURN = 10, SWELL = 13, OFF = 33, FIX = OFF - 10, SPEED = 15, MOST = 75 / 20 * PI / 180;
const P0 = { x: 72, y: 300 }, RUN = OFF + 2;
// The player waits, runs under and past them, looks back, and walks home.
const WAY = [[RUN, P0.x, P0.y], [RUN + 5, 128, 342], [RUN + 11, 214, 390], [RUN + 18, 328, 406], [RUN + 23, 398, 400], [RUN + 42, 398, 400], [N - 4, P0.x, P0.y]];
function man(f) { let i = 0; if (f <= WAY[0][0]) return { x: P0.x, y: P0.y, d: 0, v: 0 }; let d = 0; for (i = 1; i < WAY.length; i++) { const [a, x0, y0] = WAY[i - 1], [b, x1, y1] = WAY[i], L = hypot(x1 - x0, y1 - y0); if (f <= b) { const t = (f - a) / (b - a); return { x: lerp(x0, x1, t), y: lerp(y0, y1, t), d: d + L * t, v: L / (b - a), dx: x1 - x0 }; } d += L; } return { x: P0.x, y: P0.y, d, v: 0 }; }
const start = k => { const [x, y] = EYES[k]; return [X + (x - C[0]) * unit, gy + (y - C[1]) * unit]; };
const FLY = [0, 1].map(k => { const at = start(k), m = man(FIX), out = []; let [x, y] = at, a = atan2(m.y - 28 - y, m.x - x) + (k ? -.04 : .26), t0 = OFF + k * 2; for (let f = 0; f < N; f++) { if (f > t0) { const u = f - t0, v = SPEED, p = man(f); if (u > 2) { let d = atan2(p.y - 28 - y + (k ? 10 : -10), p.x - x + (k ? -6 : -84)) - a; while (d > PI) d -= 2 * PI; while (d < -PI) d += 2 * PI; a += clamp(d, -MOST, MOST); } x += cos(a) * v; y += sin(a) * v; } out[f] = { x, y, a, t: f - t0 }; } return out; });
function pose(f) {
    const l = f / N * T, k = a => track(a, f), sh = f > SWELL && f < OFF ? q(f * 2.4) * clamp((f - SWELL) / 12) : 0, tr = a => .005 * q(l * 37 + a) + .003 * q(l * 47 + a * 2), sw = [0, 1].map(i => k([[SWELL + i, 0], [SWELL + 8 + i, .55], [SWELL + 11 + i, .48], [OFF - 5, .9], [OFF - 3, .82], [OFF, 1]]) + .03 * sh);
    const wob = (at, s, per, life) => ring(f, at, s, per, life), p = { feet: { n1: {}, n2: {}, n3: {}, f1: {}, f2: {}, f3: {} } };
    p.body = { x: k([[TURN, 0], [OFF - 2, -22], [OFF, 20, 'in'], [OFF + 2, 74, 'out'], [OFF + 10, 10], [OFF + 18, 0]]) + 2 * sh, y: 6 * q(3 * l) + k([[TURN, 0], [OFF - 2, 34], [OFF, 10, 'in'], [OFF + 3, 56, 'out'], [OFF + 10, 14], [OFF + 24, 0]]), r: .006 * q(3 * l - .6) + k([[TURN, 0], [OFF - 2, -.035], [OFF + 2, .085, 'in'], [OFF + 9, -.02], [OFF + 17, .01], [OFF + 25, 0]]) };
    // the wings lean into it and are thrown back, the lower one a little later
    p.wing = { fore: .028 * q(2 * l - 1) + tr(1) + .008 * sh + k([[TURN, 0], [OFF - 2, -.10], [OFF, .02, 'in'], [OFF + 2, .25, 'out'], [OFF + 6, .06], [OFF + 10, .13], [OFF + 17, .04], [OFF + 30, 0]]) + wob(OFF + 3, .04, 5, 6), hind: .03 * q(2 * l - 1.7) + tr(3) + .008 * sh + k([[TURN, 0], [OFF, -.08], [OFF + 2, .0, 'in'], [OFF + 4, .20, 'out'], [OFF + 9, .03], [OFF + 14, .09], [OFF + 22, .02], [OFF + 34, 0]]) + wob(OFF + 5, .045, 5, 6), far: .03 * q(2 * l - 2) + tr(5) + k([[TURN, 0], [OFF - 1, -.08], [OFF + 3, .22, 'in'], [OFF + 9, .04], [OFF + 14, .09], [OFF + 26, 0]]) };
    const aim = i => { const m = man(min(f, FIX)), [x, y] = start(i), a = atan2(m.y - 28 - y, m.x - x), g = k([[7, 0], [TURN, 1, 'out'], [OFF, 1]]); return [cos(a) * .17 * g, sin(a) * .20 * g]; };
    const open = i => f < 9 ? track([[0, 1], [2 + i * 2, 1], [6 + i * 2, 0, 'out'], [9, 0]], f) : 0;
    p.eyes = [0, 1].map(i => { const t = f - OFF - i * 2; if (t >= 0) { const g = track([[20 + i * 5, 0], [44 + i * 3, .55], [50 + i * 3, .52], [N - OFF - 8 - i * 2, 1]], t); return { gone: 1, grow: max(0, g), lid: track([[38 + i * 4, 0], [62 + i * 2, 1]], t) }; } return { look: aim(i), swell: max(0, sw[i]), blink: open(i), tilt: .04 * sh }; });
    p.head = { r: .05 * q(3 * l) + k([[TURN, 0], [OFF - 2, -.10], [OFF + 2, .16, 'in'], [OFF + 9, -.06], [OFF + 16, .04], [OFF + 24, 0]]), x: k([[TURN, 0], [OFF - 2, 14], [OFF + 2, -10, 'in'], [OFF + 12, 0]]), y: 6 * q(3 * l - .5) }; p.needle = .06 * q(3 * l - 1) + wob(OFF + 1, .22, 7, 6); p.hood = .03 * q(3 * l) + k([[TURN, 0], [OFF, .06], [OFF + 6, -.02], [OFF + 14, 0]]);
    p.sting = 6 * q(3 * l - 1) + k([[0, 6], [TURN, 6], [OFF - 3, -26], [OFF + 2, 66, 'in'], [OFF + 7, 40], [OFF + 14, 52], [OFF + 26, 6]]); p.gape = .04 * q(3 * l) + k([[0, .05], [TURN, .05], [OFF - 3, -.02], [OFF + 2, .34, 'in'], [OFF + 14, .2], [OFF + 26, .05]]);
    p.comb = [0, 1].map(i => .09 * q(5 * l - i) + k([[TURN, 0], [OFF - 2, .22], [OFF + 2 + i, -.34, 'in'], [OFF + 8 + i, .12], [OFF + 15 + i, 0]])); p.abd = [0, 1, 2].map(i => (i ? .01 : .025) * q(3 * l - 1 - i * .3) + (i ? .4 : 1) * k([[TURN, 0], [OFF - 2, -.05], [OFF + 2 + i, .10, 'in'], [OFF + 8 + i, -.05], [OFF + 15 + i, .02], [OFF + 22 + i, 0]]));
    const st = (n, list) => { for (const [a, e, from, to, h] of list) if (f >= a) { const t = clamp((f - a) / (e - a)); p.feet[n].x = lerp(from, to, R.ease.io(t)); p.feet[n].y = -h * q(PI * t); } };
    st('n1', [[12, 18, 0, -46, 54], [OFF + 14, OFF + 21, -46, 0, 60]]); st('n3', [[15, 21, 0, 30, 46], [OFF + 1, OFF + 4, 30, 42, 30], [OFF + 18, OFF + 26, 42, 0, 50]]); st('f2', [[OFF + 2, OFF + 5, 0, 60, 30], [OFF + 22, OFF + 29, 60, 0, 40]]); st('n2', [[OFF + 26, OFF + 32, 0, -24, 40], [OFF + 46, OFF + 52, -24, 0, 40]]);
    st('f3', [[OFF + 3, OFF + 6, 0, 54, 30], [OFF + 30, OFF + 37, 54, 0, 40]]);
    return p;
}
module.exports = { pose, N };
if (require.main === module) (async () => {
    await R.load(); const PAD = 8, floor = R.floorPatch(W + 2 * PAD, H + 2 * PAD, 668, 868, Z), rnd = (i, k) => R.K.hash(i, k, 19), bits = [];
    for (const k of [0, 1]) { const [x, y] = start(k); for (let i = 0; i < 9; i++) { const u = PI + (rnd(i, k) - .5) * 3; bits.push({ t: OFF + k * 2, x: x + cos(u) * 10, y: y + sin(u) * 10, vx: cos(u) * (2 + 4 * rnd(i, k + 2)), vy: sin(u) * 4 - 3, r: 1.8 + 2.2 * rnd(i, k + 4), life: 15 + i % 5, i }); } }
    if (process.env.PART === '0') console.log('out of sight at', FLY.map(e => e.findIndex(p => p.t > 0 && (p.x < -50 || p.x > W / Z + 50 || p.y < -50 || p.y > H / Z + 50))), 'closest', FLY.map(e => min(...e.map((p, f) => p.t > 0 ? hypot(p.x - man(f).x, p.y - man(f).y + 28) : 1e9)).toFixed(0)));
    await R.film('gazewing_eyes', N, W, H, (G, f) => {
        const sh = kick(f, OFF, 3, 1.5); G.translate(Math.round(sh * cos((f - OFF) * 2.4)), 0); G.drawImage(floor, -PAD, -PAD); const p = pose(f), m = man(f);
        const flying = FLY.map((e, k) => ({ ...e[f], k })).filter(e => e.t >= 0), low = e => e.y + 30 + 62 * (1 - clamp(e.t / 14));
        R.shade(G, (X - 6) * Z, (gy - 2) * Z, 78 * Z, 10 * Z); for (const e of flying) R.shade(G, e.x * Z, low(e) * Z, 15 * Z, 5 * Z, .3);
        R.stamp(G, () => creature(p), BOX, ...C, X * Z, gy * Z, unit * Z);
        for (const b of bits) { const a = f - b.t; if (a >= 0 && a < b.life) { const x = (b.x + b.vx * min(a, 10)) * Z, y = min(gy + 4 + b.i % 4 * 4, b.y + b.vy * a + .55 * a * a) * Z, r = b.r * Z, c = ['#BD8567', '#978a76', '#7A4A38'][b.i % 3], pts = [0, 1, 2, 3, 4].map(j => [x + cos(a * .4 + j * 1.256) * r * (.7 + .4 * rnd(j, b.i)), y + sin(a * .4 + j * 1.256) * r * (.7 + .4 * rnd(j, b.i)), 1]), q0 = R.K.path(pts); G.fillStyle = c; G.fill(q0); G.strokeStyle = '#211b17'; G.lineWidth = 2; G.stroke(q0); } }
        const walkPh = m.v > 0 ? m.d / 60 : null, pl = () => R.player(G, m.x * Z, m.y * Z, Z, { face: m.v > 0 ? (m.dx > 0 ? 1 : -1) : f < RUN ? 1 : f > N - 4 ? 1 : -1, walk: walkPh, stride: 60 });
        const ey = e => { const r0 = 0, dir = atan2(-sin(e.a), -cos(e.a)), s = e.k ? .84 : 1, o = { s, pull: .5 + .5 * clamp(e.t / 4) + .25 * max(0, 1 - abs(e.t - 4) / 4), sway: i => .16 * q(f * .9 + i * 2.1 + e.k) * (i === 2 ? .6 : 1), lid: .05 * q(f * .5 + e.k), ly: -24 * max(0, 1 - e.t / 7) }; R.stamp(G, () => loose(700, 700, dir, o), [0, 0, 1400, 1400], 700, 700, e.x * Z, (e.y + 1.6 * q(f * .55 + e.k * 2)) * Z, unit * Z); };
        const back = flying.filter(e => low(e) < m.y), fr = flying.filter(e => low(e) >= m.y); back.forEach(ey); pl(); fr.forEach(ey);
    }, { sheet: [5, 380], colors: 120, KEEP });
})();
