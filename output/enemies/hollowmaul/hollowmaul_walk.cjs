const R = require('./rig.cjs'), { creature, C, REST, unit, BOX } = require('./hollowmaul_rig.cjs'), { gait, track, T, lerp, kick, puff } = R, { sin, cos, PI, abs, max } = Math;
// 30 frames hold one step of the thick maul and three of the thin legs.
const SPEED = 160, STEP = SPEED / 20 / unit, CY = 30, DOWN = 11, P = STEP * CY;
function maulStep(f) {
    const g = ((f % CY) + CY) % CY, st = STEP * DOWN, a = -st * .47; if (g <= DOWN) { const u = g / DOWN; return { x: a + g * STEP, y: 0, r: lerp(.17, -.19, u), down: true }; }
    // dragged behind first, its edge still scraping, then heaved over in one go and dropped
    const u = (g - DOWN) / (CY - DOWN), x0 = a + st, x = track([[0, x0], [.14, x0 + 60], [.34, x0 + 40, 'io'], [.82, a - 46, 'io'], [1, a, 'io']], u), y = track([[0, 0], [.1, 0], [.3, -26], [.66, -108], [.8, -92], [1, 0, 'in']], u), r = track([[0, -.19], [.3, -.34], [.62, .04], [.85, .24], [1, .17]], u); return { x, y, r, down: false };
}
function walk(f) {
    const w = f / CY * T, g = ((f % CY) + CY) % CY, maul = maulStep(f), leg = (o, duty = .55) => gait(f / 10 + o, duty, P / 3, 62);
    const r1 = leg(0), r2 = leg(.52), f1 = leg(.28), f2 = leg(.77); f1.x += 30; r2.x += -20; r1.x += 20; maul.y += abs(sin(maul.r)) * -14;
    const thud = a => a * (kick(g, 0, 1, 3.2) * cos(g * .9)) * (g < 24 ? 1 : 0);
    // it climbs over its crutch and falls off it
    const body = { x: 16 * sin(w - 2.2), y: -6 - 26 * sin(w * 1 - .1) + 9 * sin(3 * w + .6) + thud(26), r: .052 * sin(w + .35) + .008 * sin(3 * w) - thud(.018) };
    const q = a => sin(w - a), head = { r: -.05 * q(.9) + .012 * sin(3 * w) + thud(.03), y: 9 * q(1.4) + thud(10), x: 7 * q(.3) };
    const limb = { a3: REST.a3 + .06 * q(.9) + body.r, a2: REST.a2 + .10 * q(1.5) + body.r, a1: REST.a1 + .10 * q(2.1) - thud(.02) + body.r, am: REST.am - .05 + .22 * q(2.9) + thud(.03), s: 1 };
    return { body, head, limb, feet: { maul, r1, r2, f1, f2 }, tail: [.03 * q(1.4), .05 * q(2), .07 * q(2.6)], ribs: [.05 * q(.8), .045 * q(1.3), .04 * q(1.8), .035 * q(2.3)], glow: { x: 12 * q(1.2), y: 10 * q(2) + thud(12), s: .97 + .05 * sin(w - .5), hot: .5 + .5 * sin(w - .5) }, arm: .16 * sin(3 * w) + .06 * q(1), arm2: .2 * sin(3 * w - 1), feel: (c, i) => .07 * q(1.2 + i * .5) + .03 * sin(3 * w - i * .7), needle: .07 * q(1.8) + .03 * sin(3 * w) };
}
module.exports = { walk };
if (require.main === module) (async () => {
    await R.load(); const Z = 1.75, N = 60, W = 776, H = 588, px = 14, cx = 284 * Z, gy = 318 * Z, floor = R.floorLoop(N * px / Z, H, R.seam(N * px / Z, H / Z, 560), 560, Z), span = floor.width; if (span !== N * px) throw Error('floor ' + span);
    const dust = []; for (let c = -1; c < 3; c++) { for (let i = 0; i < 7; i++) { const a = R.K.hash(i, 1, 9); dust.push({ t: c * CY, x: (632 - STEP * DOWN * .47 - C[0]) * unit + (i - 3) * 15, y: (a - .5) * 10, vx: (i - 3) * 1.1, r: 7 + 6 * R.K.hash(i, 2, 9), life: 10 + i % 3, k: i }); } for (let i = 0; i < 4; i++) dust.push({ t: c * CY + 12 + i * 2, x: (632 + STEP * DOWN * .53 - C[0]) * unit + 10 - i * 2, y: 1, vx: -.4, r: 6 + i % 2 * 2, life: 8, k: i }); }
    R.film('hollowmaul_walk', N, W, H, (G, f) => {
        const s = f * px; for (let x = s % span - span; x < W; x += span) G.drawImage(floor, x, 0);
        const p = walk(f), m = p.feet.maul; R.shade(G, cx + 14 * Z, gy - 3, 118 * Z, 15 * Z); R.shade(G, cx + (632 + m.x - C[0]) * unit * Z, gy - 2, (40 + m.y * .06) * Z, 8 * Z, .3);
        const puffs = front => dust.forEach(d => { for (const ff of [f, f + N, f - N]) { const a = ff - d.t; if (a >= 0 && a < d.life && (d.k % 2 > 0) === front && d.t >= 0 && d.t < N) puff(G, cx + (d.x + 8 * a + d.vx * a) * Z, gy + (d.y - a * .7) * Z, d.r * Z, (a + .5) / (d.life + .5), d.k); } });
        puffs(false); R.stamp(G, () => creature(p), BOX, ...C, cx, gy, unit * Z); puffs(true); R.player(G, 44 * Z, gy + 12 * Z, Z, { face: -1, walk: f / 6, stride: SPEED / 20 * 6 });
    }, { colors: 54 });
    let worst = 0, few = 9; for (let f = 0; f < N; f++) { const a = walk(f).feet, b = walk(f + 1).feet; let n = 0; for (const k in a) { if (a[k].down) n++; if (a[k].down && b[k].down) worst = max(worst, abs(b[k].x - a[k].x - px / Z / unit) * unit * Z); } few = Math.min(few, n); }
    const d = o => JSON.stringify(o, (k, v) => typeof v === 'number' ? +v.toFixed(6) + 0 : v); console.log('worst slide px', worst.toFixed(4), 'fewest feet down', few, 'loop closes', d({ ...walk(0), feel: 0 }) === d({ ...walk(N), feel: 0 })); 0;
})();
