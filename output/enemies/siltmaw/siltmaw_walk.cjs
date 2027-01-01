// A heavy digger: the two shovels take turns every six frames and drag the body, the hind legs follow in one long wave.
const { R, creature, C, BOX, unit } = require('./siltmaw_rig.cjs'), { gait, T, track } = R, { sin, cos, PI, abs, max } = Math;
const SPEED = 230, STEP = SPEED / 20 / unit;
const wave = (f, n, a) => sin(f / 48 * n * T + a);
function walk(f) {
    const g = ((f % 48) + 48) % 48, w = f / 12 * T, feet = { na: gait(f / 12, 4.2 / 12, STEP * 12, 84, .68), fa: gait(f / 12 + .5, 4.2 / 12, STEP * 12, 76, .68), n2: gait(f / 12 + .16, 5 / 12, STEP * 12, 66, .5), n1: gait(f / 12 + .32, 5 / 12, STEP * 12, 66, .5), f2: gait(f / 12 + .66, 5 / 12, STEP * 12, 56, .5), f3: gait(f / 12 + .82, 5 / 12, STEP * 12, 56, .5) };
    for (const k of ['na', 'fa']) { const q = feet[k]; q.r = q.down ? .05 * (q.u > .8 ? (q.u - .8) * 4 : 0) : track([[0, .04], [.25, -.34], [.6, .1], [.85, .26], [1, 0]], q.u); q.y *= 1.0; }
    for (const k of ['n1', 'n2', 'f2', 'f3']) if (!feet[k].down) feet[k].y *= .9;
    // it comes down on a shovel, sinks into it, then is heaved over it
    const body = { x: 12 * sin(2 * w + .4), y: 10 * sin(2 * w - .5) + 4 * sin(w), r: .022 * sin(w - .4) + .014 * sin(2 * w + .9) };
    const head = { r: .03 * sin(w - 1.3) - .02 * sin(2 * w - .1), y: 7 * sin(2 * w - 1.2) };
    // every hook has a time of its own; now and then one of them bites at nothing
    const snap = (at, k) => track([[at - 5, 0], [at, k * .8], [at + 2, -k, 'in'], [at + 4, -k * .7], [at + 9, 0]], g);
    const hooks = { h4: [.05 * wave(f, 2, .3) + .03 * wave(f, 4, 0) + snap(14, .12), .05 * wave(f, 2, -.4), .06 * wave(f, 2, -1)], h5: [.05 * wave(f, 3, 2) + .02 * wave(f, 8, 1), .04 * wave(f, 3, 1.2), .05 * wave(f, 3, .5)], h3: [-.05 * wave(f, 2, 1.9) - .025 * wave(f, 4, 1) - snap(37, .13), -.05 * wave(f, 2, 1.1), -.06 * wave(f, 2, .4)], h6: [-.045 * wave(f, 3, 3.4) - .02 * wave(f, 4, 2), -.04 * wave(f, 3, 2.6), -.05 * wave(f, 3, 1.9)], h1: [.07 * wave(f, 3, 4) + snap(28, .12), .05 * wave(f, 3, 3.2), .05 * wave(f, 3, 2.5)], h2: [-.07 * wave(f, 2, 5), -.05 * wave(f, 2, 4.2), -.05 * wave(f, 2, 3.5)] };
    const lid = at => track([[at - 2, 0], [at, 1], [at + 1, 1], [at + 3, 0]], g), blink = { h4: max(lid(5), lid(31)), h5: max(lid(10), lid(36)), h3: max(lid(15), lid(41)), h6: max(lid(12), lid(38)) };
    return { body, head, hooks, blink, feet, look: 3 * wave(f, 1, 0), plates: [.014 * sin(2 * w - 2.2), .01 * sin(2 * w - 1.6), .006 * sin(2 * w - 1)], pad: .07 * sin(w + .6), tail: .06 * sin(2 * w - 2.6) };
}
module.exports = { walk, SPEED, STEP };
if (require.main === module) (async () => {
    await R.load(); const px = 28, Z = px / (SPEED / 20), N = 48, W = 1040, H = 506, cx = 288 * Z, gy = 164 * Z;
    const floor = R.floorLoop(N * px / Z, H, R.seam(N * px / Z, H / Z, 560), 560, Z), span = floor.width; if (span !== N * px) throw Error('floor ' + span);
    const puffs = []; for (let n = -3; n < 8; n++) for (const [k, off] of [['na', 0], ['fa', 6]]) puffs.push({ t: n * 12 + off, x: (k === 'na' ? 790 : 680) - 214, far: k === 'fa', n: n + 4 });
    R.film('siltmaw_walk', N, W, H, (G, f) => {
        const s = f * px; for (let x = s % span - span; x < W; x += span) G.drawImage(floor, x, 0);
        const p = walk(f); R.shade(G, cx + 6, gy - 4, 100 * Z, 15 * Z);
        // sand thrown up where a shovel goes in; stays on the floor and runs back with it
        const dust = far => puffs.forEach((d, i) => { const a = f - d.t; if (a < 0 || a > 9 || d.far !== far) return; for (let j = 0; j < 3; j++) { const n = (i % 2) * 5 + j; R.puff(G, cx + (d.x - 800) * unit * Z + a * px + (j - 1) * 20 + a * (j - 1) * 2.4, gy + (far ? -10 : 5) - a * (1 + j % 2) + (j % 2) * 7, [8, 14, 10][(j + i) % 3] * (far ? .8 : 1), (a + .6) / 9.6, n); } });
        dust(true); R.stamp(G, () => creature(p), BOX, ...C, cx, gy, unit * Z); dust(false);
        R.player(G, 52 * Z, gy + 12 * Z, Z, { face: -1, walk: f / 6, stride: SPEED / 20 * 6 });
    }, { loss: +process.env.LOSS || 15, hold: +process.env.HOLD || 15, colors: 160 });
    let worst = 0, least = 9; for (let f = 0; f < N; f++) { const a = walk(f).feet, b = walk(f + 1).feet; let n = 0; for (const k in a) { if (a[k].down) n++; if (a[k].down && b[k].down) worst = max(worst, abs(b[k].x - a[k].x - STEP) * unit, abs(b[k].y - a[k].y) * unit); } least = Math.min(least, n); }
    const d = o => JSON.stringify(o, (k, v) => typeof v === 'number' ? +v.toFixed(6) + 0 : v); console.log('worst slide, world units', worst.toFixed(5), 'fewest feet down', least, 'loop closes', d(walk(0)) === d(walk(N))); console.log(JSON.stringify(R.stats.stretch));
})();
