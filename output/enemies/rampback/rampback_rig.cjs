const R = require('./rig.cjs'), { put, at, bone, knee, leg, turned, ctxg, T } = R, { ground, unit, BALL, TURNS, WIND, LEG } = require('./rampback_parts.cjs'), { sin, cos, PI, atan2, max, min, abs, round, floor } = Math;
R.K.T_FLESH = require('./nest.cjs').FLESH;
const FR = require('./rampback_front.cjs');
const C = [700, 1118], BODY = [900, 800], O = {};
const p0 = (p, f) => [p[0] + (f?.x || 0), p[1] + (f?.y || 0)];
// The bead of the back: the chute it runs down, as the path of the middle of the ball.
const PATH = [[960, 330], [850, 342], [730, 402], [600, 492], [470, 582], [340, 642], [210, 676], [90, 700]];
// The ball with its middle at (x,y), turned by a from how it lies in the socket; its light stays put.
const PAL = ['#ffffff', '#e8e6dd', '#cfc5af', '#866a5a'];
const off = [0, 1].map(() => R.createCanvas(700, 700)), og = off.map(c => c.getContext('2d'));
// Layer `name`, a ball of radius q drawn in the socket, turned by a; the light is painted afterwards and never turns.
function lit(name, a, q) {
    const l = R.K.layers[name], [u, v] = og; for (const c of og) { c.setTransform(1, 0, 0, 1, 0, 0); c.globalCompositeOperation = 'source-over'; c.clearRect(0, 0, 700, 700); c.translate(350, 350); } const skin = c => { c.save(); c.rotate(a); c.drawImage(l.im, l.x - BALL[0], l.y - BALL[1]); c.restore(); }; skin(u);
    const blob = (x, y, rr, c) => { v.fillStyle = c; v.beginPath(); v.arc(x * q, y * q, rr * q, 0, 7); v.fill(); }, L = [-.581, -.814];
    v.fillStyle = PAL[3]; v.fillRect(-350, -350, 700, 700); blob(L[0] * 1.5, L[1] * 1.5, 2.06, PAL[2]); blob(L[0] * 1.5, L[1] * 1.5, 1.66, PAL[1]);
    // one long streak of light on the shoulder of it
    v.strokeStyle = PAL[0]; v.lineCap = 'round'; for (const [rr, w, s, e] of [[.78, .12, -2.62, -1.72], [.60, .05, -2.45, -1.95]]) { v.lineWidth = w * q; v.beginPath(); v.arc(0, 0, rr * q, s, e); v.stroke(); }
    u.globalCompositeOperation = 'multiply'; u.save(); u.setTransform(1, 0, 0, 1, 0, 0); u.drawImage(off[1], 0, 0); u.restore(); u.globalCompositeOperation = 'destination-in'; skin(u); return off[0];
}
// The ball with its middle at (x,y), turned by a from how it lies in the socket.
function ball(g, x, y, a, s = 1, name = 'ball0', q = BALL[2], shade = 0) { if (shade) at(BALL[0], BALL[1], { x: x - BALL[0], y: y - BALL[1], r: a, sx: s, sy: s }, () => put(name, shade)); const c = lit(name, a, q); g.save(); g.translate(x, y); g.scale(s, s); g.drawImage(c, -350, -350); g.restore(); }
function seated(g, b) { if (b.wind !== undefined && b.wind < WIND) { const q = b.wind / WIND, rr = 205 * (1 - (.34 + .66 * (1 - (1 - q) ** 1.7))); g.save(); g.globalAlpha = 1; at(1010, 560, { r: .9 * q - .1, sx: (1 - .85 * q) * min(1, .35 + q * 4), sy: (1 - .6 * q) * min(1, .25 + q * 4) }, () => put('strip', 10)); g.restore(); ball(g, BALL[0] + rr * .45 + (b.x || 0), BALL[1] + rr * .80 + (b.y || 0), b.a || 0, 1, 'wind' + floor(b.wind), 205 - rr, 14); } else { ball(g, BALL[0] + (b.x || 0), BALL[1] + (b.y || 0), b.a || 0, 1, 'ball0', BALL[2], 16); } }
// The lining of the cup is one skin: it bends with the shells and never breaks into pieces.
function lining(g, m) {
    const base = g.getTransform(), inv = base.inverse ? base.inverse() : base, M = m.map(q => inv.multiply(q)), F = R.K.T_FLESH, cutA = [.26, -.46, -1.06], [x, y] = BALL, N = 40;
    const at1 = (a, rr) => { const p = [x + cos(a) * rr, y + sin(a) * rr], mp = q => [q.a * p[0] + q.c * p[1] + q.e, q.b * p[0] + q.d * p[1] + q.f]; let o = mp(M[0]); cutA.forEach((c, i) => { const t = max(0, min(1, (c + .34 - a) / .68)), s = t * t * (3 - 2 * t), z = mp(M[i + 1]); o = [o[0] + (z[0] - o[0]) * s, o[1] + (z[1] - o[1]) * s]; }); return o; };
    const A0 = 1.5, A1 = -1.36, band = (r0, r1, a0 = A0, a1 = A1) => { const u = [], v = []; for (let i = 0; i <= N; i++) { const a = a0 + (a1 - a0) * i / N; u.push(at1(a, typeof r0 === 'function' ? r0(a) : r0)); v.unshift(at1(a, r1)); } g.beginPath(); [...u, ...v].forEach((p, i) => g[i ? 'lineTo' : 'moveTo'](p[0], p[1])); g.closePath(); };
    g.setTransform(base); g.lineJoin = 'round'; band(217, 318); g.strokeStyle = R.K.ink; g.lineWidth = 24; g.stroke(); g.fillStyle = F[2]; g.fill(); g.save(); band(217, 318); g.clip();
    band(246, 330); g.fillStyle = F[1]; g.fill(); band(210, a => 228 + 3 * sin(a * 9)); g.fillStyle = F[3]; g.fill();
    for (let i = 0; i < 9; i++) { const a = 1.34 - i * .3, w = .035; g.beginPath(); [[a - w * .2, 214], [a + w, 250], [a + w * .4, 322], [a - w * .6, 322], [a - w * .7, 250]].forEach((q, k) => { const p = at1(...q); g[k ? 'lineTo' : 'moveTo'](p[0], p[1]); }); g.closePath(); g.fillStyle = F[0]; g.fill(); } g.restore();
}
// How far the claw has to turn so that its point lies on the ball, however the tail sways.
function grip(g, m, p) {
    const b = p.ball, k = p.grip ?? (b && b.in && b.wind === undefined ? 1 : 0); if (!k) return 0; const im = R.grid.inverse(), q = im.multiply(m), c = [BALL[0] + (b?.x || 0), BALL[1] + (b?.y || 0)], [px, py] = FR.CLAW, dx = FR.TIP[0] - px, dy = FR.TIP[1] - py; let best = [1e9, 0];
    for (let t = -.7; t <= .5; t += .005) { const x = px + dx * cos(t) - dy * sin(t), y = py + dx * sin(t) + dy * cos(t), X = q.a * x + q.c * y + q.e, Y = q.b * x + q.d * y + q.f, e = abs(Math.hypot(X - c[0], Y - c[1]) - 222) + abs(t) * 2; if (e < best[0]) best = [e, t]; } return best[1] * k;
}
// --- the walls of the chute, each one skin from the tail to the forehead. Behind the collar they belong to the body, before the eye to the head, and bend in between.
const bend = h => p => { const w = R.ease.io(R.clamp((590 - p[0]) / 250)); if (!w) return p; const q = turned(p, FR.JT, { x: h.x || 0, y: h.y || 0, r: h.r || 0 }); return [p[0] + (q[0] - p[0]) * w, p[1] + (q[1] - p[1]) * w, ...(p[2] ? [1] : [])]; };
function skinned(g, h, pts, tones, bands, lights, w, shade) {
    const f = bend(h), P = R.K.path(pts.map(f)); if (shade) { const m = g.getTransform(), k = Math.hypot(m.a, m.b); g.save(); g.setTransform(m.a, m.b, m.c, m.d, m.e + shade * .7 * k, m.f + shade * k); g.globalCompositeOperation = 'source-atop'; g.globalAlpha = .55; g.fillStyle = '#1b1512'; g.fill(P); g.restore(); }
    g.save(); g.lineJoin = 'round'; g.fillStyle = tones; g.fill(P); g.save(); g.clip(P); for (const [q, c] of bands) { g.fillStyle = c; g.fill(R.K.path(q.map(f))); } for (const [q, t, c] of lights) { const u = R.K.tube(q.map(f).map(z => [z[0], z[1], 1])), A = [], Z = []; for (let i = 0; i <= 20; i++) { const s = u.at(i / 20), d = t / 2 * sin(PI * i / 20) ** .7; A.push([s.x + s.nx * d, s.y + s.ny * d]); Z.unshift([s.x - s.nx * d, s.y - s.ny * d]); } g.fillStyle = c; g.fill(R.K.path([...A, ...Z])); } g.restore(); g.strokeStyle = R.K.ink; g.lineWidth = w; g.stroke(P); g.restore();
}
const farWall = (g, h) => skinned(g, h, FR.FARW, '#5f574e', [
    // the worn groove: deep on the back, shallower to the front, gone on the crown
    [[[232, 874, 1], [330, 838], [440, 778], [570, 686], [705, 574], [832, 504], [980, 486], [1130, 560], [1130, 700], [830, 700], [540, 860], [380, 900]], '#3a332e'], [[[318, 868, 1], [450, 798], [578, 708], [712, 596], [836, 526], [980, 510], [1130, 590], [1130, 700], [830, 700], [540, 860], [420, 880]], '#26211e']],
    [[[[150, 912], [320, 818], [560, 664], [720, 540], [900, 466]], 17, '#ab9f8d'], [[[240, 880], [320, 850], [400, 808]], 7, '#736a60']], 13, 14);
