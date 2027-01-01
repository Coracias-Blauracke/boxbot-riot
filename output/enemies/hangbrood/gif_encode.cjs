// node gif_encode.cjs <frames dir> <out.gif> [loss] [hold] [colors]
// One palette for all frames. A pixel that hardly changed stays as it was shown; runs may take a colour that is almost the same.
const fs = require('node:fs'), path = require('node:path'), { execFileSync } = require('node:child_process'), { createCanvas, loadImage } = require('@napi-rs/canvas');
// strict(f): frames stored closely, so that nothing left over shows when the loop turns.
async function encode(dir, out, loss0 = 60, hold0 = 60, colors = 255, strict = () => false) {
    const files = fs.readdirSync(dir).filter(f => /^\d+\.png$/.test(f)).sort(), pf = path.join(dir, 'palette.bmp');
    execFileSync('ffmpeg', ['-loglevel', 'error', '-y', '-framerate', '20', '-i', path.join(dir, '%03d.png'), '-vf', `palettegen=stats_mode=full:max_colors=${colors}:reserve_transparent=0`, '-update', '1', '-frames:v', '1', pf]);
    const read = async f => { const i = await loadImage(f), c = createCanvas(i.width, i.height), g = c.getContext('2d'); g.drawImage(i, 0, 0); return g.getImageData(0, 0, i.width, i.height); };
    const seen = new Set(), pal = []; { const d = (await read(pf)).data; for (let i = 0; i < d.length; i += 4) { const k = d[i] << 16 | d[i + 1] << 8 | d[i + 2]; if (!seen.has(k)) { seen.add(k); pal.push([d[i], d[i + 1], d[i + 2]]); } } } const KEEP = ['#d9a03a', '#eec25e', '#8f4535', '#733026', '#56211a', '#4a1a14', '#2c0f0c', '#f6edd8', '#b87420', '#ffe2a0', '#94743a', '#d8c48e', '#7a2a20']; pal.length = Math.min(pal.length, 255 - KEEP.length); for (const k of KEEP) pal.push([1, 3, 5].map(i => parseInt(k.slice(i, i + 2), 16)));
    const n = pal.length, TR = 255, D = new Float32Array(65536).fill(1e9), d3 = (r, g, b, p) => { const x = r - p[0], y = g - p[1], z = b - p[2]; return 2 * x * x + 4 * y * y + 3 * z * z; }, W3 = 1 / 3;
    for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) D[i << 8 | j] = d3(...pal[i], pal[j]) * W3; D[TR << 8 | TR] = 0;
    const cache = new Map(), near = (r, g, b) => { const k = r << 16 | g << 8 | b; let v = cache.get(k); if (v === undefined) { let m = 1e9; for (let i = 0; i < n; i++) { const q = d3(r, g, b, pal[i]); if (q < m) { m = q; v = i; } } cache.set(k, v); } return v; };
    const parts = [], w16 = v => Buffer.from([v & 255, v >> 8 & 255]); let W, H, shown;
    for (let f = 0; f < files.length; f++) {
        const loss = strict(f) ? 12 : loss0, hold = strict(f) ? 12 : hold0;
        const im = await read(path.join(dir, files[f])), px = im.data; if (!f) { W = im.width; H = im.height; shown = new Uint8Array(W * H).fill(TR); const t = Buffer.alloc(768); pal.forEach((p, i) => p.forEach((v, c) => t[i * 3 + c] = v)); parts.push(Buffer.from('GIF89a'), w16(W), w16(H), Buffer.from([0xf7, 0, 0]), t, Buffer.from([0x21, 0xff, 11]), Buffer.from('NETSCAPE2.0'), Buffer.from([3, 1, 0, 0, 0])); }
        const want = new Uint8Array(W * H), same = new Uint8Array(W * H); let x0 = W, y0 = H, x1 = -1, y1 = -1;
        for (let i = 0, p = 0; i < W * H; i++, p += 4) { const v = near(px[p], px[p + 1], px[p + 2]); want[i] = v; const o = shown[i]; if (f && (o === v || d3(px[p], px[p + 1], px[p + 2], pal[o]) * W3 <= hold)) same[i] = 1; else { const x = i % W, y = (i - x) / W; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } }
        if (x1 < 0) x0 = y0 = x1 = y1 = 0; const w = x1 - x0 + 1, h = y1 - y0 + 1, N = w * h, A = new Uint8Array(N), B = new Uint8Array(N);
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { A[y * w + x] = want[(y + y0) * W + x + x0]; B[y * w + x] = same[(y + y0) * W + x + x0]; }
        // LZW; each step takes the longest run in the table whose every pixel is near enough
        const first = new Int16Array(4097).fill(-1), next = new Int16Array(4097).fill(-1), sym = new Uint8Array(4097), bytes = []; let bits = 0, nb = 0, size = 9, free = 258; const put = c => { bits |= c << nb; nb += size; while (nb >= 8) { bytes.push(bits & 255); bits >>>= 8; nb -= 8; } };
        const reset = () => { first.fill(-1); next.fill(-1); free = 258; size = 9; }; for (let i = 0; i < 256; i++) sym[i] = i; put(256);
        const ok = (c, p) => c === TR ? B[p] : D[c << 8 | A[p]] <= loss; let bl = 0, bn = 0, budget = 0, last = -1;
        const dig = (node, p, len) => { if (len > bl) { bl = len; bn = node; } if (p >= N || budget-- < 0) return; for (let c = first[node]; c >= 0; c = next[c]) if (ok(sym[c], p)) dig(c, p + 1, len + 1); };
        for (let p = 0; p < N;) {
            bl = 0; budget = 2000; if (B[p]) dig(TR, p + 1, 1); dig(A[p], p + 1, 1); const node = bn, root = p; p += bl; let r0 = node; while (r0 > 257) r0 = par[r0];
            if (last >= 0) { if (free < 4096) { sym[free] = r0; par[free] = last; next[free] = first[last]; first[last] = free; if (free === 1 << size && size < 12) size++; free++; } }
            // a full table is thrown away; the run just found may sit in it, so look again at the start of the next turn
            if (free === 4096) { put(256); reset(); last = -1; p = root; continue; }
            put(node); last = node;
            // what is shown now
            let c = node; { const run = []; while (run.length < bl) { run.push(sym[c]); c = par[c]; } for (let i = 0; i < bl; i++) { const s = run[bl - 1 - i], q = root + i, x = q % w, y = (q - x) / w; if (s !== TR) shown[(y + y0) * W + x + x0] = s; } }
        }
        put(257); if (nb) bytes.push(bits & 255);
        parts.push(Buffer.from([0x21, 0xf9, 4, 5, 5, 0, TR, 0, 0x2c]), w16(x0), w16(y0), w16(w), w16(h), Buffer.from([0, 8])); for (let i = 0; i < bytes.length; i += 255) { const s = bytes.slice(i, i + 255); parts.push(Buffer.from([s.length, ...s])); } parts.push(Buffer.from([0]));
    }
    parts.push(Buffer.from([0x3b])); const b = Buffer.concat(parts); fs.writeFileSync(out, b); return [b.length / 1e6, W, H, files.length];
}
const par = new Int16Array(4097);
module.exports = { encode };
if (require.main === module) encode(process.argv[2], process.argv[3], ...process.argv.slice(4).map(Number)).then(r => console.log(process.argv[3].split(/[\\/]/).pop(), r[0].toFixed(2), 'MB', r.slice(1).join(' x ')));
