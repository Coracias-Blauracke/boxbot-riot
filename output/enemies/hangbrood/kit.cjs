// Sculpting kit: every part is lit by itself from its outline, then cut into facets.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const P = require('../palettes/loess.cjs');
const ink = P.outline, S = 1;
let cv, c, W, H, seed = 1;
const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
const hash = (a, b, k) => { let h = Math.imul(a * 374761393 + b * 668265263 + k * 1274126177, 1); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
function begin(w, h) { W = w; H = h; cv = createCanvas(w * S, h * S); c = cv.getContext('2d'); c.scale(S, S); c.lineJoin = c.lineCap = 'round'; return cv; }
const ctx = () => c;
// [x,y] is smooth, [x,y,1] is a corner.
function path(pts, closed = true) {
    const p = new Path2D(), n = pts.length, g = i => closed ? pts[(i + n) % n] : pts[Math.max(0, Math.min(n - 1, i))];
    const tan = i => { const q = g(i); if (q[2]) return null; const a = g(i - 1), b = g(i + 1); return [(b[0] - a[0]) / 6, (b[1] - a[1]) / 6]; };
    p.moveTo(pts[0][0], pts[0][1]);
    for (let i = 0; i < (closed ? n : n - 1); i++) {
        const a = g(i), b = g(i + 1), ta = tan(i), tb = tan(i + 1), L = Math.hypot(b[0] - a[0], b[1] - a[1]) / 3;
        const lim = t => { const m = Math.hypot(...t); return m > L * 1.2 ? [t[0] * L * 1.2 / m, t[1] * L * 1.2 / m] : t; };
        const u = ta ? lim(ta) : [0, 0], v = tb ? lim(tb) : [0, 0];
        if (!ta && !tb) p.lineTo(b[0], b[1]); else p.bezierCurveTo(a[0] + u[0], a[1] + u[1], b[0] - v[0], b[1] - v[1], b[0], b[1]);
    }
    if (closed) p.closePath();
    return p;
}
function bbox(pts, pad = 14) { const x = pts.map(p => p[0]), y = pts.map(p => p[1]), a = Math.max(-400, Math.floor(Math.min(...x) - pad)), b = Math.max(-400, Math.floor(Math.min(...y) - pad)); return [a, b, Math.min(W + 400, Math.ceil(Math.max(...x) + pad)) - a, Math.min(H + 400, Math.ceil(Math.max(...y) + pad)) - b]; }
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const Lt = [-.50, -.70, .51];
function blur(a, w, h, r) {
    const t = new Float32Array(a.length);
    for (let k = 0; k < 2; k++) {
        for (let y = 0; y < h; y++) { let s = 0; for (let x = -r; x < w; x++) { if (x + r < w) s += a[y * w + x + r]; if (x - r - 1 >= 0) s -= a[y * w + x - r - 1]; if (x >= 0) t[y * w + x] = s / (2 * r + 1); } }
        for (let x = 0; x < w; x++) { let s = 0; for (let y = -r; y < h; y++) { if (y + r < h) s += t[(y + r) * w + x]; if (y - r - 1 >= 0) s -= t[(y - r - 1) * w + x]; if (y >= 0) a[y * w + x] = s / (2 * r + 1); } }
    }
}
// tones: dark to light. o: R bevel radius, dome, facet 0..1, cell size, lift brightness, soft, fold(x,y)->[nx,ny]
function sculpt(pts, tones, o) {
    const [bx, by, bw, bh] = bbox(pts), w = bw * S, h = bh * S, m = createCanvas(w, h), g = m.getContext('2d');
    if (w < 2 || h < 2) return;
    g.scale(S, S); g.translate(-bx, -by); const pp = path(pts); g.fill(pp);
    const im = g.getImageData(0, 0, w, h), px = im.data, d = new Float32Array(w * h), n = w * h;
    for (let i = 0; i < n; i++) d[i] = px[i * 4 + 3] > 127 ? 1e6 : 0;
    const q = 1.4142;
    for (let y = 1; y < h - 1; y++) for (let x = 1; x < w - 1; x++) { const i = y * w + x; if (d[i]) d[i] = Math.min(d[i], d[i - 1] + 1, d[i - w] + 1, d[i - w - 1] + q, d[i - w + 1] + q); }
    let far = 0;
    for (let y = h - 2; y > 0; y--) for (let x = w - 2; x > 0; x--) { const i = y * w + x; if (d[i]) { d[i] = Math.min(d[i], d[i + 1] + 1, d[i + w] + 1, d[i + w + 1] + q, d[i + w - 1] + q); if (d[i] > far) far = d[i]; } }
    const R = (o.R || Math.min(far / S, 70)) * S, hg = new Float32Array(n);
    for (let i = 0; i < n; i++) { const t = Math.min(1, d[i] / R); hg[i] = R * Math.sqrt(Math.max(0, 1 - (1 - t) * (1 - t))); }
    blur(hg, w, h, Math.max(1, Math.round((o.soft || .08) * R)));
    const dome = o.dome ?? .5, fa = o.facet ?? .6, cs = (o.cell || 46) * S, k = o.k || 1, lift = o.lift || 0, jit = o.jit ?? .34;
    const cx = o.cx !== undefined ? (o.cx - bx) * S : w / 2, cy = o.cy !== undefined ? (o.cy - by) * S : h / 2, rx = (o.rx || bw / 2) * S, ry = (o.ry || bh / 2) * S;
    const bright = (x, y) => {
        x = Math.max(2, Math.min(w - 3, x | 0)); y = Math.max(2, Math.min(h - 3, y | 0)); const i = y * w + x;
        let nx = -(hg[i + 2] - hg[i - 2]) / 4 * .9 + dome * (x - cx) / rx, ny = -(hg[i + 2 * w] - hg[i - 2 * w]) / 4 * .9 + dome * (y - cy) / ry;
        if (o.fold) { const f = o.fold(bx + x / S, by + y / S); nx += f[0]; ny += f[1]; }
        const l = Math.hypot(nx, ny, 1); return (nx * Lt[0] + ny * Lt[1] + Lt[2]) / l;
    };
    const cells = new Map(), stretch = o.stretch || [1, 1, 0], ca = Math.cos(stretch[2]), sa = Math.sin(stretch[2]);
    const th = o.th || [-.12, .2, .5, .74, .9], col = tones.map(hex);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const i = y * w + x; if (!px[i * 4 + 3]) continue;
        let b = bright(x, y);
        if (fa) {
            // Facets: a stretched jittered Voronoi grid, each cell lit as one flat cut.
            const X = (x * ca + y * sa) / (cs * stretch[0]), Y = (-x * sa + y * ca) / (cs * stretch[1]), ix = Math.floor(X), iy = Math.floor(Y);
            let bd = 9, bi = 0, bj = 0, sx = 0, sy = 0;
            for (let j = -1; j < 2; j++) for (let e = -1; e < 2; e++) { const u = ix + e + hash(ix + e, iy + j, k), v = iy + j + hash(ix + e, iy + j, k + 9), dd = (u - X) ** 2 + (v - Y) ** 2; if (dd < bd) { bd = dd; bi = ix + e; bj = iy + j; sx = u; sy = v; } }
            const key = bi * 4096 + bj; let v = cells.get(key);
            if (v === undefined) { const ux = sx * cs * stretch[0], uy = sy * cs * stretch[1]; v = bright(ux * ca - uy * sa, ux * sa + uy * ca) + (hash(bi, bj, k + 5) - .5) * jit; cells.set(key, v); }
            b = b * (1 - fa) + v * fa;
        }
        b += lift; let t = 0; while (t < col.length - 1 && b > th[t]) t++;
        const cc = col[t]; px[i * 4] = cc[0]; px[i * 4 + 1] = cc[1]; px[i * 4 + 2] = cc[2]; px[i * 4 + 3] = 255;
    }
    g.setTransform(1, 0, 0, 1, 0, 0); g.putImageData(im, 0, 0);
    c.save(); c.clip(pp); c.drawImage(m, bx, by, bw, bh); c.restore();
}
function cast(pp, dx, dy, a = .55, col = '#1b1512') {
    c.save(); c.globalCompositeOperation = 'source-atop'; c.globalAlpha = a; c.fillStyle = col; c.translate(dx, dy); c.fill(pp); c.restore();
}
// A corner that is not a point is worn round.
function worn(pts, r = 24) { const n = pts.length, out = []; pts.forEach((p, i) => { if (p[2] !== 1) return out.push(p); const a = pts[(i + n - 1) % n], b = pts[(i + 1) % n], la = Math.hypot(a[0] - p[0], a[1] - p[1]), lb = Math.hypot(b[0] - p[0], b[1] - p[1]); if (la < 1 || lb < 1) return out.push(p);
    const u = [(a[0] - p[0]) / la, (a[1] - p[1]) / la], v = [(b[0] - p[0]) / lb, (b[1] - p[1]) / lb], g = Math.acos(Math.max(-1, Math.min(1, u[0] * v[0] + u[1] * v[1]))); if (g < 1.25) return out.push(p);
    const d = Math.min(r, la * .36, lb * .36), h = d * .3; out.push([p[0] + u[0] * d, p[1] + u[1] * d], [p[0] + (u[0] + v[0]) * h * .55, p[1] + (u[1] + v[1]) * h * .55], [p[0] + v[0] * d, p[1] + v[1] * d]); }); return out; }
