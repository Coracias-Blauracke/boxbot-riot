const R = require('./rig.cjs'), { creature, C, unit, BOX } = require('./rampback_rig.cjs'), { gait, track, T } = R, { KEEP } = require('./rampback_rig.cjs'), { sin, cos, PI, abs, max } = Math, q = sin;
const SPEED = 240, CY = 6, STEP = SPEED / 20 / unit, P = STEP * CY, N = 48;
function walk(f) {
    const w = f / CY * T, s = f / 16 * T, l = f / N * T, g = ((f % N) + N) % N, leg = (o, d, h) => { const a = gait(f / CY + o, d, P, h); a.x += 0; return a; };
    const feet = { n1: leg(0, .42, 44), h: leg(0, .42, 62), f2: leg(0, .42, 40), n2: leg(.5, .42, 44), f1: leg(.5, .42, 40), f3: leg(.5, .42, 54) }; feet.f3.x += 44;
    // three and three; the hind pair pushes the body on, and it slinks
    const body = { x: 9 * q(w + .6), y: -6 - 8 * q(2 * w - .6) - 6 * q(s), r: .010 * q(2 * w + .9) + .012 * q(s - .6), sx: 1 + .012 * q(w + 1), sy: 1 - .014 * q(w + 1) };
    const late = (a, k) => q(w - a) * k * .5 + q(s - a * .6) * k * .9;
    return { claw: .02 * q(w - 2.4) + .03 * q(s - 1.6), gape: .03 + .03 * q(s - .4), feel: [.10 * q(s - .8) + .05 * q(w - 1), .10 * q(s - 1.5) + .05 * q(w - 1.6)], palp: .08 * q(w - .5), body, feet, head: { r: -.014 * q(w + .4) - .02 * q(s - .9) + .02 * q(l * 2), x: 5 * q(w + 1.4), y: 5 * q(w - .2) }, tail: [late(1.1, .030), late(1.9, .042), late(2.7, .055), late(3.4, .06)],
        ball: { in: 1, a: .05 * q(w - 1.9) + .07 * q(s - 1.2), x: 4 * q(w - 1.6) + 5 * q(s - 1), y: 6 * cos(w - 1.3) }, look: [track([[0, 0], [10, 0], [13, -14], [24, -14], [27, 6], [38, 6], [41, 0], [48, 0]], g), track([[0, 0], [11, 0], [14, -10], [22, -10], [26, 12], [36, 12], [40, 0], [48, 0]], g)], lid: track([[0, 0], [11, 7], [24, 7], [28, 0], [31, 26, 'out'], [34, 0], [48, 0]], g) };
}
module.exports = { walk };
if (require.main === module) (async () => {
    await R.load(); const Z = 2.25, px = 27, W = 884, H = 500, cx = 262 * Z, gy = 204 * Z, floor = R.floorLoop(N * px / Z, H, R.seam(N * px / Z, H / Z, 560), 560, Z), span = floor.width; if (span !== N * px) throw Error('floor ' + span);
    R.film('rampback_walk', N, W, H, (G, f) => { const s = f * px; for (let x = s % span - span; x < W; x += span) G.drawImage(floor, x, 0);
        const p = walk(f); R.shade(G, cx + 2 * Z, gy - 2, 92 * Z, 11 * Z);
        // what the quick feet kick up
        for (let i = 0; i < 16; i++) { const t0 = i * 3 + 2, a = ((f - t0) % N + N) % N; if (a < 7) R.puff(G, cx + ((i & 1 ? 100 : 108) + 12 * a) * Z, gy + (2 - a * .8) * Z, (4 + 3 * R.K.hash(i, 1, 4)) * Z, (a + .5) / 7.5, i); }
        R.stamp(G, () => creature(p), BOX, ...C, cx, gy, unit * Z); R.player(G, 60 * Z, gy + 10 * Z, Z, { face: -1, walk: f / 6, stride: SPEED / 20 * 6 }); }, { sheet: [6, 300], colors: 84, KEEP });
    let worst = 0, few = 9; for (let f = 0; f < N; f++) { const a = walk(f).feet, b = walk(f + 1).feet; let n = 0; for (const k in a) { if (a[k].down) n++; if (a[k].down && b[k].down) worst = max(worst, abs(b[k].x - a[k].x - px / Z / unit) * unit * Z); } few = Math.min(few, n); } const d = o => JSON.stringify(o, (k, v) => typeof v === 'number' ? +v.toFixed(6) + 0 : v); console.log('slide px', worst.toFixed(4), 'fewest down', few, 'closes', d(walk(0)) === d(walk(N)));
})();
