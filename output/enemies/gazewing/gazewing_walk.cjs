const R = require('./rig.cjs'), { creature, C, unit, BOX, KEEP } = require('./gazewing_rig.cjs'), { track, T } = R, { sin, cos, PI, abs, max } = Math, q = sin;
const Z0 = 7 / 3, PX = 10, SPEED = PX * 20 / Z0, CY = 10, N = 70, STEP = SPEED / 20 / unit, P = STEP * CY, DUTY = .54;
// A careful foot: lifted high, held out over its place, feels, and only then set down.
function step(ph, lift) { ph = ((ph % 1) + 1) % 1; const st = P * DUTY; if (ph < DUTY) return { x: -st / 2 + ph * P, y: 0, down: true }; const u = (ph - DUTY) / (1 - DUTY); return { x: track([[0, st / 2], [.12, st / 2 + 6], [.66, -st / 2 - 10], [1, -st / 2]], u), y: -track([[0, 0], [.35, lift], [.7, lift * .62], [.82, lift * .5], [1, 0, 'in']], u), down: false }; }
function walk(f) {
    const w = f / CY * T, l = f / N * T, g = (((f % N) + N) % N) * 60 / N, feet = { n1: step(f / CY + .02, 56), n3: step(f / CY, 36), f2: step(f / CY - .02, 50), n2: step(f / CY + .5, 52), f1: step(f / CY + .52, 56), f3: step(f / CY + .48, 50) };
    feet.f1.x -= 35; feet.f2.x -= 33; feet.f3.x -= 42;
    const body = { x: 7 * q(w), y: 22 + 8 * q(w * 2 + .4) + 7 * q(l * 2), r: .012 * q(w - .6) + .01 * q(l * 2 + 1) }, tr = a => .006 * q(l * 21 + a) + .004 * q(l * 27 + a * 2);
    const look = (list) => { const x = track(list.map(([t, a]) => [t, a]), g), y = track(list.map(([t, , b]) => [t, b]), g); return [x, y]; };
    const blink = (...at) => at.reduce((m, t) => max(m, track([[t, 0], [t + 2, 1, 'in'], [t + 3, 1], [t + 6, 0, 'out']], g)), 0);
    return { body, feet, wing: { far: .052 * q(l * 2 - 2.2) + .012 * q(w - 1.7) + tr(1), hind: .056 * q(l * 2 - 2.0) + .016 * q(w - 2.0) + tr(2.4), fore: .046 * q(l * 2 - 1.3) + .013 * q(w - 1.4) + tr(4) },
        eyes: [{ look: look([[0, 0, 0], [6, 0, 0], [8, -.16, .12], [20, -.17, .13], [22, .2, -.02], [33, .2, .02], [35, -.1, .2], [50, -.1, .18], [53, 0, 0], [60, 0, 0]]), blink: blink(21, 51), tilt: .05 * q(l + 1) }, { look: look([[0, .1, 0], [13, .1, 0], [15, .24, .12], [27, .24, .1], [29, -.14, .16], [41, -.16, .14], [44, .02, -.02], [56, .02, 0], [60, .1, 0]]), blink: blink(10, 40, 46), tilt: -.05 * q(l * 2) }],
        // the head goes before the rest and taps about for the floor
        head: { r: .07 * q(l * 2 + .4) + .05 * q(l * 3 + 1) + .02 * q(w), x: 10 * q(l * 2 + .9), y: 9 * q(l * 3) }, needle: .06 * q(l * 3 - .8), sting: 10 + 12 * q(l * 3 - 1) + 6 * q(l * 5), gape: .05 + .06 * q(l * 3 - .4), comb: [.10 * q(l * 4), .10 * q(l * 4 - .9)], abd: [.03 * q(l * 2 - 1.2), .012 * q(l * 2 - 1.5), .012 * q(l * 2 - 1.8)] };
}
module.exports = { walk };
if (require.main === module) (async () => {
    await R.load(); const Z = 7 / 3, px = PX, W = 752, H = 590, cx = 196 * Z, gy = 236 * Z, floor = R.floorLoop(N * px / Z, H, R.seam(N * px / Z, H / Z, 560), 560, Z), span = floor.width; if (span !== N * px) throw Error('floor ' + span);
    R.film('gazewing_walk', N, W, H, (G, f) => { const s = f * px; for (let x = s % span - span; x < W; x += span) G.drawImage(floor, x, 0);
        const p = walk(f); R.shade(G, cx - 6 * Z, gy - 2, 76 * Z, 10 * Z); R.stamp(G, () => creature(p), BOX, ...C, cx, gy, unit * Z); R.player(G, 40 * Z, gy + 8 * Z, Z, { face: -1, walk: f / 10, stride: SPEED / 20 * 10 }); }, { sheet: [6, 300], colors: 48, KEEP });
    let worst = 0, few = 9; for (let f = 0; f < N; f++) { const a = walk(f).feet, b = walk(f + 1).feet; let n = 0; for (const k in a) { if (a[k].down) n++; if (a[k].down && b[k].down) worst = max(worst, abs(b[k].x - a[k].x - px / Z / unit) * unit * Z); } few = Math.min(few, n); } const d = o => JSON.stringify(o, (k, v) => typeof v === 'number' ? +v.toFixed(6) + 0 : v); console.log('slide px', worst.toFixed(4), 'fewest down', few, 'closes', d(walk(0)) === d(walk(N)));
})();