const blend = (a, b, t) => '#' + hex(a).map((v, i) => Math.round(v + (hex(b)[i] - v) * t).toString(16).padStart(2, '0')).join('');
const FIN = { facet: 0, soft: .22, th: [.06, .36, .6, .9] };
function part(pts, tones, o = {}, inside) {
    pts = o.sharp ? pts : worn(pts, o.worn); o = { ...o, ...FIN, lift: (o.lift || 0) * .6 + (o.up || 0), ...(o.fin || {}) }; tones = [tones[0], tones[1], blend(tones[2], tones[3], .4), blend(tones[2], tones[3], .4), blend(tones[3], tones[4], .5)];
    const pp = path(pts), w = o.w ?? 9;
    if (o.cast !== 0) { const s = o.cast ?? 16; cast(pp, s * .7, s); }
    sculpt(pts, tones, o);
    if (o.rim) { c.save(); c.clip(pp); c.translate(w * .55, w * .75); c.strokeStyle = o.rim; c.lineWidth = w * .9; c.stroke(pp); c.restore(); }
    if (inside) { c.save(); c.clip(pp); inside(pp); c.restore(); }
    if (w) { c.strokeStyle = o.ink || ink; c.lineWidth = w; c.stroke(pp); }
    return pp;
}
function fill(pts, col, a = 1) { c.save(); c.globalAlpha = a; c.fillStyle = col; c.fill(path(pts)); c.restore(); }
function line(pts, w, col = ink) { c.strokeStyle = col; c.lineWidth = w; c.stroke(path(pts, false)); }
// A tapering stroke, thick in the middle or at the start.
function cut(pts, w, col = ink, head = 0) {
    const t = tube(pts.map(p => [p[0], p[1], 1])), a = [], b = [];
    for (let i = 0; i <= 14; i++) { const u = i / 14, r = w / 2 * (head ? 1 - u : Math.sin(Math.PI * u)); const s = t.at(u); a.push([s.x + s.nx * r, s.y + s.ny * r]); b.unshift([s.x - s.nx * r, s.y - s.ny * r]); }
    a[14][2] = 1; a[0][2] = 1; c.fillStyle = col; c.fill(path([...a, ...b.slice(1, -1)]));
}
// Centre line with a radius: [x,y,r]. at(t) gives a point and its left-hand normal.
function tube(pts, sg = 1) {
    const n = pts.length - 1;
    const pos = t => { t = Math.max(0, Math.min(1, t)) * n; const i = Math.min(n - 1, Math.floor(t)), f = t - i, g = j => pts[Math.max(0, Math.min(n, j))]; return [0, 1, 2].map(k => { const a = g(i - 1)[k], b = g(i)[k], d = g(i + 1)[k], e = g(i + 2)[k]; return .5 * (2 * b + (d - a) * f + (2 * a - 5 * b + 4 * d - e) * f * f + (3 * b - a - 3 * d + e) * f * f * f); }); };
    const at = t => { const p = pos(t), a = pos(t - .004), b = pos(t + .004); let dx = b[0] - a[0], dy = b[1] - a[1]; const l = Math.hypot(dx, dy) || 1; dx /= l; dy /= l; return { x: p[0], y: p[1], r: Math.max(0, p[2]), dx, dy, nx: dy * sg, ny: -dx * sg, a: Math.atan2(dy, dx) }; };
    const pt = (t, u, corner) => { const s = at(t); const q = [s.x + s.nx * s.r * u, s.y + s.ny * s.r * u]; if (corner) q.push(1); return q; };
    return { at, pt };
}
// Outline of a tube; tip closes in a point.
function hull(t, a = 0, b = 1, ua = 1, ub = -1, n = 12, tip = false) {
    const l = [], r = [];
    for (let i = 0; i <= n; i++) { const k = a + (b - a) * i / n; l.push(t.pt(k, ua)); r.unshift(t.pt(k, ub)); }
    if (tip) { const s = t.at(b); l[n] = [s.x, s.y, 1]; r.shift(); } else { l[n].push(1); r[0].push(1); }
    l[0].push(1); r[r.length - 1].push(1);
    return [...l, ...r];
}
// A cone tooth or spike from a base point.
function spike(x, y, ang, len, wid, bend, tones, o = {}) {
    const cx = Math.cos(ang), sx = Math.sin(ang), f = (l, s) => [x + cx * l - sx * s, y + sx * l + cx * s];
    const b = bend, pts = [[...f(-wid * .25, -wid / 2), 1], f(len * .35, -wid * .42 + b * .28), f(len * .7, -wid * .2 + b * .62), [...f(len, b), 1], f(len * .68, wid * .16 + b * .5), f(len * .32, wid * .44 + b * .18), [...f(-wid * .25, wid / 2), 1], f(-wid * .5, 0)];
    part(pts, tones, { facet: .7, cell: wid * .5, stretch: [4, 1, ang], jit: .25, w: 6, cast: 8, ...o });
    return pts;
}

