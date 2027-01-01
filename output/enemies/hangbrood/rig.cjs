// Moving the layers, the floor, the red marks, dust, and writing GIFs.
const fs = require('node:fs'), { createCanvas, loadImage, Path2D } = require('@napi-rs/canvas'), { execFileSync } = require('node:child_process');
const K = require('./kit.cjs'), { layers, ink } = K, { sin, cos, PI, hypot, atan2, max, min, abs } = Math;
const T = 2 * PI, ROOT = require('node:path').resolve(__dirname, '../../..').replace(/\\/g, '/') + '/';
const clamp = (v, a = 0, b = 1) => max(a, min(b, v)), lerp = (a, b, t) => a + (b - a) * t;
const ease = { io: t => t * t * (3 - 2 * t), in: t => t * t, in3: t => t * t * t, out: t => 1 - (1 - t) ** 2, out3: t => 1 - (1 - t) ** 3, lin: t => t, back: t => { const c = 1.9; return 1 + (c + 1) * (t - 1) ** 3 + c * (t - 1) ** 2; } };
// Keys: [[frame, value, ease into it], ...]. Values are numbers or objects of numbers.
function track(keys, f) {
    if (f <= keys[0][0]) return keys[0][1]; for (let i = 1; i < keys.length; i++) if (f <= keys[i][0]) { const [a, u] = keys[i - 1], [b, v, e] = keys[i], t = ease[e || 'io']((f - a) / (b - a)); return mix(u, v, t); }
    return keys[keys.length - 1][1];
}
const mix = (u, v, t) => typeof u === 'number' ? lerp(u, v, t) : Object.fromEntries(Object.keys({ ...u, ...v }).map(k => [k, mix(u[k] ?? 0, v[k] ?? 0, t)]));
// A spring after a knock at frame `at`: dies away.
const ring = (f, at, amp, period, life) => f < at ? 0 : amp * sin(T * (f - at) / period) * Math.exp(-(f - at) / life);
const kick = (f, at, amp, life) => f < at ? 0 : amp * Math.exp(-(f - at) / life);
let g, Q;
const stats = { stretch: {}, slide: {} };
function put(name, shade = 16) {
    const l = layers[name]; if (!l) throw Error('no layer ' + name);
    if (shade) { const m = g.getTransform(); g.save(); g.setTransform(m.a, m.b, m.c, m.d, m.e + shade * .7 * Q, m.f + shade * Q); g.globalCompositeOperation = 'source-atop'; g.globalAlpha = .55; g.drawImage(l.sh, l.x, l.y); g.restore(); }
    g.drawImage(l.im, l.x, l.y);
}
// Turn about (x,y), then move.
function at(x, y, o, fn) { g.save(); g.translate(x + (o.x || 0), y + (o.y || 0)); g.rotate(o.r || 0); g.scale(o.sx ?? 1, o.sy ?? 1); g.translate(-x, -y); fn(); g.restore(); }
// Lay a bone drawn from a to b between A and B.
function bone(a, b, A, B, fn, tag) {
    const l = hypot(b[0] - a[0], b[1] - a[1]), L = hypot(B[0] - A[0], B[1] - A[1]), s = L / l; if (tag) { const e = stats.stretch[tag] ||= [9, 0]; e[0] = min(e[0], s); e[1] = max(e[1], s); }
    g.save(); g.translate(A[0], A[1]); g.rotate(atan2(B[1] - A[1], B[0] - A[0])); g.scale(s, 1); g.rotate(-atan2(b[1] - a[1], b[0] - a[0])); g.translate(-a[0], -a[1]); fn(); g.restore();
}
// Two bones, always reaching: past full length both stretch. side: which way the knee points.
function knee(A, B, l1, l2, side) {
    let d = hypot(B[0] - A[0], B[1] - A[1]); const lim = (l1 + l2) * .9985; if (d > lim) { const k = d / lim; l1 *= k; l2 *= k; } if (d < abs(l1 - l2) * 1.02) d = abs(l1 - l2) * 1.02;
    const a = atan2(B[1] - A[1], B[0] - A[0]), c = clamp((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1), q = a + side * Math.acos(c); return [A[0] + cos(q) * l1, A[1] + sin(q) * l1];
}
const dist = (a, b) => hypot(a[0] - b[0], a[1] - b[1]);
const sideOf = (a, k, b) => ((b[0] - a[0]) * (k[1] - a[1]) - (b[1] - a[1]) * (k[0] - a[0])) > 0 ? 1 : -1;
// A leg of two layers at rest hip-knee-tip. Draws it from hip H to tip F.
function leg(rest, names, H, F, o = {}) {
    const [h, k, t] = rest, kn = knee(H, F, dist(h, k), dist(k, t), sideOf(h, k, t));
    const up = () => bone(h, k, H, kn, () => put(names[0], o.shade), names[0]), lo = () => bone(k, t, kn, F, () => put(names[1], o.shade), names[1]);
    if (o.mid) { lo(); o.mid(); up(); } else { up(); lo(); } return kn;
}
// A chain of layers name0..n drawn tip first; turn[i] adds to everything after it.
function chain(name, pts, turn, shade = 6) {
    const m = []; g.save(); pts.forEach((p, i) => { g.translate(p[0], p[1]); g.rotate(turn(i)); g.translate(-p[0], -p[1]); m.push(g.getTransform()); });
    for (let i = pts.length - 1; i >= 0; i--) { g.setTransform(m[i]); put(name + i, shade); } g.restore();
}
const turned = (p, c, o) => { const x = (p[0] - c[0]) * (o.sx ?? 1), y = (p[1] - c[1]) * (o.sy ?? 1), r = o.r || 0; return [c[0] + (o.x || 0) + x * cos(r) - y * sin(r), c[1] + (o.y || 0) + x * sin(r) + y * cos(r)]; };
// Foot in the creature's own frame. It walks left, so a planted foot moves right at the walking speed.
function gait(ph, duty, perCycle, lift, lean = .5) {
    ph = ((ph % 1) + 1) % 1; const st = perCycle * duty; if (ph < duty) return { x: -st * lean + ph * perCycle, y: 0, down: true, u: ph / duty };
    const u = (ph - duty) / (1 - duty), v = perCycle * (1 - duty); // leaves and lands close to the speed of the floor
    const h = u * u * (3 - 2 * u), x = st * (1 - lean) - st * h + .35 * v * (u * (1 - u) ** 2 - u * u * (1 - u)) * 1; return { x, y: -lift * sin(PI * u) ** .8, down: false, u };
}
// Draws a creature with fn, contour included, onto frame G at (px,py) for canvas point (cx,cy). k: frame pixels to a canvas unit. box: canvas units.
function stamp(G, fn, box, cx, cy, px, py, k, contour = 9) {
    const ss = k < .2 ? 4 : 2; Q = k * ss; const w = Math.ceil(box[2] * Q), h = Math.ceil(box[3] * Q), cv = createCanvas(w, h); g = cv.getContext('2d'); g.imageSmoothingQuality = 'high';
    g.scale(Q, Q); g.translate(-box[0], -box[1]); fn(g); g.setTransform(1, 0, 0, 1, 0, 0);
    const d = cv.getContext('2d').getImageData(0, 0, w, h).data; let edge = 0; for (let x = 0; x < w; x++) edge = max(edge, d[x * 4 + 3], d[((h - 1) * w + x) * 4 + 3]); for (let y = 0; y < h; y++) edge = max(edge, d[y * w * 4 + 3], d[(y * w + w - 1) * 4 + 3]); if (edge) stats.cut = (stats.cut || 0) + 1;
    const o = createCanvas(w, h), q = o.getContext('2d'), r = contour * Q; for (let i = 0; i < 16; i++) q.drawImage(cv, r * cos(i * PI / 8), r * sin(i * PI / 8));
    q.globalCompositeOperation = 'source-in'; q.fillStyle = ink; q.fillRect(0, 0, w, h); q.globalCompositeOperation = 'source-over'; q.drawImage(cv, 0, 0);
    let c = o, n = ss; while (n >= 2) { const e = createCanvas(Math.ceil(c.width / 2), Math.ceil(c.height / 2)), z = e.getContext('2d'); z.imageSmoothingQuality = 'high'; z.drawImage(c, 0, 0, c.width / 2, c.height / 2); c = e; n /= 2; }
    G.imageSmoothingQuality = 'high'; G.drawImage(c, px - (cx - box[0]) * k, py - (cy - box[1]) * k, w / ss, h / ss);
}
// Red marks, the flat style: a see-through sheet, a fuller red that grows to the edge, a light rim.
const MARK = { line: '#181614', light: '#F0A08F' };
function mark(G, whole, grow, k, z, soft = 1, alpha = 1) {
    G.save(); G.globalAlpha = alpha; G.lineJoin = 'round'; G.strokeStyle = MARK.line; G.lineWidth = 5.5 * z; G.stroke(whole); G.fillStyle = `rgba(94,31,34,${.62 * soft})`; G.fill(whole, 'evenodd'); if (k > 0) { G.fillStyle = `rgba(211,70,72,${.72 * soft})`; G.fill(grow(min(1, k)), 'evenodd'); }
    G.strokeStyle = MARK.light; G.lineWidth = 2.8 * z; G.stroke(whole); G.restore();
}
function flash(G, whole, a) { G.save(); G.globalAlpha = a; G.fillStyle = '#F0A08F'; G.fill(whole, 'evenodd'); G.restore(); }
const discPath = (x, y, r) => { const p = new Path2D(); p.arc(x, y, r, 0, T); return p; }, ringPath = (x, y, a, b) => { const p = new Path2D(); p.arc(x, y, b, 0, T); p.closePath(); p.moveTo(x + a, y); p.arc(x, y, max(.1, a), 0, T, true); p.closePath(); return p; };
const shade = (G, x, y, a, b, al = .36) => { G.fillStyle = `rgba(0,0,0,${al})`; G.beginPath(); G.ellipse(x, y, max(.1, a), max(.1, b), 0, 0, 7); G.fill(); };
// Dust: flat clods with an outline that shrink away. age 0..1.
const DUST = [['#96805a', '#7c6847'], ['#8a744f', '#705d3f'], ['#a48d64', '#86714d']];
function puff(G, x, y, r, age, k) {
    const s = r * (age < .25 ? .55 + 1.8 * age : 1 - ((age - .25) / .75) ** 1.6); if (s < 1) return; const [a, b] = DUST[k % 3], n = 5, lobes = [[0, 0, .72]]; for (let i = 0; i < n; i++) { const u = i / n * T + k * 1.7, h = K.hash(i, k, 3); lobes.push([cos(u) * .56, sin(u) * .42, .36 + .2 * h]); }
    const w = max(.8, min(2, s * .09)), all = (c, e, dx = 0, dy = 0) => { G.fillStyle = c; G.beginPath(); for (const [u, v, q] of lobes) { const R0 = max(.1, q * s + e); G.moveTo(x + u * s + dx + R0, y + v * s + dy); G.arc(x + u * s + dx, y + v * s + dy, R0, 0, T); } G.fill(); };
    all('#463a2f', w); all(b, 0); all(a, -s * .1, -s * .07, -s * .1);
}
function shard(G, x, y, r, a, k) { const pts = [0, 1, 2, 3, 4].map(i => { const u = a + i / 5 * T, q = r * (.7 + .5 * K.hash(i, k, 8)); return [x + cos(u) * q, y + sin(u) * q, 1]; }), p = K.path(pts); G.fillStyle = ['#9a8056', '#7b5d3b', '#b3976a'][k % 3]; G.fill(p); G.strokeStyle = '#211b17'; G.lineWidth = max(1.2, r * .22); G.stroke(p); }
let bot, floorImg, foot, body;
async function load() {
    const sharp = require('sharp'), trimmed = async f => loadImage(await sharp(ROOT + f).trim({ threshold: 10 }).png().toBuffer());
    floorImg = await loadImage(ROOT + 'art/floors/sandstone/floor.png'); body = await trimmed('output/robot_base/empty_base.png'); foot = await trimmed('output/robot_base/foot.png');
}
// The player, 60 units tall, facing right (towards the creature) or left. walk: phase or null; stride in world units of one foot while planted.
function player(G, x, y, z, { face = -1, walk = null, stride = 0, hop = 0 } = {}) {
    const bh = 60, fw = 22, sp = 22, fy = 28, fh = fw * foot.height / foot.width, bw = bh * body.width / body.height; G.save(); G.translate(x, y); G.scale(z, z); shade(G, 0, 0, 24, 5); const o = -(fy + fh * .35);
    for (const i of [0, 1]) { let dx = 0, dy = -hop; if (walk !== null) { const q = gait(walk + i * .5, .5, stride, 9); dx = q.x; dy = q.y; } G.save(); G.translate(-(i - .5) * sp + dx, o + fy + dy); if (face > 0) G.scale(-1, 1); G.drawImage(foot, -fw / 2, -fh / 2, fw, fh); G.restore(); }
    const b = walk !== null ? -2 * abs(sin(walk * T)) : -hop; G.translate(0, o - 14 + b); G.scale(face < 0 ? -1 : 1, 1); G.imageSmoothingQuality = 'high'; G.drawImage(body, -bw / 2, -bh / 2, bw, bh); G.restore();
}
// A patch of floor, sx,sy in world units, at z pixels to a unit.
function floorPatch(w, h, sx, sy, z) { const c = createCanvas(w, h), q = c.getContext('2d'); q.imageSmoothingQuality = 'high'; q.drawImage(floorImg, sx * 2, sy * 2, w / z * 2, h / z * 2, 0, 0, w, h); return c; }
// A patch as wide as `span` world units whose sides meet.
function floorLoop(span, h, sx, sy, z) {
    const w = Math.round(span * z), b = Math.round(46 * z), c = floorPatch(w, h, sx, sy, z), over = floorPatch(b, h, sx + span, sy, z), q = over.getContext('2d'), m = q.createLinearGradient(0, 0, b, 0); m.addColorStop(0, '#000f'); m.addColorStop(1, '#0000'); q.globalCompositeOperation = 'destination-in'; q.fillStyle = m; q.fillRect(0, 0, b, h); c.getContext('2d').drawImage(over, 0, 0); return c;
}
// Where to cut the floor so that no stone lies on the seam: the emptiest pair of strips.
function seam(span, hw, sy, from = 300, to = 1400) {
    const s = createCanvas(2048, 1536), q = s.getContext('2d'); q.drawImage(floorImg, 0, 0, 2048, 1536); let best = [1e9, 0]; hw = Math.round(hw); span = Math.round(span);
    for (let x = from; x < Math.min(to, 1990 - span); x += 8) { let e = 0; for (const a of [x, x + span]) { const d = q.getImageData(a - 4, sy, 56, hw).data; for (let i = 0; i < d.length; i += 4) { const v = Math.abs(d[i] - 78) + Math.abs(d[i + 1] - 66) + Math.abs(d[i + 2] - 54); if (v > 30) e += v; } } if (e < best[0]) best = [e, x]; }
    console.log('seam', best); return best[1];
}
// Draws fn on a sheet of its own, moves every point by disp(x, y), which has to be smooth, and lays the sheet down.
function warped(fn, box, disp, cast = 0, turns = 1) {
    const G0 = g, m = G0.getTransform(), ox = Math.floor(box[0] * Q + m.e), oy = Math.floor(box[1] * Q + m.f), w = Math.ceil(box[2] * Q), h = Math.ceil(box[3] * Q), cv = createCanvas(w, h); g = cv.getContext('2d'); g.imageSmoothingQuality = 'high'; g.setTransform(Q, 0, 0, Q, m.e - ox, m.f - oy); fn(); g = G0;
    const q = cv.getContext('2d'), n = 10, a = q.getImageData(0, 0, w, h).data, out = q.createImageData(w, h), b = out.data, gw = Math.ceil(w / n) + 2, gh = Math.ceil(h / n) + 2, fx = new Float32Array(gw * gh), fy = new Float32Array(gw * gh);
    for (let y = 0; y < gh; y++) for (let x = 0; x < gw; x++) { const X = (x * n + ox - m.e) / Q, Y = (y * n + oy - m.f) / Q; let d = disp(X, Y); for (let i = 0; i < turns; i++) d = disp(X - d[0], Y - d[1]); fx[y * gw + x] = d[0] * Q; fy[y * gw + x] = d[1] * Q; }
    for (let y = 0; y < h; y++) { const gy = y / n | 0, v = y / n - gy; for (let x = 0; x < w; x++) {
        const gx = x / n | 0, u = x / n - gx, i = gy * gw + gx, k = A => (A[i] * (1 - u) + A[i + 1] * u) * (1 - v) + (A[i + gw] * (1 - u) + A[i + gw + 1] * u) * v, sx = x - k(fx), sy = y - k(fy), ix = Math.floor(sx), iy = Math.floor(sy); if (ix < 0 || iy < 0 || ix >= w - 1 || iy >= h - 1) continue;
        const r = sx - ix, s = sy - iy, j = (iy * w + ix) * 4, w0 = (1 - r) * (1 - s) * a[j + 3], w1 = r * (1 - s) * a[j + 7], w2 = (1 - r) * s * a[j + w * 4 + 3], w3 = r * s * a[j + w * 4 + 7], t = w0 + w1 + w2 + w3; if (!t) continue;
        const o = (y * w + x) * 4; for (let c = 0; c < 3; c++) b[o + c] = (a[j + c] * w0 + a[j + 4 + c] * w1 + a[j + w * 4 + c] * w2 + a[j + w * 4 + 4 + c] * w3) / t; b[o + 3] = t; } }
    q.setTransform(1, 0, 0, 1, 0, 0); q.clearRect(0, 0, w, h); q.putImageData(out, 0, 0); G0.save(); G0.setTransform(1, 0, 0, 1, 0, 0);
    if (cast) { const s = createCanvas(w, h), z = s.getContext('2d'); z.drawImage(cv, 0, 0); z.globalCompositeOperation = 'source-in'; z.fillStyle = '#1b1512'; z.fillRect(0, 0, w, h); G0.globalCompositeOperation = 'source-atop'; G0.globalAlpha = .55; G0.drawImage(s, ox + cast * .7 * Q, oy + cast * Q); G0.globalCompositeOperation = 'source-over'; G0.globalAlpha = 1; }
    G0.drawImage(cv, ox, oy); G0.restore();
}
const DIR = __dirname.replace(/\\/g, '/'), TMP = ROOT + '.godot/hangbrood';
async function film(name, n, w, h, draw, { sheet = [6, 260], colors = 255, loss = 40, hold = 40, strict } = {}) {
    const tmp = `${TMP}/frames/${name}`, PARTS = 2, part = process.env.PART; stats.cut = 0;
    if (part !== undefined) { for (let f = +part; f < n; f += PARTS) { const cv = createCanvas(w, h), G = cv.getContext('2d'); draw(G, f); fs.writeFileSync(`${tmp}/${String(f).padStart(3, '0')}.png`, cv.toBuffer('image/png')); } if (stats.cut) console.log(name, 'CUT AT THE EDGE', stats.cut); if (part === '0') console.log(JSON.stringify(stats.stretch, (k, v) => typeof v === 'number' ? +v.toFixed(2) : v)); process.exit(0); }
    if (process.env.DRAFT) { const z = .36, c = 8, m = Math.ceil(n / 3), cv = createCanvas(Math.round(w * z) * c, Math.round(h * z) * Math.ceil(m / c)), G = cv.getContext('2d'); for (let i = 0; i < m; i++) { G.save(); G.translate(i % c * Math.round(w * z), (i / c | 0) * Math.round(h * z)); G.beginPath(); G.rect(0, 0, w * z, h * z); G.clip(); G.scale(z, z); draw(G, i * 3); G.fillStyle = '#fff'; G.font = '40px sans-serif'; G.fillText(String(i * 3), 10, 40); G.restore(); } fs.writeFileSync(`${TMP}/draft_${name}.png`, cv.toBuffer('image/png')); console.log(name, JSON.stringify(stats.stretch, (k, v) => typeof v === 'number' ? +v.toFixed(3) : v)); return; }
    fs.rmSync(tmp, { recursive: true, force: true }); fs.mkdirSync(tmp, { recursive: true });
    await Promise.all(Array.from({ length: PARTS }, (_, i) => new Promise((ok, no) => require('node:child_process').spawn(process.execPath, process.argv.slice(1), { env: { ...process.env, PART: String(i) }, stdio: ['ignore', i ? 'inherit' : 'inherit', 'inherit'] }).on('exit', c => c ? no(Error('part ' + i)) : ok()))));
    const out = `${DIR}/${name.replace(/^[a-z]+_/, '')}.gif`, ff = a => execFileSync('ffmpeg', ['-nostdin', '-loglevel', 'error', '-y', ...a], { stdio: ['ignore', 'ignore', 'ignore'] });
    await require('./gif_encode.cjs').encode(tmp, out, loss, hold, colors, strict);
    const [cols, cw] = sheet, page = cols * 5; for (let p = 0; p * page < n; p++) ff(['-start_number', String(p * page), '-i', `${tmp}/%03d.png`, '-vf', `drawtext=text='%{eif\\:n+${p * page}\\:d}':fontsize=${Math.round(w / 12)}:fontcolor=white:x=8:y=8,scale=${cw}:-1,tile=${cols}x5`, '-frames:v', '1', `${TMP}/sheets/${name}_${p}.png`]);
    console.log(name, n, 'frames', w + 'x' + h, (fs.statSync(out).size / 1e6).toFixed(2) + ' MB');
}
fs.mkdirSync(TMP + '/sheets', { recursive: true });
module.exports = { warped, sideOf, K, T, clamp, lerp, ease, track, mix, ring, kick, put, at, bone, knee, leg, chain, turned, gait, stamp, mark, flash, discPath, ringPath, shade, puff, shard, load, player, floorPatch, floorLoop, seam, film, stats, ROOT, createCanvas, loadImage, Path2D, ctxg: () => g };
