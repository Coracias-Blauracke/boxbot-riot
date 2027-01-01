// Three looks of the mire Brimshell leaves. Every patch of a clip sits in one field, so neighbours join.
// a: burnt ground, b: hot tar, c: a film of oil with fire creeping along its edge.
const { createCanvas } = require('@napi-rs/canvas'), { clamp, ease, easeOut } = require('./rig.cjs'), { sin, cos, PI, abs, floor, max, min, sqrt } = Math, TAU = 2 * PI;
const hash = (a, b, k) => { let h = Math.imul(a * 374761393 + b * 668265263 + k * 1274126177, 1); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const wrap = (i, n) => n ? ((i % n) + n) % n : i;
// Value noise -1..1, cells cx by cy; repeats after nx and ny cells when given.
function noise(x, y, cx, cy, k, nx = 0, ny = 0) { x /= cx; y /= cy; const ix = floor(x), iy = floor(y), u = x - ix, v = y - iy, e = u * u * (3 - 2 * u), q = v * v * (3 - 2 * v), a = hash(wrap(ix, nx), wrap(iy, ny), k), b = hash(wrap(ix + 1, nx), wrap(iy, ny), k), d = hash(wrap(ix, nx), wrap(iy + 1, ny), k), g = hash(wrap(ix + 1, nx), wrap(iy + 1, ny), k); return 2 * ((a + (b - a) * e) * (1 - q) + (d + (g - d) * e) * q) - 1; }
// Distance to the nearest wall between cells of c units.
function wall(x, y, c, k, nx) { x /= c; y /= c; const ix = floor(x), iy = floor(y); let f1 = 9, ax = 0, ay = 0; const P = []; for (let j = -1; j < 2; j++) for (let i = -1; i < 2; i++) { const px = ix + i + .15 + .7 * hash(wrap(ix + i, nx), iy + j, k), py = iy + j + .15 + .7 * hash(wrap(ix + i, nx), iy + j, k + 1), d = (px - x) ** 2 + (py - y) ** 2; P.push([px, py]); if (d < f1) { f1 = d; ax = px; ay = py; } } let m = 9; for (const [px, py] of P) { const dx = px - ax, dy = py - ay, l = sqrt(dx * dx + dy * dy); if (l < 1e-6) continue; m = min(m, abs(((ax + px) / 2 - x) * dx + ((ay + py) / 2 - y) * dy) / l); } return m * c; }
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const C = { soot: '#17110e', char: '#241a15', wet: '#33251d', ash: '#a08e78', dull: '#6b3517', ember: '#b75f22', hot: '#e3923c', core: '#f0b765', tar: '#14100f', tar2: '#211b19', sheen: '#3d3530', shine: '#73675d' }; for (const k in C) C[k] = hex(C[k]);
// list: {x, y, r, seed, grow 0..1, heat 0..1, sink 0..1, neck}; off: how far the floor has moved; per: after how much it repeats
function mire(kind, g, W, H, G, list, f, { off = 0, per = 0 } = {}) {
    list = list.filter(p => p.grow > .03 && (p.sink || 0) < 1 && p.x > -p.r * 1.4 && p.x < W + p.r * 1.4); if (!list.length) return;
    const Z = 2 * G, pad = 10, up = 34, y0 = max(0, floor(min(...list.map(p => p.y - p.r)) - up)), y1 = min(H, Math.ceil(max(...list.map(p => p.y + p.r)) + pad)), x0 = max(0, floor(min(...list.map(p => p.x - p.r)) - pad)), x1 = min(W, Math.ceil(max(...list.map(p => p.x + p.r)) + pad)), w = Math.round((x1 - x0) * Z), h = Math.round((y1 - y0) * Z), cv = createCanvas(w, h), q = cv.getContext('2d'), im = q.createImageData(w, h), d = im.data, E = new Float32Array(w * h).fill(-99), T = new Float32Array(w * h), S = new Float32Array(w * h), n = c => per ? Math.round(per / c) : 0, tt = TAU * f / 48;
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
        const X = x0 + i / Z, Y = y0 + j / Z, wx = X - off; let s = -99, heat = 0, sink = 0;
        for (const p of list) { const dx = X - p.x, dy = Y - p.y, D = sqrt(dx * dx + dy * dy); if (D > p.r + 26) continue; const a = Math.atan2(dy, dx), L = p.neck ? .5 : 1, lobe = L * (4 * sin(a * 2 + p.seed * 2.3) + 3.6 * sin(a * 3 - p.seed * 1.7) + 2.6 * sin(a * 5 + p.seed * 4.1)), v = p.r * p.grow - 1 + lobe * p.grow - D, k = 15; if (s < -90) { s = v; heat = p.heat; sink = p.sink || 0; continue; } const m = clamp(.5 + .5 * (v - s) / k); s += (v - s) * m + k * m * (1 - m); heat += (p.heat - heat) * m; sink += ((p.sink || 0) - sink) * m; }
        if (s < -16) continue; const o = j * w + i; E[o] = s - (sink > 0 ? sink * (74 + 46 * noise(wx, Y, 48, 34, 131, n(48)) + 14 * noise(wx, Y, 16, 11, 137, n(16))) : 0) + 4.2 * noise(wx, Y, 16, 10, 3, n(16)) + 2 * noise(wx, Y, 8, 6, 7, n(8)); T[o] = heat; S[o] = sink;
    }
    let R, Gc, B, A; const over = (c, a) => { if (a <= 0) return; if (a > 1) a = 1; const k = a + A * (1 - a); R = (c[0] * a + R * A * (1 - a)) / k; Gc = (c[1] * a + Gc * A * (1 - a)) / k; B = (c[2] * a + B * A * (1 - a)) / k; A = k; };
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
        const o = j * w + i, e = E[o], X = x0 + i / Z, Y = y0 + j / Z, wx = X - off; R = Gc = B = A = 0; const heat = T[o], sink = S[o];
        if (e > -5) {
            const n1 = noise(wx, Y, 32, 19, 11, n(32)), n2 = noise(wx, Y, 12, 7, 17, n(12)), thin = 1 - sink * sink;
            if (kind === 'a') {
                // pale ash blown out of the edge, then the wet crust, then ground that only soaked it up
                if (e > -3.4 && e <= .2 && n2 + .6 * n1 > -.35) over(C.ash, .5 * thin);
                if (e > 0) { const b = e + 5 * n1 + 3 * n2; over(C.soot, (b < 10 ? .80 : b < 19 ? .56 : n1 + .35 * n2 > .1 ? .50 : .32) * thin); if (e < 1.6) over(C.soot, .8 * thin);
                    if (b > 3 && b < 12 && noise(wx, Y, 18, 5, 41, n(18)) > .42) over(C.ash, .22 * thin);
                    const bx = 6 * noise(wx, Y, 32, 22, 53, n(32)) + 1.3 * n2, by = 5 * noise(wx, Y, 32, 22, 57, n(32)) + n2, v = wall(wx + bx, (Y + by) * 1.4, 36, 51, n(36)), gone = noise(wx, Y, 18, 12, 59, n(18)), pulse = .5 + .5 * sin(tt * 2 + 4 * noise(wx, Y, 64, 48, 61, n(64))), live = clamp((gone + .12) * 2.4) * clamp(e / 9), wide = (.5 + 2.1 * live) * (.7 + .3 * clamp(e / 45));
                    if (v < wide + 1.2 && gone > -.45) over(C.soot, .9 * thin * clamp(e / 4)); const glow = heat * live * (.25 + .75 * pulse); if (live > .15) { if (v < wide + 4.5 * glow && glow > .28) over(C.dull, .42 * thin * min(1, glow * 1.6)); if (v < wide * .85) { if (glow > .14) over(C.ember, min(1, glow * 2.2) * thin); if (glow > .5 && v < wide * .5) over(C.hot, thin); } } }
            } else if (kind === 'b') {
                const broken = .5 + .5 * noise(wx, Y, 24, 16, 71, n(24)), pulse = .75 + .25 * sin(tt * 2 + 5 * n1);
                if (e > -2.6 && e <= 0) over(C.soot, .55 * thin); if (e > 0) { over(C.tar, .97 * thin); const open = clamp((broken - .46) * 7), rim = (.5 + 2.7 * broken) * (.55 + .45 * heat) * open;
                    if (e < rim + 2) over(C.dull, .7 * thin * clamp(heat * 1.5)); if (e < rim) over(broken > .62 ? C.hot : C.ember, open * thin * clamp(heat * 1.4) * (.55 + .45 * pulse));
                    // thick: it stands a little above the floor and takes the light on its upper left shoulder
                    const ex = (E[o + 9] ?? e) - (E[o - 9] ?? e), ey = (E[o + 9 * w] ?? e) - (E[o - 9 * w] ?? e), l = sqrt(ex * ex + ey * ey) || 1, lit = (ex * .5 + ey * .86) / l; if (e > 5 && e < 16 + 4 * n2 && lit > .35) over(C.sheen, thin); if (e > 7.6 && e < 11.4 + 2 * n2 && lit > .62 && n1 > -.35) over(C.shine, thin); if (e > 5 && e < 13 && lit < -.55) over(C.soot, thin);
                    if (e > 17) { const z = -abs(noise(wx + 6 * sin(tt + Y / 30), Y + 9 * noise(wx, Y, 36, 30, 85, n(36)) + 3 * cos(tt), 48, 26, 81, n(48))) * 2.6 + .8 * noise(wx, Y, 36, 22, 83, n(36)); if (z > -.15) over(C.tar2, thin); if (z > .14) over(C.sheen, thin); if (z > .42) over(C.shine, .7 * thin); } }
            } else {
                if (e > -2.4 && e <= 0 && n2 > -.3) over(C.soot, .6 * thin); if (e > 0) { const b = e + 6 * n1 + 3 * n2; over(C.soot, (b < 9 ? .86 : b < 28 ? .66 : .46) * thin); // soot, thinner towards the middle where it has burnt out
                    const fl = noise(wx, Y, 18, 13, 91, n(18)) + .5 * n2; if (b > 16 && fl > .62) over(C.ash, .2 * thin); if (b > 12 && fl < -.8) over(C.char, .9 * thin);
                    if (e > 1 && e < 3.4 + n2) over(C.dull, heat * .9 * thin); }
            }
        }
        if (kind === 'c') { // fire stands up from the line where the film ends
            let best = 0; for (let k = 0; k < 22; k++) { const J = j + Math.round(k * Z); if (J >= h) break; const sway = Math.round(Z * (k / 9) * (1.6 * sin(tt * 4 + wx / 13) + .9)), I0 = i - sway; if (I0 < 0 || I0 >= w) continue; const p = J * w + I0, ee = E[p]; if (ee < .8 || ee > 5.5 || T[p] <= .05) continue; const bx = wx - sway / Z, by = y0 + J / Z, seg = noise(bx, by, 32, 26, 101, n(32)) + .38 * sin(tt * 2 + bx / 40 + by / 23) + .06; if (seg < 0) continue; const tall = (8 + 13 * clamp(seg * 1.5)) * T[p] * (1 - S[p]), v = 1 - k / tall + .62 * noise(bx, k + f * 2.25, 6, 9, 111, n(6), 12); if (v > best && k < tall * 1.35) best = v; }
            if (best > .42) { over(C.soot, .55); over(C.ember, 1); if (best > .74) over(C.hot, 1); if (best > 1.24) over(C.core, 1); } else if (best > .28) over(C.dull, .8); }
        if (A > 0) { const z = o * 4; d[z] = R; d[z + 1] = Gc; d[z + 2] = B; d[z + 3] = A * 255; }
    }
    q.putImageData(im, 0, 0); g.save(); g.imageSmoothingQuality = 'high'; g.drawImage(cv, x0, y0, w / Z, h / Z); g.lineJoin = 'round'; const css = (c, a = 1) => `rgba(${c},${a})`;
    for (const p of list) { if (p.neck) continue; const sd = p.seed * 10 | 0, R0 = p.r * p.grow, live = p.heat * (1 - (p.sink || 0));
        if (kind === 'b') for (let i = 0; i < 3; i++) { // a bubble lifts the skin, tears, and the skin closes
            const life = ((f / 48 + hash(i, sd, 5) * .999) % 1 + 1) % 1, a = TAU * (i / 3 + .25 * hash(i, sd, 1)) + p.seed, D = R0 * (.24 + .34 * hash(i, sd, 2)), x = p.x + cos(a) * D, y = p.y + sin(a) * D * .85, z = (8 + 5 * hash(i, sd, 3)) * p.grow * (.5 + .5 * live); if (live < .12) continue;
            const blob = (s, k, am, ph) => { g.beginPath(); for (let j = 0; j <= 20; j++) { const b = j / 20 * TAU, r = s * (1 + am * sin(b * 3 + ph + i) + am * .7 * sin(b * 5 - ph)); g.lineTo(x + cos(b) * r, y + sin(b) * r * k); } g.closePath(); };
            if (life < .6) { const s = z * ease(life / .55), t = life / .6; if (s < 1.5) continue; blob(s * 1.14, .66, .06, sd); g.fillStyle = css(C.dull, .9 * t); g.fill(); g.save(); g.translate(0, -s * .2); blob(s, .72, .05, sd); g.fillStyle = css(C.tar2); g.fill(); g.restore(); g.beginPath(); g.ellipse(x - s * .28, y - s * .55, s * .42, s * .15, -.45, 0, 7); g.fillStyle = css(C.shine); g.fill(); if (t > .55) { g.beginPath(); const q = .25 * sin(sd + i * 2); g.moveTo(x - s * .5, y + s * q); g.quadraticCurveTo(x - s * .1, y + s * (.18 - q), x + s * (.2 + q), y - s * q * .6); g.lineTo(x + s * .55, y + s * (.1 - q)); g.strokeStyle = css(C.hot, (t - .55) / .45); g.lineWidth = 1.7; g.stroke(); } }
            else if (life < .84) { const t = (life - .6) / .24, s = z * (1 + .18 * t); blob(s * (1 - .1 * t), .62, .12, sd + 1); g.fillStyle = css(C.tar2); g.fill(); blob(s * .74 * (1 - t), .56, .2, sd + 2); g.fillStyle = css(C.ember); g.fill(); blob(s * .44 * (1 - t * 1.2 > 0 ? 1 - t * 1.2 : 0), .5, .2, sd + 3); g.fillStyle = css(C.hot); g.fill(); if (t < .6) for (let j = 0; j < 3; j++) { const b = TAU * hash(j, sd + i, 9), r = s * (.3 + (.7 + 1.2 * hash(j, sd + i, 10)) * t), yy = y + sin(b) * r * .5 - 26 * t * (1 - t) - 4; g.beginPath(); g.ellipse(x + cos(b) * r, yy, 2.1 * (1 - t), 1.6 * (1 - t), 0, 0, 7); g.fillStyle = css(j % 2 ? C.ember : C.tar2); g.fill(); } } }
        for (let i = 0; i < (kind === 'b' ? 1 : 2); i++) { // smoke
            const a = p.seed * 2.9 + i * 2.6, bx = p.x + cos(a) * R0 * .5, by = p.y + sin(a) * R0 * .4, tall = (52 + 14 * sin(i * 2 + p.seed)) * p.grow, m = 16, at = l => [bx + (2 + 10 * l) * sin(l * 6 - TAU * f / 24 + i * 2 + p.seed) + 9 * l, by - tall * l], k = (.35 + .65 * p.heat) * (1 - (p.sink || 0)), L = [], Q = []; for (let j = 0; j <= m; j++) { const l = j / m, [x, y] = at(l), s = (.5 + 3.6 * sin(PI * Math.pow(l, .75))) * p.grow; L.push([x - s, y]); Q.unshift([x + s, y]); } g.beginPath(); [...L, ...Q].forEach(z => g.lineTo(...z)); g.closePath(); g.fillStyle = `rgba(150,138,124,${.24 * k})`; g.fill(); }
    }
    g.restore();
}
// What flies: a lump whose skin has gone dark in the air, the heat showing through the tears. r in units, at the origin, flying to -x.
function lump(kind, g, r, t, seed) {
    const css = (c, a = 1) => `rgba(${c},${a})`, edge = (k, am) => { g.beginPath(); for (let j = 0; j <= 28; j++) { const b = j / 28 * TAU, s = r * k * (1 + am * sin(b * 3 + seed + t * .5) + am * .7 * sin(b * 5 - seed)); g.lineTo(cos(b) * s * (cos(b) > 0 ? 1.38 : 1.04), sin(b) * s * .84); } g.closePath(); };
    if (kind === 'c') for (const [k, c] of [[1, C.ember], [.66, C.hot]]) { g.beginPath(); g.moveTo(-r * .5, -r * .95 * k); for (let j = 0; j < 5; j++) { const v = (j + .5) / 5 * 2 - 1, L = r * (1.5 + (1.3 + .5 * sin(t * 1.9 + j * 2.3)) * (1 - v * v) * 1.3) * (.55 + .45 * k); g.lineTo(L, v * r * .8 * k + r * .12 * sin(t * 1.3 + j)); g.lineTo(r * 1.05, ((j + 1) / 5 * 2 - 1) * r * .85 * k); } g.lineTo(-r * .5, r * .95 * k); g.closePath(); if (k === 1) { g.strokeStyle = '#181614'; g.lineWidth = 2.6; g.stroke(); } g.fillStyle = css(c); g.fill(); }
    edge(1, .06); g.strokeStyle = '#181614'; g.lineWidth = 4.6; g.stroke(); g.fillStyle = css(kind === 'b' ? C.tar2 : C.wet); g.fill(); g.save(); g.clip();
    g.lineCap = g.lineJoin = 'round'; const wob = i => .16 * sin(seed * 2.1 + i * 3.7), tears = kind === 'b' ? [[[.25, .5], [.6, .3], [.8, .42], [1.3, .1]], [[.55, -.45], [.85, -.22], [1.35, -.2]]] : [[[-1.1, .35], [-.62, .12], [-.35, .3], [.1, .02], [.42, .2], [.9, -.08], [1.4, .05]], [[.1, .02], [.22, -.42], [.02, -.9]], [[.42, .2], [.5, .62], [.78, .9]]];
    for (const [lw, col] of [[.24, C.dull], [.09, C.hot]]) { g.fillStyle = css(col); for (const p of tears) { const m = p.length - 1, L = [], Q = []; p.forEach((z, i) => { const w = lw * (i === 0 || i === m ? .25 : .8 + .5 * sin(i * 2.3 + seed)), x = (z[0] + wob(i)) * r, y = (z[1] + wob(i + 5)) * r; L.push([x, y - w * r * .6]); Q.unshift([x, y + w * r * .6]); }); g.beginPath(); [...L, ...Q].forEach(z => g.lineTo(...z)); g.closePath(); g.fill(); } }
    if (kind === 'b') { g.fillStyle = css(C.sheen); g.beginPath(); g.ellipse(-r * .35, -r * .4, r * .55, r * .2, -.35, 0, 7); g.fill(); g.fillStyle = css(C.shine); g.beginPath(); g.ellipse(-r * .48, -r * .44, r * .26, r * .09, -.35, 0, 7); g.fill(); g.fillStyle = css(C.sheen); g.beginPath(); g.ellipse(-r * .1, r * .5, r * .4, r * .09, .15, 0, 7); g.fill(); }
    g.restore();
}
const TINT = { a: [C.wet, C.char, C.ember, C.wet, C.char], b: [C.tar2, C.tar, C.sheen, C.tar2, C.ember], c: [C.char, C.ember, C.wet, C.hot, C.char] };
// The splash: lumps thrown out low, longer along their way. t 0..1
function splash(kind, g, x, y, t, r, seed) {
    if (t <= 0 || t >= 1) return; g.save(); g.lineJoin = 'round'; for (let i = 0; i < 15; i++) { const a = (i + .6 * hash(i, seed, 1)) / 15 * TAU, d = r * (.25 + (.45 + .35 * hash(i, seed, 2)) * easeOut(t)), hgt = r * (.35 + .5 * hash(i, seed, 3)), z = 4 * hgt * t * (1 - t), vy = -4 * hgt * (1 - 2 * t), s = (1.6 + 3.2 * hash(i, seed, 4)) * (1 - .5 * t), c = TINT[kind][i % 5]; g.save(); g.translate(x + cos(a) * d, y + sin(a) * d * .8 - z); g.rotate(Math.atan2(vy + sin(a) * r * .5, cos(a) * r)); g.beginPath(); g.ellipse(0, 0, s * 1.9, s * .7, 0, 0, 7); g.strokeStyle = '#181614'; g.lineWidth = 2.2; g.stroke(); g.fillStyle = `rgb(${c})`; g.fill(); g.restore(); } g.restore();
}
module.exports = { mire, lump, splash, C, TINT };
