const R = require('./rig.cjs'), { creature, ball, PATH, C, unit, BOX, LEG } = require('./rampback_rig.cjs'), { WIND, BALL } = require('./rampback_parts.cjs'), { track, ring, kick, T, clamp, lerp, puff, shard } = R, { KEEP } = require('./rampback_rig.cjs'), { sin, cos, PI, abs, max, min, hypot, atan2 } = Math, q = sin, fs = require('node:fs');
const Z = 1.85, W = 1036, H = 790, N = 108, WALL = 58, X = 428, gy = 190, GROW = 8, REL = 32, LIP = REL + 8, RAD = 34; // 24 frames in the socket, the last 10 at full size
// down the chute: faster and faster, until it has the speed it keeps on the floor: 360, 18 units a frame
const seg = PATH.slice(1).map((p, i) => hypot(p[0] - PATH[i][0], p[1] - PATH[i][1])), LEN = seg.reduce((a, b) => a + b, 0);
function along(d) { let i = 0; while (i < seg.length - 1 && d > seg[i]) d -= seg[i++]; const t = clamp(d / seg[i]); return [lerp(PATH[i][0], PATH[i + 1][0], t), lerp(PATH[i][1], PATH[i + 1][1], t)]; }
const lipX = X + (PATH[PATH.length - 1][0] - C[0]) * unit, lipH = (C[1] - PATH[PATH.length - 1][1]) * unit - RAD, V = [-16.9, 6.2], TC = LIP + (lipX - (WALL + RAD)) / -V[0];
// where the ball touches the floor, how high it is above it, and how far it has turned
function roll(f) { const t = f - LIP, x0 = WALL + RAD, back = f > TC, x = back ? x0 + (f - TC) * -V[0] : lipX + V[0] * t, y = gy - 3 + V[1] * t; const fall = lipH - .5 * 6.4 * t * t, tl = Math.sqrt(2 * lipH / 6.4), b = t - tl, hop = b > 0 && b < 3.2 ? 7.4 * b - .5 * 4.6 * b * b : 0, c = f - TC, hop2 = c > 0 && c < 4 ? 6.4 * c - 1.6 * c * c : 0; const s = hypot(...V) / RAD; return { x, y, h: max(0, t < tl ? fall : hop, hop2), a: -LEN * unit / RAD - s * (back ? TC - LIP : t) + (back ? s * (f - TC) : 0), back }; }
function pose(f) {
    const l = f / N * T, k = a => track(a, f), strain = f > GROW && f < REL ? q((f - GROW) * 1.05) * clamp((f - GROW) / 6) : 0, sh = f > REL - 6 && f < REL ? q(f * 2.6) : 0, br = q(3 * l);
    const p = { feet: { n1: {}, n2: {}, h: {}, f1: {}, f2: {}, f3: {} } };
    p.body = { x: k([[GROW, 0], [18, 22], [REL - 2, 44], [REL + 1, -62, 'in'], [REL + 4, -30], [LIP, -52], [LIP + 3, 30, 'out'], [LIP + 9, -8], [LIP + 15, 0]]) + 3 * sh, y: 4 * br + k([[GROW, 0], [18, 10], [REL - 2, 18], [REL + 1, -12, 'in'], [LIP - 3, 10], [LIP, 18], [LIP + 3, -30, 'out'], [LIP + 7, 26], [LIP + 11, -6], [LIP + 17, 0], [84, 0], [89, -16], [94, 14], [100, 0]]) + 6 * strain,
        r: .006 * br + k([[GROW, 0], [18, .012], [REL - 2, .042], [REL + 1, -.05, 'in'], [REL + 4, -.03], [LIP, -.045], [LIP + 3, .075, 'out'], [LIP + 7, -.03], [LIP + 12, .012], [LIP + 18, 0]]) + .008 * strain, sy: .014 * strain + k([[REL, 1], [LIP, .98], [LIP + 3, 1.03], [LIP + 8, 1], [84, 1], [89, 1.03], [95, 1]]), sx: 1 };
    p.head = { r: k([[0, 0], [GROW, 0], [18, -.05], [REL - 2, -.09], [REL + 2, .03], [LIP - 1, .01], [LIP + 3, .16, 'out'], [LIP + 8, -.05], [LIP + 13, .04], [TC, .05], [TC + 12, -.03], [84, 0], [89, .09], [95, -.04], [100, 0]]) + .02 * strain, y: k([[GROW, 0], [REL - 2, 8], [LIP - 1, 4], [LIP + 3, -14, 'out'], [LIP + 10, 0]]) };
    // the claw opens for the new skin, closes on the ball, and lets it go as the tail throws
    p.claw = k([[0, .22], [GROW - 2, .22], [GROW + 3, .5], [GROW + 9, .42], [GROW + 14, -.02, 'in'], [REL - 2, -.05], [REL, .1], [REL + 2, .95, 'out'], [LIP, .8], [LIP + 8, .12], [LIP + 14, .26], [LIP + 20, .22], [N, .22]]) + .02 * q(3 * l - 2) + .015 * strain;
    p.grip = k([[0, 0], [GROW + 9, 0], [GROW + 14, 1, 'in'], [REL - 1, 1], [REL + 1, 0], [N, 0]]);
    p.gape = .02 + .012 * q(6 * l) + k([[GROW, 0], [REL - 8, .03], [REL - 2, .1], [REL + 1, .34, 'in'], [LIP, .28], [LIP + 6, .04], [LIP + 10, 0]]); p.palp = .08 * q(9 * l);
    // the feelers lie down in front of the ball
    p.feel = [0, 1].map(i => .08 * q(3 * l - i * .7) + k([[GROW, 0], [REL - 2, -.12], [REL + 3, -.5], [LIP + 1, -.55], [LIP + 7, .2], [LIP + 13, 0]]));
    const c = k([[GROW, 0], [14, -.05], [REL - 6, .0], [REL - 1, .06], [REL + 1, -.13, 'in'], [REL + 4, -.13], [REL + 8, .07], [REL + 13, -.03], [REL + 19, .05], [REL + 28, .05], [86, .03], [96, 0]]), lag = k([[GROW, 0], [REL - 1, .05], [REL, .08], [REL + 2, -.16, 'in'], [REL + 5, .12], [REL + 9, -.09], [REL + 14, .06], [REL + 20, 0], [84, 0], [88, .09], [92, -.08], [96, .04], [100, 0]]);
    p.tail = [c * .8, c + lag * .35, c + lag * .8, c * .8 + lag].map((v, i) => v + .012 * q(3 * l - i * .7) + .02 * strain * (i ? 1 : .4));
    if (f >= GROW && f < REL) { const g = (f - GROW) * 1.0; p.ball = { in: 1, a: g < WIND ? .05 * strain : .03 * sh, x: g >= WIND ? 3 * sh + k([[REL - 4, 0], [REL - 1, 16]]) : 0, y: 0 }; if (g < WIND) p.ball.wind = g; }
    if (f >= REL && f < LIP) { const d = LEN * ((f - REL + .6) / 8.2) ** 1.55; p.ball = { run: along(d), a: -d * unit / RAD }; }
    const b = f >= LIP && f < 84 ? roll(f) : null, lk = k([[0, 0], [12, 0], [16, 12], [24, 12], [REL - 2, -10], [LIP, -16], [TC, -18], [TC + 10, -4], [76, 14], [84, 14], [90, 0]]); p.look = [lk, lk * .8 + k([[0, 0], [14, 0], [19, -14], [25, -8], [30, 0]])];
    p.lid = k([[0, 0], [GROW, 0], [16, 10], [REL - 2, 18], [REL + 2, -6], [LIP, 20], [LIP + 4, -14], [TC + 12, -6], [84, 0], [88, 30], [93, 26], [97, 0], [102, 0]]); p.brow = k([[GROW, 0], [REL - 2, -.03], [LIP + 3, .05], [84, 0]]);
    const st = (n, list) => { for (const [a, e, from, to, h] of list) if (f >= a) { const t = clamp((f - a) / (e - a)); p.feet[n].x = lerp(from, to, R.ease.io(t)); p.feet[n].y = -h * q(PI * t); } };
    // it digs in, foot by foot, and steps out of it afterwards
    st('h', [[9, 14, 0, 104, 64], [LIP + 10, LIP + 15, 104, 0, 60]]); st('n1', [[12, 16, 0, -8, 34], [LIP + 2, LIP + 7, -8, 0, 36]]); st('n2', [[15, 19, 0, -24, 36], [LIP + 5, LIP + 10, -24, 0, 40]]); st('f1', [[18, 21, 0, -6, 26], [LIP + 7, LIP + 11, -6, 0, 30]]); st('f2', [[11, 15, 0, 40, 34], [LIP + 12, LIP + 16, 40, 0, 40]]);
    st('f3', [[13, 18, 0, 30, 44], [LIP + 13, LIP + 18, 30, 0, 44]]);
    return p;
}
const PLAY = { x: 250, y: gy + 140 }, SIDE = { x: 226, y: gy + 212 }, DG = 57;
function man(f) { const k = clamp((f - DG) / 5), b = clamp((f - 86) / 10), e = k < 1 ? R.ease.out(k) : 1, t = f < 86 ? e : 1 - R.ease.io(b); return { x: lerp(PLAY.x, SIDE.x, t), y: lerp(PLAY.y, SIDE.y, t), hop: f > DG && f < DG + 5 ? 13 * q(PI * k) : 0, walk: b > 0 && b < 1 ? b * 2 : null }; }
module.exports = { pose, N };
if (require.main === module) (async () => {
    await R.load(); const pieces = JSON.parse(fs.readFileSync(R.ROOT + 'art/floors/sandstone/walls.json')).pieces, walls = await R.loadImage(R.ROOT + 'art/floors/sandstone/walls.png'), by = id => pieces.find(p => p.id === id), PAD = 10, rnd = (i, k) => R.K.hash(i, k, 61);
    const floor = R.floorPatch(W + 2 * PAD, H + 2 * PAD, 620, 560, Z), fg = floor.getContext('2d'); fg.imageSmoothingQuality = 'high'; fg.fillStyle = '#1f1a16'; fg.fillRect(0, 0, (WALL - 40) * Z + PAD, H + 2 * PAD); fg.fillStyle = 'rgba(0,0,0,.22)'; fg.fillRect(PAD + (WALL - 10) * Z, 0, 26 * Z, H + 2 * PAD);
    const piece = (id, y) => { const p = by(id), [x0, y0, w, h] = p.rect, k = Z / 2; fg.drawImage(walls, x0, y0, w, h, PAD + WALL * Z - p.pivot[0] * k, PAD + y * Z - p.pivot[1] * k, w * k, h * k); }; piece('side_rubble_b', 60); piece('side_rubble_d', 360); piece('side_lamp', 40);
    const hitY = roll(TC).y, th = Math.ceil(TC), clods = [], add = (t, x, y, vx, vy, r, life, kind) => clods.push({ t, x, y, vx, vy, r, life, kind });
    for (let i = 0; i < 12; i++) add(th, WALL + 2, hitY - 34 + rnd(i, 1) * 22, 2 + rnd(i, 2) * 7, -6 + rnd(i, 3) * 6, 2.5 + 3.5 * rnd(i, 4), 13 + i % 4, 1); for (let i = 0; i < 8; i++) add(th, WALL + 6 + rnd(i, 5) * 14, hitY - 50 + rnd(i, 6) * 54, 1 + rnd(i, 7) * 3, -1.5 + rnd(i, 8) * 2, 5 + 8 * rnd(i, 9), 8 + i % 4, 0);
    const land = LIP + 3; for (let i = 0; i < 7; i++) { const r = roll(land); add(land, r.x + (i - 3) * 9, r.y + 1, (i - 3) * 1.2 - 1, -.5, 5 + 5 * rnd(i, 10), 8 + i % 3, 0); }
    for (let f = land + 2; f < 82; f += 1.5) { const r = roll(f); if (r.h < 1) add(Math.round(f), r.x + (r.back ? -14 : 14), r.y + (rnd(f | 0, 1) - .5) * 8, 0, -.5, 4 + 4 * rnd(f | 0, 2), 8, 0); } for (let i = 0; i < 5; i++) add(REL + 1, X + 106 + i * 7, gy, 1 + i, -.8, 5 + 4 * rnd(i, 12), 9, 0); for (let i = 0; i < 4; i++) add(DG + 4, SIDE.x - 10 + i * 8, SIDE.y, i - 1.5, -.4, 4 + i % 2 * 2, 7, 0);
    for (let i = 0; i < 9; i++) add(GROW + 2 + i * 1.4 | 0, X + 30 + rnd(i, 13) * 40, gy - 130 + rnd(i, 14) * 40, -1.5 + rnd(i, 15) * 3, -1, 1.5 + 1.8 * rnd(i, 16), 12, 1);
    const dirt = (G, f, front, line) => clods.forEach((c, i) => { const a = f - c.t; if (a < 0 || a >= c.life) return; if (((c.kind ? 1e3 : c.y) > line) !== front) return; if (c.kind) { const lim = c.t === th ? hitY + 4 + i % 5 * 3 : gy + 3 + i % 4 * 3; shard(G, (c.x + c.vx * min(a, 9)) * Z, min(lim, c.y + c.vy * a + .6 * a * a) * Z, c.r * Z, a * .5 + i, i); } else puff(G, (c.x + c.vx * (a - a * a / 30)) * Z, (c.y + c.vy * a) * Z, c.r * Z, (a + .5) / (c.life + .5), i); });
    await R.film('rampback_ball', N, W, H, (G, f) => {
        const sh = kick(f, th, 5, 1.6); G.translate(Math.round(-sh * cos((f - th) * 2.5)), Math.round(sh * .4 * sin((f - th) * 2))); G.drawImage(floor, -PAD, -PAD);
        if (f >= th) { G.save(); G.globalAlpha = f < 84 ? .95 : max(0, 1 - (f - 84) / 12); G.strokeStyle = '#17130f'; G.lineCap = G.lineJoin = 'round'; const x = (WALL - 5) * Z, y = (hitY - RAD) * Z; for (const c of [[[2, -4], [6, -18], [-3, -28], [1, -40]], [[-6, 0], [-20, -5], [-28, 3]], [[1, 5], [5, 18], [-4, 30]], [[-5, -5], [-16, -18]], [[-4, 5], [-15, 17], [-14, 26]]]) { G.lineWidth = 2.3 * Z; G.beginPath(); c.forEach(([u, v], i) => G[i ? 'lineTo' : 'moveTo'](x + u * Z, y + v * Z)); G.stroke(); } G.restore(); }
        const p = pose(f), r = f >= LIP ? roll(f) : null, m = man(f), vis = r && r.x < 640 && r.y < 480;
        const rolling = () => { if (!vis) return; const sq = f === th ? [.86, 1.1] : f === th + 1 ? [.94, 1.04] : f === land ? [1.1, .9] : [1, 1], s0 = RAD / (205 * unit); R.shade(G, r.x * Z, r.y * Z, (30 - r.h * .1) * Z, (8 - r.h * .04) * Z, .36); R.stamp(G, g => { g.translate(400, 620); g.scale(s0 * sq[0], s0 * sq[1]); g.translate(0, -205); ball(g, 0, 0, r.a); }, [0, 0, 800, 800], 400, 620, r.x * Z, (r.y + 1 - r.h) * Z, unit * Z); };
        R.shade(G, (X - 2) * Z, (gy - 2) * Z, 92 * Z, 11 * Z); dirt(G, f, false, gy); R.stamp(G, () => creature(p), BOX, ...C, X * Z, gy * Z, unit * Z);
        const pl = () => R.player(G, m.x * Z, m.y * Z, Z, { face: 1, hop: m.hop, walk: m.walk, stride: 30 }); dirt(G, f, true, gy); if (r && r.y < m.y) { rolling(); pl(); } else { pl(); rolling(); }
    }, { sheet: [5, 380], colors: 110, KEEP });
    let near = 1e9; for (let f = LIP; f < 84; f++) { const r = roll(f), m = man(f); near = min(near, hypot(r.x - m.x, r.y - m.y)); } console.log('closest the ball comes to the player', near.toFixed(0), 'contact frame', TC.toFixed(1));
})();