// Rig: every named layer is drawn once in its resting place, cropped, and only moved afterwards.
const M = 420, layers = {}; let open = null;
function close() {
    if (!open) return; const im = cv.getContext('2d').getImageData(0, 0, cv.width, cv.height), d = im.data, w = cv.width; let a = 1e9, b = -1, t = 1e9, u = -1;
    for (let y = 0; y < cv.height; y++) for (let x = 0; x < w; x++) if (d[(y * w + x) * 4 + 3]) { if (x < a) a = x; if (x > b) b = x; if (y < t) t = y; if (y > u) u = y; }
    if (b < 0) throw Error('empty layer ' + open);
    a -= 3; t -= 3; const ww = b - a + 4, hh = u - t + 4, o = createCanvas(ww, hh); o.getContext('2d').drawImage(cv, -a, -t);
    const s = createCanvas(ww, hh), g = s.getContext('2d'); g.drawImage(o, 0, 0); g.globalCompositeOperation = 'source-in'; g.fillStyle = '#1b1512'; g.fillRect(0, 0, ww, hh);
    layers[open] = { im: o, sh: s, x: a - M, y: t - M }; open = null;
}
let BW = 0, BH = 0; const size = (w, h) => { BW = w; BH = h; };
function layer(name) { close(); W = BW; H = BH; cv = createCanvas(W + 2 * M, H + 2 * M); c = cv.getContext('2d'); c.translate(M, M); c.lineJoin = c.lineCap = 'round'; open = name; }
module.exports = { worn, blend, P, ink, S, begin, ctx, rnd, hash, path, part, fill, line, cut, tube, hull, spike, cast, sculpt, layer, close, layers, size };
