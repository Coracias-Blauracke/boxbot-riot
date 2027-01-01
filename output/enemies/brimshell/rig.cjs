// Sprites that turn about joints, a soft warp, the scene and the GIF. All creature numbers are drawing units (du).
const fs = require('node:fs'), path = require('node:path'), { execFileSync } = require('node:child_process');
const { createCanvas, loadImage } = require('@napi-rs/canvas'), K = require('./kit.cjs'), { begin, ctx, S } = K;
const Q = .75, { sin, cos, PI } = Math;
// ---- matrices [a b c d e f]
const I = [1, 0, 0, 1, 0, 0];
const mul = (m, n) => [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]];
const at = (m, x, y) => [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]];
const shift = (x, y) => [1, 0, 0, 1, x, y];
const turn = (x, y, a, sx = 1, sy = sx) => mul([cos(a), sin(a), -sin(a), cos(a), x, y], [sx, 0, 0, sy, -sx * x, -sy * y]);
// Scale along a direction about a point.
const along = (x, y, a, sl, sw) => mul(mul([cos(a), sin(a), -sin(a), cos(a), x, y], [sl, 0, 0, sw, 0, 0]), mul([cos(a), -sin(a), sin(a), cos(a), 0, 0], shift(-x, -y)));
// Takes the bone p0-p1 to q0-q1; the width stays.
function bone(p0, p1, q0, q1) {
    const a = Math.atan2(p1[1] - p0[1], p1[0] - p0[0]), b = Math.atan2(q1[1] - q0[1], q1[0] - q0[0]), k = Math.hypot(q1[0] - q0[0], q1[1] - q0[1]) / Math.hypot(p1[0] - p0[0], p1[1] - p0[1]);
    return mul([cos(b), sin(b), -sin(b), cos(b), q0[0], q0[1]], mul([k, 0, 0, 1, 0, 0], mul([cos(a), -sin(a), sin(a), cos(a), 0, 0], shift(-p0[0], -p0[1]))));
}
// Knee between a hip and a foot, bent to the side of the rest pose. Stretches evenly past the full reach.
function knee(h, f, l1, l2, side) {
    let d = Math.hypot(f[0] - h[0], f[1] - h[1]), k = 1; const most = (l1 + l2) * .995; if (d > most) { k = d / most; }
    const a = l1 * k, b = l2 * k, u = (a * a - b * b + d * d) / (2 * d), v = Math.sqrt(Math.max(0, a * a - u * u)) * side, x = (f[0] - h[0]) / d, y = (f[1] - h[1]) / d;
    return { p: [h[0] + x * u - y * v, h[1] + y * u + x * v], k };
}
const sideOf = (h, j, f) => Math.sign((f[0] - h[0]) * (j[1] - h[1]) - (f[1] - h[1]) * (j[0] - h[0])) || 1;
function shrink(i, w, h) { let c = i; w = Math.max(1, Math.round(w)); h = Math.max(1, Math.round(h)); while (c.width > w * 2) { const n = createCanvas(Math.ceil(c.width / 2), Math.ceil(c.height / 2)), q = n.getContext('2d'); q.imageSmoothingQuality = 'high'; q.drawImage(c, 0, 0, n.width, n.height); c = n; } const n = createCanvas(w, h), q = n.getContext('2d'); q.imageSmoothingQuality = 'high'; q.drawImage(c, 0, 0, w, h); return n; }
// ---- sprites. o.outline bakes the heavy contour in, for things that leave the body.
const OX = 400, OY = 400, BW = 2800, BH = 2300;
let sheet = null; // one big sheet for every sprite: a new one each time fills the memory
function spr(fn, o = {}) {
    const big = sheet ||= begin(BW, BH), G0 = ctx(); G0.save(); G0.setTransform(1, 0, 0, 1, 0, 0); G0.clearRect(0, 0, BW * S, BH * S); G0.restore(); G0.save(); G0.translate(OX, OY); fn(); G0.restore();
    const s8 = createCanvas(BW / 4, BH / 4), g8 = s8.getContext('2d'); g8.drawImage(big, 0, 0, BW / 4, BH / 4); const d = g8.getImageData(0, 0, BW / 4, BH / 4).data;
    let x0 = 1e9, y0 = 1e9, x1 = -1, y1 = -1; for (let y = 0; y < BH / 4; y++) for (let x = 0; x < BW / 4; x++) if (d[(y * BW / 4 + x) * 4 + 3]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    x0 = (x0 - 4) * 4; y0 = (y0 - 4) * 4; const w = (x1 + 5) * 4 - x0, h = (y1 + 5) * 4 - y0;
    let cut = createCanvas(w * S, h * S); cut.getContext('2d').drawImage(big, -x0 * S, -y0 * S); if (o.outline) cut = contour(cut, o.outline * S);
    const k = o.scale || Q, im = shrink(cut, w * k, h * k), sil = createCanvas(im.width, im.height), g = sil.getContext('2d'); g.drawImage(im, 0, 0); g.globalCompositeOperation = 'source-in'; g.fillStyle = '#1b1512'; g.fillRect(0, 0, im.width, im.height);
    return { im, sil, x: x0 - OX, y: y0 - OY, w, h };
}
function contour(cv, r) {
    const o = createCanvas(cv.width, cv.height), g = o.getContext('2d'); for (let i = 0; i < 20; i++) g.drawImage(cv, r * cos(i * PI / 10), r * sin(i * PI / 10));
    g.globalCompositeOperation = 'source-in'; g.fillStyle = K.ink; g.fillRect(0, 0, o.width, o.height); g.globalCompositeOperation = 'source-over'; g.drawImage(cv, 0, 0); return o;
}
// ---- a layer: a canvas whose top left is (x0, y0) du
function layer(x0, y0, w, h) {
    const cv = createCanvas(Math.round(w * Q), Math.round(h * Q)), g = cv.getContext('2d'); g.imageSmoothingQuality = 'high'; const base = [Q, 0, 0, Q, -x0 * Q, -y0 * Q], L = { cv, g, x0, y0, w, h };
    L.set = m => { const t = mul(base, m); g.setTransform(t[0], t[1], t[2], t[3], t[4], t[5]); };
    L.put = (s, m = I, cast = 0) => {
        if (cast) { g.globalCompositeOperation = 'source-atop'; g.globalAlpha = .55; L.set(mul(shift(cast * .7, cast), m)); g.drawImage(s.sil, s.x, s.y, s.w, s.h); g.globalCompositeOperation = 'source-over'; g.globalAlpha = 1; }
        L.set(m); g.drawImage(s.im, s.x, s.y, s.w, s.h);
    };
    L.over = (o, m = I) => { L.set(m); g.drawImage(o.cv, o.x0, o.y0, o.w, o.h); };
    return L;
}
// Moves every pixel of a layer by fn(x, y) du, which has to be smooth.
function warp(L, fn) {
    L.g.setTransform(1, 0, 0, 1, 0, 0); const w = L.cv.width, h = L.cv.height, src = L.g.getImageData(0, 0, w, h), a = src.data, out = L.g.createImageData(w, h), b = out.data, n = 12, gw = Math.ceil(w / n) + 2, gh = Math.ceil(h / n) + 2, fx = new Float32Array(gw * gh), fy = new Float32Array(gw * gh);
    for (let y = 0; y < gh; y++) for (let x = 0; x < gw; x++) { const d = fn(x * n / Q + L.x0, y * n / Q + L.y0); fx[y * gw + x] = d[0] * Q; fy[y * gw + x] = d[1] * Q; }
    for (let y = 0; y < h; y++) { const gy = y / n | 0, v = y / n - gy; for (let x = 0; x < w; x++) {
        const gx = x / n | 0, u = x / n - gx, i = gy * gw + gx, q = (A) => (A[i] * (1 - u) + A[i + 1] * u) * (1 - v) + (A[i + gw] * (1 - u) + A[i + gw + 1] * u) * v;
        const sx = x - q(fx), sy = y - q(fy), ix = Math.floor(sx), iy = Math.floor(sy); if (ix < 0 || iy < 0 || ix >= w - 1 || iy >= h - 1) continue;
        const r = sx - ix, s = sy - iy, j = (iy * w + ix) * 4, w0 = (1 - r) * (1 - s) * a[j + 3], w1 = r * (1 - s) * a[j + 7], w2 = (1 - r) * s * a[j + w * 4 + 3], w3 = r * s * a[j + w * 4 + 7], t = w0 + w1 + w2 + w3; if (!t) continue;
        const o = (y * w + x) * 4; for (let c = 0; c < 3; c++) b[o + c] = (a[j + c] * w0 + a[j + 4 + c] * w1 + a[j + w * 4 + c] * w2 + a[j + w * 4 + 4 + c] * w3) / t; b[o + 3] = t;
    } }
    L.g.setTransform(1, 0, 0, 1, 0, 0); L.g.clearRect(0, 0, w, h); L.g.putImageData(out, 0, 0); return L;
}
// ---- time
const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const ease = x => { x = clamp(x); return x * x * (3 - 2 * x); }, easeIn = x => clamp(x) ** 3, easeOut = x => 1 - (1 - clamp(x)) ** 3;
// keys: [frame, value, how it arrives]
function keys(f, list) { if (f <= list[0][0]) return list[0][1]; for (let i = 1; i < list.length; i++) if (f <= list[i][0]) { const [a, u] = list[i - 1], [b, v, e] = list[i]; return u + (v - u) * (e || ease)((f - a) / (b - a)); } return list[list.length - 1][1]; }
// Damped ring after frame f0.
const ring = (f, f0, period, decay) => f < f0 ? 0 : sin(2 * PI * (f - f0) / period) * Math.exp(-(f - f0) / decay);
// One step. phase 0..1; on the ground for `duty` of it, moving by `len` against the travel (to +x). Returns [dx, lift 0..1, planted].
function step(p, duty, len) { p = ((p % 1) + 1) % 1; if (p < duty) return [-len / 2 + len * p / duty, 0, true]; const s = (p - duty) / (1 - duty), e = s * s * (3 - 2 * s); return [len / 2 - len * (e * .75 + s * .25), sin(PI * Math.pow(s, .85)), false]; }
// ---- scene
const RED = { dark: '94,31,34', full: '211,70,72', light: '#F0A08F', line: '#181614' };
function disc(g, x, y, r, k, a = 1) {
    const big = clamp(1 - (r - 70) / 200, .5, 1); g.save(); g.globalAlpha = a; const c = q => { g.beginPath(); g.arc(x, y, q, 0, 7); };
    g.strokeStyle = RED.line; g.lineWidth = 7; c(r); g.stroke(); g.fillStyle = `rgba(${RED.dark},${.56 * big})`; c(r); g.fill(); if (k > 0) { g.fillStyle = `rgba(${RED.full},${.66 * big})`; c(r * k); g.fill(); } g.strokeStyle = RED.light; g.lineWidth = 3.6; c(r); g.stroke(); g.restore();
}
const shadow = (g, x, y, a, b, al = .36) => { g.fillStyle = `rgba(0,0,0,${al})`; g.beginPath(); g.ellipse(x, y, a, b, 0, 0, 7); g.fill(); };
async function assets(G) {
    const sharp = require('sharp'), trimmed = async f => loadImage(await sharp(f).trim({ threshold: 10 }).png().toBuffer());
    let body = await trimmed('output/robot_base/empty_base.png'), foot = await trimmed('output/robot_base/foot.png');
    const bh = 60, by = -14, fw = 22, sp = 22, fy = 28, fh = fw * foot.height / foot.width, bw = bh * body.width / body.height; body = shrink(body, bw * G * 2, bh * G * 2); foot = shrink(foot, fw * G * 2, fh * G * 2);
    // walk: a phase in turns, or null to stand
    const bot = (g, x, y, walk = null, lean = 0) => { const o = y - (fy + fh * .35), t = walk === null ? 0 : walk * 2 * PI, on = walk === null ? 0 : 1; shadow(g, x, y, 24, 5); for (const i of [0, 1]) { const q = t + i * PI; g.drawImage(foot, x - (i - .5) * sp * (on ? .7 : 1) + on * 8 * cos(q) - fw / 2, o + fy - fh / 2 - on * 7 * Math.max(0, sin(q)), fw, fh); }
        g.save(); g.translate(x, o + by - on * 2.5 * Math.abs(sin(t))); g.rotate(lean); g.scale(-1, 1); g.drawImage(body, -bw / 2, -bh / 2, bw, bh); g.restore(); };
    const floor = await loadImage('art/floors/sandstone/floor.png');
    const still = (x, y, w, h) => { const c = createCanvas(Math.round(w * G), Math.round(h * G)), q = c.getContext('2d'); q.imageSmoothingQuality = 'high'; q.drawImage(floor, x * 2, y * 2, w * 2, h * 2, 0, 0, c.width, c.height); return c; };
    // A piece of floor that repeats every w units: the cheapest seam through an overlap, no blur.
    const loop = (x, y, w, h, lap = 90) => {
        const A = still(x, y, w, h), B = still(x + w, y, lap, h), W = A.width, H = A.height, L = B.width, a = A.getContext('2d').getImageData(0, 0, W, H), b = B.getContext('2d').getImageData(0, 0, L, H), D = a.data, E = b.data, cost = new Float32Array(L * H), from = new Int8Array(L * H);
        for (let j = 0; j < H; j++) for (let i = 0; i < L; i++) { const p = (j * W + i) * 4, q = (j * L + i) * 4; let e = 0; for (let c = 0; c < 3; c++) e += (D[p + c] - E[q + c]) ** 2; e += i < 3 || i > L - 4 ? 1e5 : 0; if (j) { let m = 1e18, mi = 0; for (let s = -1; s < 2; s++) { const u = i + s; if (u < 0 || u >= L) continue; const v = cost[(j - 1) * L + u]; if (v < m) { m = v; mi = s; } } e += m; from[j * L + i] = mi; } cost[j * L + i] = e; }
        let i = 0, m = 1e18; for (let u = 0; u < L; u++) if (cost[(H - 1) * L + u] < m) { m = cost[(H - 1) * L + u]; i = u; }
        // left of the seam stands what follows the right edge; it turns into the piece's own floor over a few pixels
        for (let j = H - 1; j >= 0; j--) { for (let u = 0; u < L; u++) { const k = clamp((u - i) / 10 + .5), p = (j * W + u) * 4, q = (j * L + u) * 4; for (let c = 0; c < 3; c++) D[p + c] = E[q + c] * (1 - k) + D[p + c] * k; } i += from[j * L + i]; }
        A.getContext('2d').putImageData(a, 0, 0); return A; };
    return { bot, still, loop, loadImage };
}
// One palette for the whole clip and no dithering: nothing flickers.
async function gif(name, n, draw, o = {}) {
    const dir = path.join('.godot/brimshell/frames', name); fs.rmSync(dir, { recursive: true, force: true }); fs.mkdirSync(dir, { recursive: true }); const list = o.only || Array.from({ length: n }, (_, i) => i);
    for (const f of list) { const cv = draw(f); fs.writeFileSync(path.join(dir, String(f).padStart(3, '0') + '.png'), cv.toBuffer('image/png')); }
    if (o.only) return;
    const out = path.join(__dirname, name.replace(/^[a-z]+_/, '') + '.gif'), ff = a => execFileSync('ffmpeg', ['-loglevel', 'error', '-y', ...a]);
    const e = await require('./gif_encode.cjs').encode(dir, out, o.loss || 60, o.hold || 60, o.colors || 255);
    const cols = o.cols || 6; ff(['-framerate', '20', '-i', path.join(dir, '%03d.png'), '-vf', `scale=${Math.floor(1980 / cols)}:-1,tile=${cols}x${Math.ceil(n / cols)}:padding=3`, '-frames:v', '1', path.join('.godot/brimshell', 'sheet_' + name + '.png')]);
    console.log(name, n, 'frames', (fs.statSync(out).size / 1e6).toFixed(2), 'MB');
}
module.exports = { Q, I, mul, at, shift, turn, along, bone, knee, sideOf, shrink, spr, contour, layer, warp, clamp, ease, easeIn, easeOut, keys, ring, step, disc, shadow, assets, gif, createCanvas, loadImage };
