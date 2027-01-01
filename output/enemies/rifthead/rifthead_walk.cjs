const R = require('./rig.cjs'), { creature, C, unit, BOX, KEEP, LEG, LOG } = require('./rifthead_rig.cjs'), { gait, track, T } = R, { sin, cos, PI, abs, max } = Math;
// 24 frames hold one step of the locust leg, two of the thick one and three of the small ones.
const SPEED = 210, STEP = SPEED / 20 / unit, P = STEP * 24;
function walk(f, loop = 48) {
    const w = f / 24 * T, l = f / loop * T;
    const loc = gait(f / 24, 8 / 24, P, 130, .5), fore = gait(f / 12 + .30, 1 / 3, P / 2, 30, .5), sm = gait(f / 8 + .1, .375, P / 3, 44), f1 = gait(f / 8 + .80, .3, P / 3, 40), f2 = gait(f / 8 + .46, .375, P / 3, 44);
    loc.x += 90; fore.x -= 50; loc.r = loc.down ? 0 : -.55 * sin(PI * loc.u) ; fore.r = fore.down ? 0 : .22 * sin(PI * fore.u);
    // the big leg throws the body up as it leaves; the thick one stops it
    const body = { x: 14 * sin(w - 1.1), y: 6 - 20 * sin(w - 1.5) - 9 * cos(2 * w + 1.2), r: .032 * sin(w + .1) + .012 * sin(2 * w + .6) };
    const head = { r: .035 * sin(w - .9) - .012 * sin(2 * w), y: 7 * sin(2 * w + .3) };
    const jaw = { up: .035 + .045 * sin(l - .4) + .025 * sin(2 * w - .5), lo: -.005 - .03 * sin(l - .8) - .018 * sin(2 * w - .9) };
    // the second head keeps its own time
    const g = ((f % loop) + loop) % loop, nh = track([[0, { x: 0, y: 0, r: 0 }], [7, { x: -34, y: -12, r: .1 }], [15, { x: -30, y: -8, r: .07 }], [17, { x: -12, y: 12, r: -.12 }], [19, { x: -22, y: 2, r: -.02 }], [26, { x: -8, y: 8, r: -.06 }], [31, { x: -40, y: -2, r: .03 }], [39, { x: -30, y: 4, r: -.03 }], [48, { x: 0, y: 0, r: 0 }]], g);
    nh.beak = track([[0, 0], [5, .1], [14, .07], [17, .3, 'out'], [19, 0, 'in'], [29, .05], [31, .34, 'out'], [33, -.02, 'in'], [35, .28, 'out'], [37, 0, 'in'], [48, 0]], g);
    const look = { nx: track([[0, 0], [8, -5], [16, -4], [18, 4], [28, 4], [31, -6], [40, -4], [48, 0]], g), ny: 0, ux: -4 + 5 * sin(l), uy: 0, lx: 4 * sin(l + 2), ly: 0 };
    const feel = (c, i) => c === 1 ? (.02 + .05 * sin(2 * w - .55 * i) + .03 * sin(w - .4 * i)) * (i ? 1 : 1.2) : c === 2 ? -.02 + .06 * sin(2 * w + 1 - .6 * i) : .1 * sin(3 * w - .7 * i) + .04 * sin(l);
    // it blinks: first one half of the head, then the other, the one inside on its own
    const bl = (...at) => track([[-9, 0], ...at.flatMap(t => [[t, 0], [t + 2, 1, 'out'], [t + 3, 1], [t + 6, 0]]), [99, 0]], g), lid = { u: bl(20), l: bl(24), n: bl(6, 38) };
    return { lid, body, head, jaw, nh, look, feel, abd: .05 * sin(w - 2.4) + .03 * sin(2 * w - 2), swell: .006 * sin(2 * w), feet: { loc, fore, sm, f1, f2 } };
}
module.exports = { walk, SPEED, STEP };
if (require.main === module) (async () => {
    await R.load(); const Z = 12 / 7, N = 48, W = 912, H = 540, px = 18, cx = 300 * Z, gy = 274 * Z;
    const floor = R.floorLoop(N * px / Z, H, R.seam(N * px / Z, H / Z, 560), 560, Z), span = floor.width; if (span !== N * px) throw Error('floor ' + span);
    R.film('rifthead_walk', N, W, H, (G, f) => {
        const s = f * px; for (let x = s % span - span; x < W; x += span) G.drawImage(floor, x, 0);
        const p = walk(f); R.shade(G, cx + 4, gy - 4, 150 * Z, 19 * Z); R.shade(G, cx + (LEG.loc[2][0] - 60 + p.feet.loc.x - C[0]) * unit * Z, gy - 2, 20 * Z, 5 * Z, .2);
        R.stamp(G, () => creature(p), BOX, ...C, cx, gy, unit * Z); R.player(G, 52 * Z, gy + 14 * Z, Z, { face: -1, walk: f / 6, stride: SPEED / 20 * 6 });
    }, { colors: 200, loss: 22, KEEP });
    let worst = 0, air = 0; for (let f = 0; f < N; f++) { const a = walk(f).feet, b = walk(f + 1).feet; let n = 0; for (const k in a) { if (a[k].down) n++; if (a[k].down && b[k].down) worst = max(worst, abs(b[k].x - a[k].x - px / Z / unit) * unit * Z, abs(b[k].y - a[k].y)); } if (!n) air++; }
    const a = walk(0), b = walk(N), d = o => JSON.stringify(o, (k, v) => typeof v === 'number' ? +v.toFixed(6) + 0 : v); console.log('worst slide px', worst.toFixed(4), 'frames with no foot down', air, 'loop closes', d({ ...a, feel: 0 }) === d({ ...b, feel: 0 })); for (let f = 0; f < N; f++) R.stamp(R.createCanvas(4, 4).getContext('2d'), () => creature(walk(f)), BOX, 0, 0, 0, 0, .02); console.log(JSON.stringify(R.stats.stretch, (k, v) => typeof v === 'number' ? +v.toFixed(4) : v), 'reach', JSON.stringify(LOG, (k, v) => typeof v === 'number' ? +v.toFixed(3) : v));
})();
