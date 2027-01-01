// node hangbrood_clips.cjs walk|clutch|spit. DRAFT=1 writes a contact sheet of every third frame.
const M = require('./hangbrood_rig.cjs'), { R, S, creature, C0, BOX, unit: u, last, muzzle, world } = M, { K, T: TAU, track, clamp, gait, createCanvas } = R, { sin, cos, PI, abs, max, exp, hypot } = Math, KN = require('./nest.cjs');
const ease = x => { x = clamp(x); return x * x * (3 - 2 * x); }, easeOut = x => 1 - (1 - clamp(x)) ** 3, easeIn = x => clamp(x) ** 3, lid = (f, at) => track([[at - 2, 0], [at, 1], [at + 1, 1], [at + 4, 0]], f);
const swell = (X, Y, b) => { const dx = X - b.x, dy = Y - b.y, q = b.k * exp(-(dx * dx + dy * dy) / (b.r * b.r)); return [dx * q, dy * q]; };
// a: slow sway, b: heave, br: breath. Each lobe breathes in its own time; the warp is one smooth field, so nothing in the growth can part.
function alive(a, b, br, k = 1, more = []) {
    const B = [{ x: 1280, y: 560, r: 420, k: .022 * k * sin(br) }, { x: 890, y: 460, r: 170, k: .05 * k * sin(br - 1.1) }, { x: 830, y: 720, r: 190, k: .035 * k * sin(br + .9) }, { x: 1700, y: 700, r: 200, k: .05 * k * sin(br - 2) }, ...more];
    const warp = (x, y) => { const h = clamp((1100 - y) / 950, 0, 1.3), e = h ** 1.5; let X = k * (20 * sin(a) * e + 7 * sin(b - .9 * h) * h), Y = k * (7 * sin(b + .5 + (x - 1200) / 900) * min1(h * 2 + .25)); for (const q of B) { const d = swell(x, y, q); X += d[0]; Y += d[1]; } return [X, Y]; };
    return { warp, holes: { o1: { fat: .035 * k * sin(br - .7) }, o2: { fat: .04 * k * sin(br - 1.6) }, o3: { fat: .04 * k * sin(br - 2.5) } }, pods: n => ({ x: 3 * k * sin(br + n * 1.7), y: 4 * k * sin(br * 1 + n * 2.3), r: .02 * k * sin(br + n * 2.9) }),
        mother: { chain: [.022 * sin(a - .9) + .012 * sin(b - 1), .016 * sin(a - 1.3) + .01 * sin(b - 1.5), .016 * sin(a - 1.7) + .01 * sin(b - 2), .014 * sin(a - 2.1) + .008 * sin(b - 2.4), .04 * sin(a - 2.7) + .012 * sin(b - 3)].map(v => v * k),
            legs: n => { const i = +n[1], f = n[0] === 'b' ? .7 : 0, z = d => k * (.05 * sin(a - 2 - i * .35 - f - d) + .045 * sin(b - 1.4 - i * .5 - f - d)); return [z(0), z(.8), z(1.5)]; }, feeler: i => k * (.035 * sin(a - 3 - i * .4) + .015 * sin(b - i * .5)), jaws: .03 * k * (1 + sin(a - 1)), throat: 0, eyes: [0, 0, 0] } };
}
const min1 = x => Math.min(1, x);
// ---- walk: a wave runs back along each side, three of the four strong ones always stand, the other side half a step behind
const V = 3, CY = 16, STEP = V / u, DUTY = .75, ORDER = { s1: 0, t1: .125, s2: .25, t2: .375, s3: .5, t3: .625, s4: .75, f1: .5, f2: .75, f3: 1, f4: 1.25 };
function feetAt(f) { const o = {}; for (const k in ORDER) o[k] = gait(f / CY - ORDER[k], DUTY, STEP * CY, k[0] === 's' ? 38 : 34, .66); return o; }
function walkPose(f) { const s = alive(TAU * f / 48, TAU * f / 16, TAU * f / 48 + 1, 1); s.feet = feetAt(f); s.mother.eyes = [max(lid(f, 30), lid(f, 77)), max(lid(f, 33), lid(f, 79)), max(lid(f, 34), lid(f, 81))]; return s; }
const put = (G, s, x, y, k) => R.stamp(G, () => creature(s), BOX, ...C0, x, y, k);
async function walk() {
    const Z = 5 / 3, N = 96, W = 880, H = 560, cx = 312 * Z, gy = 288 * Z, px = V * Z, span = N * V, floor = R.floorLoop(span, H, R.seam(span, H / Z, 642), 642, Z);
    await R.film('hangbrood_walk', N, W, H, (G, f) => { const s = f * px; for (let x = s % floor.width - floor.width; x < W; x += floor.width) G.drawImage(floor, x, 0); R.shade(G, cx + 20, gy - 2, 158 * Z, 17 * Z); R.player(G, 48 * Z, gy + 6 * Z, Z, { face: -1, walk: f / 16, stride: V * 8 }); put(G, walkPose(f), cx, gy, u * Z); }, { loss: +process.env.LOSS || 105, hold: +process.env.HOLD || 78, colors: 200 });
}
// ---- a pod on its own, with its contour
const PD = S.POD, PP = { s: 1.2, pad: 20 }, pf = KN.frame(PD.x, PD.y, PD.a), inPod = (l, s) => pf(l * PD.L, s * PD.R); let FREE;
function bake() { const b = [PD.x - 110, PD.y - PD.L - 50, 220, PD.L + 100], cv = createCanvas(b[2] * PP.s, b[3] * PP.s); R.stamp(cv.getContext('2d'), () => R.put('pod', 0), b, b[0], b[1], 0, 0, PP.s); FREE = { im: cv, x: b[0], y: b[1], w: b[2], h: b[3] }; }
function pod(g, x, y, k, ang, at, sx = 1, sy = 1, clip) { const p = inPod(at, 0); g.save(); g.translate(x, y); g.scale(sx, sy); g.rotate(ang - PD.a); g.scale(k, k); g.translate(-p[0], -p[1]); if (clip) clip(g); g.imageSmoothingQuality = 'high'; g.drawImage(FREE.im, FREE.x, FREE.y, FREE.w, FREE.h); g.restore(); }
const CRACKS = [[[1.0, 0], [.84, .16], [.72, -.14], [.56, .14], [.4, -.1], [.22, .06]], [[.84, .16], [.78, .4], [.66, .56]], [[.72, -.14], [.66, -.46], [.7, -.72]], [[.56, .14], [.46, .5], [.5, .84]], [[.4, -.1], [.3, -.5], [.34, -.86]]];
const DIRT = ['#3b3027', '#57483a', '#6b5947'];
function dirt(g, x, y, r, front) { for (let i = 0; i < 11; i++) { const a = i / 11 * TAU + .2, dx = cos(a) * r, dy = sin(a) * r * .34; if ((dy > 0) !== front) continue; const q = 5.5 + 3.5 * abs(sin(i * 2.7)), p = []; for (let j = 0; j < 6; j++) { const b = j / 6 * TAU + i; p.push([x + dx + cos(b) * q * (1 + .2 * sin(i * 5 + j * 3)), y + dy + sin(b) * q * .72]); } const P = K.path(p); g.fillStyle = DIRT[i % 3]; g.fill(P); g.strokeStyle = '#181614'; g.lineWidth = 2; g.stroke(P); } }
function bits(g, x, y, t, n, reach, cols, up = 60, size = 4.5, round = false) { if (t <= 0 || t >= 1) return; for (let i = 0; i < n; i++) { const a = (i + .5) / n * PI + .35 * sin(i * 4.1), d = reach * (.55 + .45 * abs(sin(i * 2.3))) * easeOut(t), h = up * (.6 + .4 * abs(cos(i * 3.1))) * 4 * t * (1 - t) * sin(a), q = size * (1 - t * .6) * (.7 + .5 * abs(sin(i * 1.7))), X = x - cos(a) * d, Y = y - h + 6 * sin(i * 9), r = t * 5 + i; g.beginPath(); if (round) g.ellipse(X, Y, q, q * (.85 + .3 * t), 0, 0, 7); else for (let j = 0; j < 4; j++) g.lineTo(X + cos(r + j * PI / 2) * q * (j % 2 ? .7 : 1.1), Y + sin(r + j * PI / 2) * q * (j % 2 ? .7 : 1.1)); g.closePath(); g.fillStyle = cols[i % cols.length]; g.strokeStyle = '#181614'; g.lineWidth = 1.8; g.fill(); g.stroke(); } }
// ---- clutch
const CN = 136, P = [{ c: 'o1', fire: 25, to: [302, 46], spin: 1 }, { c: 'o2', fire: 29, to: [-290, 92], spin: -1 }]; for (const p of P) { p.down = p.fire + 13; p.shake = p.down + 20; p.open = p.shake + 40; p.size = S.holes[p.c].w / 216 * 1.12; }
function clutchPose(f) {
    const N = CN, sw = track([[7, 0], [22, 1], [25, 1], [28, -.5, 'out3'], [33, .3], [39, -.12], [46, 0]], f), rip = track([[7, 0], [14, 1], [24, 1], [31, 0]], f), more = [{ x: 1280, y: 560, r: 430, k: .06 * sw }];
    // the pods can be followed from the wound up to the openings as swellings under the shell
    const go = (a, b, from, to, r) => { const t = ease((f - from) / (to - from)), k = track([[from - 3, 0], [from + 3, .2], [to, .24], [to + 2, -.06, 'out3'], [to + 8, .05], [to + 14, 0]], f); more.push({ x: a[0] + (b[0] - a[0]) * t, y: a[1] + (b[1] - a[1]) * t, r, k }); }; go([1260, 470], [1462, 268], 9, P[0].fire, 150); go([980, 560], [868, 400], 12, P[1].fire, 130);
    const s = alive(TAU * f * 3 / N, TAU * f * 6 / N, TAU * f * 3 / N, .75, more), w0 = s.warp; s.warp = (x, y) => { const d = w0(x, y), h = clamp((1060 - y) / 700); return [d[0] + 5 * rip * h * sin(y / 95 + f * .95), d[1] + 5 * rip * h * sin(x / 130 + f * .8) + 20 * max(0, sw) * (1 - h) * clamp((1000 - y) / 300)]; };
    for (const p of P) { const q = s.holes[p.c], t = f - p.fire; q.open = track([[8, 0], [p.fire - 8, .22], [p.fire - 2, .62], [p.fire, 1.05], [p.fire + 3, 1.12], [p.fire + 8, .78], [p.fire + 13, .86], [p.fire + 30, 0]], f); q.fat += track([[8, 0], [p.fire - 3, .17], [p.fire - 1, .2], [p.fire + 2, -.05, 'out3'], [p.fire + 7, .04], [p.fire + 14, 0]], f); if (f > 8 && t < 0) q.push = track([[8, 0], [p.fire - 5, .5], [p.fire - 2, .62], [p.fire - 1, .58], [p.fire, 1, 'in']], f); }
    s.holes.o3.fat += .08 * rip; s.holes.o3.open = .12 * rip;
    const pd = s.pods; s.pods = n => { const o = pd(n); o.x += 4 * rip * sin(f * 1.1 + n * 2); o.y += -16 * max(0, sw) + 4 * rip * sin(f * 1.3 + n); if (n === 5) { const up = ease((f - 7) / 9), gr = ease((f - 76) / 46); if (f < 60) { o.x += 165 * up; o.y -= 105 * up; o.r += .3 * up; o.s = 1 - .15 * up; } else { o.y += 240 * (1 - gr); o.x += 20 * (1 - gr); o.s = .8 + .2 * gr; } } return o; };
    const jolt = track([[8, 0], [22, .05], [26, -.05, 'out3'], [32, .03], [40, 0]], f), m = s.mother, lg = m.legs; m.chain = m.chain.map((v, i) => v + jolt * [.9, .5, .5, .4, .9][i]); m.legs = n => { const d = track([[10, 0], [24, .06], [28, -.07, 'out3'], [35, .04], [46, 0]], f - +n[1] * .5); return lg(n).map((v, i) => v - d * (1 + i * .5)); }; m.eyes = [max(track([[9, 0], [14, .75], [24, .8], [27, 0]], f), lid(f, 96)), max(track([[9, 0], [14, .9], [24, .9], [27, 0]], f), lid(f, 98)), max(track([[9, 0], [14, .9], [24, .9], [27, 0]], f), lid(f, 99))]; m.jaws += track([[9, 0], [21, .18], [26, .32], [36, 0]], f);
    return s;
}
async function clutch() {
    const Z = 1.5, W = 850, HH = 436, floor = R.floorPatch(W * Z, HH * Z, 540, 330, Z), cx = 438, gy = 300, reap = await R.loadImage(R.ROOT + 'art/enemies/reaperclaw/walk.png');
    await R.film('hangbrood_clutch', CN, W * Z, HH * Z, (G, f) => {
        G.drawImage(floor, 0, 0); G.save(); G.scale(Z, Z); const g = G; g.imageSmoothingQuality = 'high'; g.lineJoin = 'round';
        const things = [{ y: gy, draw() { R.shade(g, cx + 12, gy - 1, 162, 18); g.save(); g.setTransform(1, 0, 0, 1, 0, 0); g.restore(); STAMP(g, clutchPose(f), cx, gy, Z); } }, { y: gy - 62, draw() { R.player(g, 42, gy - 62, 1); } }], air = [];
        for (const p of P) { const x = cx + p.to[0], y = gy + p.to[1], h = S.holes[p.c], from = world([h.x + cos(h.a) * (h.h * .3 + .45 * PD.L * p.size), h.y + sin(h.a) * (h.h * .3 + .45 * PD.L * p.size)], cx, gy), g1 = -PI / 2 + TAU * p.spin; if (f < p.fire) continue;
            if (f < p.down) { const t = (f - p.fire + .1) / (p.down - p.fire), X = from[0] + (x - from[0]) * t, h0 = y - 14 - from[1], Y = from[1] + h0 * t - 4 * 62 * t * (1 - t) - h0 * t * (1 - t) * .9; air.push(() => { R.shade(g, X, y + (1 - t) * (gy - y), 10 + 14 * t, 4 + 4 * t, .3); pod(g, X, Y, u * (p.size + (1.08 - p.size) * t), h.a + (g1 - h.a) * (t * .85 + .15 * t * t), .45); }); continue; }
            const t = f - p.down, hit = exp(-t / 3.2) * cos(t * 1.15), sz = 1.08 + .17 * ease(t / 24), q = f - p.shake, sk = q < 0 ? 0 : q < 40 ? (.35 + .65 * q / 40) * abs(sin(q * PI / 20)) ** .6 : 0, o = f - p.open, wob = sk * .11 * sin(q * 2.1), puff = 1 + sk * .03 * sin(q * 4.2);
            things.push({ y, draw() {
                R.shade(g, x, y + 2, 28 * sz + (o > 0 ? 40 * easeOut(o / 8) : 0), 9 * sz + (o > 0 ? 6 * easeOut(o / 8) : 0)); dirt(g, x, y + 2, 25 * Math.min(1.25, easeOut((t + 1.5) / 5) * sz), false); const k = u * sz;
                if (o < 0) { g.save(); g.beginPath(); g.rect(x - 90, y - 200, 180, 206); g.clip(); pod(g, x + wob * 20, y + 9, k, -PI / 2 + wob, .1, (1 + .28 * hit) * puff, (1 - .24 * hit) / puff);
                    const show = clamp(q / 36); if (show > 0) { g.save(); g.translate(x + wob * 20, y + 9); g.scale((1 + .28 * hit) * puff, (1 - .24 * hit) / puff); g.rotate(wob); g.scale(k, k); const c0 = inPod(.1, 0); g.translate(-c0[0], -c0[1]); g.lineJoin = g.lineCap = 'round'; CRACKS.forEach((c, i) => { const n = clamp(show * 2.2 - i * .4) * (c.length - 1); if (n <= 0) return; g.beginPath(); g.moveTo(...inPod(...c[0])); for (let j = 1; j <= Math.ceil(n); j++) { const e = Math.min(1, n - j + 1), A0 = c[j - 1], B0 = c[j]; g.lineTo(...inPod(A0[0] + (B0[0] - A0[0]) * e, A0[1] + (B0[1] - A0[1]) * e)); } g.strokeStyle = '#181614'; g.lineWidth = 12; g.stroke(); }); g.restore(); } g.restore(); }
                else { const ri = easeOut((o + 1) / 9), z = .42 + .58 * ri + .05 * R.ring(o, 6, 1, 8, 5), cell = f % 16, hw = 162 * z, hh = 204 * z;
                    g.save(); g.beginPath(); g.rect(x - 200, y - 400, 400, 404); g.clip(); g.drawImage(reap, cell * 324, 0, 324, 408, x - hw * .60, y + 4 - hh * .92 + (1 - ri) * 60, hw, hh); g.restore();
                    for (const e of [-1, 1]) { const fall = easeIn(o / 9) * .25 + .75 * ease(o / 9), ang = -PI / 2 + e * (.12 + 1.02 * fall); g.save(); g.beginPath(); g.rect(x - 200, y - 400, 400, 406 + 26 * fall); g.clip(); pod(g, x + e * (5 + 20 * fall), y + 8, k * (1 - .18 * fall), ang, .12, 1, 1, g => { const far = e * 3, pts = [[1.6, 0], [1.0, 0], [.84, .16], [.72, -.14], [.56, .14], [.4, -.1], [.22, .06], [-.6, 0], [-.6, far], [1.6, far]]; g.beginPath(); pts.forEach(q => g.lineTo(...inPod(...q))); g.closePath(); g.clip(); }); g.restore(); } }
                dirt(g, x, y + 2, 25 * Math.min(1.25, easeOut((t + 1.5) / 5) * sz), true); bits(g, x, y, (t + 1) / 9, 9, 52, DIRT, 34); bits(g, x, y - 40, (o + 1) / 11, 12, 84, ['#d8bf90', '#b38d58', '#f7eed9', '#e9dab8'], 66, 6); } }); }
        things.sort((p, q) => p.y - q.y).forEach(t => t.draw()); air.forEach(t => t()); G.restore();
    }, { loss: +process.env.LOSS || 125, hold: +process.env.HOLD || 94, colors: 200 });
}
// stamp takes frame pixels; the scene is drawn in world units
function STAMP(g, s, x, y, Z) { g.save(); g.setTransform(1, 0, 0, 1, 0, 0); if (process.env.DRAFT) { const c = createCanvas(DW, DH); put(c.getContext('2d'), s, x * Z, y * Z, u * Z); g.restore(); g.save(); g.scale(1 / Z, 1 / Z); g.drawImage(c, 0, 0); } else put(g, s, x * Z, y * Z, u * Z); g.restore(); }
const DW = 1300, DH = 680;
// ---- spit
const SN = 70, on = 9, go = 17, fire = 18, land = on + 18, rad = 110;
function spitPose(f) {
    const N = SN, s = alive(TAU * f * 2 / N, TAU * f * 4 / N, TAU * f * 2 / N, .75), E = (k0, k1, set) => track([[on - 2, 0], [go - 3, k0], [go - 1, k0 * 1.08], [go + 1, k1, 'out3'], [go + 4, k1 * .9], [go + 11, set], [go + 20, 0]], f), w0 = s.warp, lean = E(1, -1, .2), m = s.mother;
    s.warp = (x, y) => { const d = w0(x, y), h = clamp((1080 - y) / 800); return [d[0] + lean * 30 * h, d[1] - (lean > 0 ? lean * 6 : -lean * 9) * h]; };
    const add = [[.1, -.03, .02], [.08, -.04, .015], [.08, -.04, .015], [.06, -.02, .02], [-.06, .3, -.05]]; m.chain = m.chain.map((v, i) => v + E(...add[i])); m.x = E(10, -14, 2); m.y = E(-8, 6, 2); m.pull = track([[go - 1, 0], [go + 1, 34, 'out3'], [go + 5, 22], [go + 14, 0]], f);
    m.throat = track([[on, 0], [go - 2, 1], [go - 1, 1.08], [go + 1, .5, 'out3'], [go + 5, 0]], f) + (f > on + 3 && f < go ? .04 * sin(f * 2.2) : 0); m.jaws += track([[go - 6, 0], [go - 2, .14], [go, .66, 'out3'], [go + 3, .55], [go + 10, 0]], f);
    const lg = m.legs; m.legs = n => { const d = track([[on - 2, 0], [go - 3, .16], [go - 1, .18], [go + 2, -.19, 'out3'], [go + 7, .09], [go + 12, -.05], [go + 18, 0]], f - 1 - +n[1] * .5 - (n[0] === 'b')); return lg(n).map((v, i) => v - d * (i ? .7 : 1)); }; const fe = m.feeler; m.feeler = i => fe(i) - track([[on - 2, 0], [go - 3, .07], [go + 1, -.12, 'out3'], [go + 6, .05], [go + 14, 0]], f - 1 - i * .5);
    m.eyes = [max(track([[go - 2, 0], [go, .7], [go + 2, .7], [go + 5, 0]], f), lid(f, 54)), max(track([[go - 2, 0], [go, .9], [go + 2, .9], [go + 5, 0]], f), lid(f, 56)), lid(f, 57)]; m.kind = KIND; return s;
}
const { spill, glob, splash } = require('./spill.cjs'), KIND = process.env.KIND || 'b';
async function spit() {
    const Z = 1.5, W = 716, HH = 440, floor = R.floorPatch(W * Z, HH * Z, 1020, 1040, Z), cx = 506, gy = 282, home = [132, gy + 32], away = [112, gy - 98];
    await R.film('hangbrood_spit', SN, W * Z, HH * Z, (G, f) => {
        const g = G; G.drawImage(floor, 0, 0); G.save(); G.scale(Z, Z); g.imageSmoothingQuality = 'high'; if (MOUTH === undefined) { put(createCanvas(8, 8).getContext('2d'), spitPose(fire), 0, 0, .1); MOUTH = last.mouth.slice(); }
        if (f >= on && f < land) { const k = (f - on + 1) / (land - on); R.mark(g, R.discPath(...home, rad), e => R.discPath(...home, rad * e), k, 1); } const gone = f - land;
        const k = track([[on + 5, 0], [on + 12, 1, 'lin'], [46, 1], [64, 0]], f), me = [home[0] + (away[0] - home[0]) * k, home[1] + (away[1] - home[1]) * k], run = f > on + 5 && f <= on + 12 ? f / 6 : f > 46 && f < 64 ? f / 9 : null, bot = () => R.player(g, ...me, 1, { walk: run, stride: 10 });
        spill[KIND](g, ...home, gone);
        const body = () => { R.shade(g, cx + 12, gy - 1, 160, 18); STAMP(g, spitPose(f), cx, gy, Z); }; if (me[1] < gy) { bot(); body(); } else { body(); bot(); }
        if (f >= fire && f < land) { const from = world(MOUTH, cx, gy), t = (f - fire + .25) / (land - fire + .1), Q = t => [from[0] + (home[0] - from[0]) * t, from[1] + (home[1] - from[1]) * t - 4 * 58 * t * (1 - t)], [x, y] = Q(t), [x1, y1] = Q(t + .02), an = Math.atan2(y1 - y, x1 - x);
            R.shade(g, x, home[1] + (gy - home[1]) * (1 - t), 12 + 8 * t, 5 + 3 * t, .3); glob(KIND, g, x, y, an, f - fire, [.1, .18, .26, .34].filter(d => t > d).map(d => Q(t - d))); }
        splash(KIND, g, ...home, gone); G.restore();
    }, { loss: +process.env.LOSS || 60, hold: +process.env.HOLD || 45, colors: 200 });
}
let MOUTH;
module.exports = { walkPose, clutchPose, spitPose, feetAt, STEP, CN, SN, bake };
if (require.main === module) (async () => { await R.load(); bake(); await ({ walk, clutch, spit })[process.argv[2]](); })();