const nearWall = (g, h) => skinned(g, h, FR.NEARW, '#5f574e', [
    [[[100, 990, 1], [150, 950], [220, 934], [300, 904], [400, 884], [480, 846], [570, 790], [700, 690], [840, 612], [960, 604], [1080, 618], [1230, 660, 1], [1230, 760, 1], [700, 900, 1], [420, 1000, 1]], '#3a332e'], [[[100, 1000, 1], [200, 958], [290, 922], [380, 908], [480, 872], [580, 806], [700, 714], [840, 632], [960, 626], [1080, 640], [1230, 674, 1], [1230, 760, 1], [700, 900, 1], [420, 1000, 1]], '#231f1c']],
    [[[[130, 936], [300, 868], [400, 824], [540, 738], [690, 624], [830, 543], [960, 529], [1080, 560], [1160, 622]], 15, '#ab9f8d'], [[[420, 846], [520, 788], [650, 690]], 18, '#8d8274'], [[[760, 604], [880, 564], [1010, 568]], 18, '#8d8274'], [[[220, 912], [290, 888], [370, 862]], 11, '#8d8274']], 14, 20);
function creature(p) {
    const body = { x: 0, y: 0, r: 0, ...p.body }, B = q => turned(q, BODY, body), inBody = fn => at(...BODY, body, fn), f = p.feet || O, t = p.tail || [0, 0, 0, 0], g = ctxg(), h = p.head || O;
    for (const k of ['f1', 'f2', 'f3']) leg(LEG[k], [k + '_up', k + '_lo'], B(LEG[k][0]), p0(LEG[k][2], f[k]), { mid: () => 0 });
    const cup = () => { R.grid = g.getTransform();
        // the cup: each piece turns on the one below it, the lining with it
        const piv = [[1090, 640], [1279, 415], [1256, 183], [1138, 60]], m = []; g.save(); piv.forEach((q, i) => { g.translate(...q); g.rotate(t[i]); g.translate(-q[0], -q[1]); m.push(g.getTransform()); });
        const on = (i, n, sh, turn) => { g.setTransform(m[i]); if (turn !== undefined) at(...FR.CLAW, { r: turn }, () => put(n, sh)); else put(n, sh); }; g.restore(); g.save(); lining(g, m); on(3, 'claw', 0, (p.claw || 0) + grip(g, m[3], p)); on(3, 'seg1', 16); on(2, 'seg2', 18); on(1, 'seg3', 18); on(0, 'seg4', 18); g.restore(); };
    // belly, chute, then the ball, and the cup closes over it: none of its hooks lies on the shell
    const b = p.ball, deep = b && b.run && b.run[0] > 770; inBody(() => { put('belly', 24); farWall(g, h); at(...FR.JT, { r: h.r, x: h.x, y: h.y }, () => at(198, 870, { r: (p.feel || [0, 0])[1] }, () => put('feel_far', 0))); if (b && b.in) seated(g, b); if (deep) ball(g, b.run[0], b.run[1], b.a); cup(); });
    for (const k of ['n1', 'n2', 'h']) leg(LEG[k], [k + '_up', k + '_lo'], B(LEG[k][0]), p0(LEG[k][2], f[k]), { mid: () => 0, shade: 10 });
    const share = k => ({ r: (h.r || 0) * k, x: (h.x || 0) * k, y: (h.y || 0) * k }), skull = fn => at(...FR.JT, share(1), fn), gape = p.gape || 0;
    inBody(() => {
        FR.NECK.forEach((q, i) => at(...FR.JT, share([.2, .5, .78][i]), () => put('neck' + i, 5))); put('flank', 10); put('collar', 8);
        // the groove goes on over the forehead: the ball lies between the far wall and the near one
        if (b && b.run && !deep) ball(g, b.run[0], b.run[1], b.a);
        skull(() => {
at(...FR.HF, { r: gape * 1.9 - .10 }, () => put('mand_far', 0)); at(0, 0, { x: 44 * (1 - R.clamp((gape - .06) / .16)) }, () => put('maw', 0)); put('skull', 6); at(...FR.HN, { r: .17 - gape * 1.05 }, () => put('mand', 8)); at(240, 1054, { r: -gape * .3 + (p.palp || 0) }, () => put('palp', 6));
            at(305, 968, { x: -24, y: -4, sx: .84, sy: .9 }, () => { put('socket', 0);
            g.save(); g.clip(R.K.path(FR.SOCKET)); put('eyeball', 0); const l = p.look || [0, 0]; at(0, 0, { x: l[0] * .8, y: -l[0] * .1 }, () => put('slit0', 0)); at(0, 0, { x: l[1] * .8, y: -l[1] * .1 }, () => put('slit1', 0)); put('glint', 0);
            const c = R.clamp((p.lid || 0) / 26, -.3, 1); at(0, 0, { y: -3 + 52 * c }, () => put('lid', 20)); at(0, 0, { y: 4 - 16 * max(0, c) }, () => put('lowlid', 0)); g.restore(); g.save(); g.strokeStyle = R.K.ink; g.lineWidth = 11; g.stroke(R.K.path(FR.SOCKET)); g.restore();
            }); put('cheek', 6);
        }); nearWall(g, h); skull(() => { const fe = (p.feel || [0, 0])[0]; put('feel_ring', 0); at(176, 926, { r: fe }, () => put('feel', 7)); });
    });
}
const mul = (a, b) => '#' + [1, 3, 5].map(i => Math.round(parseInt(a.slice(i, i + 2), 16) * parseInt(b.slice(i, i + 2), 16) / 255).toString(16).padStart(2, '0')).join('');
const KEEP = [...FR.MAW, ...R.K.T_FLESH, ...['#dfd2b2', '#b39f7c', '#f4ead2'].flatMap(c => PAL.map(l => mul(c, l))), ...[1, 2, 4].map(i => require('./nest.cjs').T.eye[i]), '#4a3328'];
module.exports = { KEEP, creature, ball, PATH, C, unit, BOX: [-350, -260, 2300, 1560], LEG };
