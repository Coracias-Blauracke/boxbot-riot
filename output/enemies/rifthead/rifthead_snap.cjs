const R = require('./rig.cjs'), { creature, C, unit, BOX, KEEP, LEG, LOG } = require('./rifthead_rig.cjs'), { track, ring, kick, T, clamp, lerp, puff, shard } = R, { sin, cos, PI, abs, max, min } = Math;
const Z = 1.85, W = 900, H = 770, N = 66, WARN = 6, HIT = 25, END = 26; // the mark lies on frames 6 to 25: 20 frames, and the jaws meet on the last one
const X = 272, gy = 268, MY = gy - 42, q = sin;
function pose(f) {
    const l = f / N * T, br = q(2 * l), shake = f >= HIT - 7 && f < HIT - 1 ? q(f * 2.7) : 0, p = { feet: { loc: {}, fore: {}, sm: {}, f1: {}, f2: {} } };
    const k = a => track(a, f);
    p.body = { x: k([[0, 0], [WARN, 0], [17, 84], [HIT - 2, 104], [HIT, -96, 'in'], [HIT + 1, -112], [HIT + 4, -40, 'out'], [HIT + 9, 24], [HIT + 15, -8], [HIT + 22, 0]]) + 4 * shake, y: 3 * br + k([[0, 0], [WARN, 0], [17, 26], [HIT - 2, 34], [HIT, -4, 'in'], [HIT + 2, 32], [HIT + 6, -10], [HIT + 12, 6], [HIT + 18, 0]]), r: k([[0, 0], [WARN, 0], [17, .05], [HIT - 2, .065], [HIT, -.075, 'in'], [HIT + 2, -.06], [HIT + 6, .035], [HIT + 12, -.01], [HIT + 18, 0]]) + .004 * br, sx: k([[HIT - 2, .97], [HIT, 1.07, 'in'], [HIT + 3, .97], [HIT + 8, 1]]), sy: k([[HIT - 2, 1], [HIT, .95, 'in'], [HIT + 3, 1.03], [HIT + 8, 1]]) };
    p.head = { r: k([[0, 0], [WARN, 0], [17, .07], [HIT - 2, .09], [HIT, -.02, 'in'], [HIT + 2, .03], [HIT + 7, -.025], [HIT + 14, 0]]) + .008 * q(l * 2 - .6) };
    p.jaw = { up: .012 * br + k([[0, 0], [WARN, 0], [18, .31], [HIT - 2, .37], [HIT - 1, .14, 'in'], [HIT, -.235, 'lin'], [HIT + 1, -.20], [HIT + 2, -.225], [HIT + 3, -.20], [HIT + 11, -.19], [HIT + 20, .0]]) + .014 * shake, lo: -.008 * br + k([[0, 0], [WARN, 0], [18, -.07], [HIT - 2, -.085], [HIT - 1, .04, 'in'], [HIT, .215, 'lin'], [HIT + 1, .18], [HIT + 2, .205], [HIT + 3, .19], [HIT + 11, .18], [HIT + 21, 0]]) - .01 * shake };
    p.nh = { x: k([[0, 0], [WARN, 0], [14, -44], [HIT - 3, -52], [HIT - 1, 40, 'in'], [HIT, 46], [HIT + 6, 30], [HIT + 14, 20], [HIT + 20, -24], [HIT + 26, -18], [HIT + 34, 0]]), y: k([[HIT + 8, 0], [HIT + 20, -6], [HIT + 32, 0]]), r: k([[0, 0], [WARN, 0], [14, .1], [HIT - 3, .14], [HIT, -.08, 'in'], [HIT + 10, 0], [HIT + 20, .1], [HIT + 26, -.06], [HIT + 34, 0]]), beak: k([[0, 0], [WARN, 0], [16, .2], [HIT - 3, .36], [HIT, -.02, 'in'], [HIT + 18, 0], [HIT + 20, .3, 'out'], [HIT + 22, 0], [HIT + 24, .26, 'out'], [HIT + 26, 0]]) };
    p.look = { ux: k([[0, 0], [10, -7], [HIT, -7], [HIT + 4, 4], [HIT + 20, 0]]), lx: k([[0, 0], [10, -7], [HIT, -7], [HIT + 4, 4], [HIT + 20, 0]]), nx: k([[0, 0], [12, -5], [HIT, 3], [HIT + 22, -4], [HIT + 36, 0]]) }; p.brow = k([[0, 0], [14, 7], [HIT, 12], [HIT + 2, -6], [HIT + 10, 4], [HIT + 20, 0]]);
    p.abd = .03 * q(l * 2 - 1) + k([[0, 0], [17, .12], [HIT - 2, .14], [HIT + 1, -.22], [HIT + 5, .16], [HIT + 10, -.07], [HIT + 15, 0]]); p.swell = .005 * br; p.neck = 0;
    const v = k([[0, 0], [WARN, 0], [14, -.35], [HIT - 2, -.2], [HIT, 1, 'in'], [HIT + 2, .7], [HIT + 5, -.8], [HIT + 9, .4], [HIT + 14, 0]]); p.feel = (c, i) => .035 * q((c === 3 ? 4 : 2) * l - i * .6 + c) + v * (c === 2 ? -1 : 1) * (i < 2 ? .15 : .06);
    const step = (n, list) => { for (const [a, b, from, to, h] of list) { const o = p.feet[n]; if (f >= a) { const t = clamp((f - a) / (b - a)); o.x = lerp(from, to, R.ease.io(t)); o.y = -h * q(PI * t); } } };
    step('fore', [[8, 13, 0, 46, 60], [HIT - 2, HIT, 46, -60, 50], [HIT + 9, HIT + 15, -60, 0, 50]]); step('sm', [[10, 14, 0, 40, 34], [HIT + 6, HIT + 10, 40, 0, 34]]); step('f1', [[13, 17, 0, 50, 30], [HIT + 12, HIT + 16, 50, 0, 30]]); step('f2', [[7, 11, 0, 6, 34], [HIT + 8, HIT + 12, 6, 0, 34]]); step('loc', [[11, 17, 0, 90, 34], [HIT + 14, HIT + 20, 90, 0, 44]]);
    { const bl = (...at) => track([[-9, 0], ...at.flatMap(t => [[t, 0], [t + 2, 1, 'out'], [t + 3, 1], [t + 6, 0]]), [N + 9, 0]], f), sq = k([[0, 0], [12, -.05], [HIT - 2, -.1], [HIT, .28, 'in'], [HIT + 6, .05], [HIT + 14, 0]]); p.lid = { u: max(sq, bl(HIT + 18)), l: max(sq, bl(HIT + 22)), n: max(sq * .8, bl(HIT + 29)) }; }
    return p;
}
module.exports = { pose, N };
if (require.main === module) (async () => {
    await R.load(); const PAD = 12, floor = R.floorPatch(W + 2 * PAD, H + 2 * PAD, 190, 830, Z), rnd = (i, k) => R.K.hash(i, k, 51);
    const sector = (a, b) => { const p = new R.Path2D(), w = 50 * PI / 180; p.arc(X * Z, MY * Z, b * Z, PI - w, PI + w); p.arc(X * Z, MY * Z, a * Z, PI + w, PI - w, true); p.closePath(); return p; }, whole = sector(110, 230), grow = k => sector(170 - 60 * k, 170 + 60 * k);
    R.film('rifthead_snap', N, W, H, (G, f) => {
        const sh = kick(f, HIT, 7, 1.5); G.translate(Math.round(-sh * cos((f - HIT) * 2.5)), Math.round(sh * .5 * sin((f - HIT) * 2.1))); G.drawImage(floor, -PAD, -PAD);
        if (f >= WARN && f < END) R.mark(G, whole, grow, (f - WARN + 1) / 20, Z, .95); if (f === HIT) R.flash(G, whole, .55); if (f === END) R.flash(G, whole, .7); if (f === END + 1) R.flash(G, whole, .3);
        const p = pose(f); R.shade(G, (X + p.body.x * .1) * Z, (gy - 2) * Z, 150 * Z, 19 * Z); R.stamp(G, () => creature(p), BOX, ...C, X * Z, gy * Z, unit * Z);
        const a = f - HIT; if (a >= 0 && a < 12) for (let i = 0; i < 12; i++) { const u = PI - .22 - rnd(i, 1) * .68, r = 165 + (a - a * a / 30) * (3 + 6 * rnd(i, 2)); puff(G, (X + cos(u) * r) * Z, (MY + 18 + sin(u) * r * .9) * Z, (6 + 9 * rnd(i, 3)) * Z, (a + .5) / (9 + 3 * rnd(i, 4)), i); }
        // the clash where the points cross
        if (a >= 0 && a < 2) { const cx = (X - 190) * Z, cy = (gy - 72) * Z, pts = []; for (let i = 0; i < 16; i++) { const u = i / 16 * T + .2, r = (i % 2 ? 9 : 22 + 12 * rnd(i, 9)) * (a ? .6 : 1); pts.push([cx + cos(u) * r * Z, cy + sin(u) * r * Z, 1]); } G.fillStyle = a ? '#D8C49C' : '#F4EAD2'; G.fill(R.K.path(pts)); }
        if (a >= 0 && a < 5) { G.strokeStyle = '#F4EAD2'; G.lineCap = 'round'; for (let i = 0; i < 7; i++) { const u = PI + (i - 3) * .42, r = 30 + a * 15, l = 16 * (1 - a / 5); G.lineWidth = (3.4 - a * .6) * Z; G.beginPath(); G.moveTo((X - 190 + cos(u) * r) * Z, (gy - 72 + sin(u) * r) * Z); G.lineTo((X - 190 + cos(u) * (r + l)) * Z, (gy - 72 + sin(u) * (r + l)) * Z); G.stroke(); } }
        R.player(G, 392 * Z, (gy + 112) * Z, Z, { face: -1, hop: a >= 0 && a < 6 ? 7 * sin(PI * a / 6) : 0 });
    }, { colors: 200, loss: 22, KEEP });
})();
