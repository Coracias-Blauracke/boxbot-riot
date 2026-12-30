// What a status looks like on an enemy: a flame, a bubble and lightning strikes
// in one picture (marks.png), and where they sit on every creature (marks.json).
// Run from the project root with the toolchain in docs/art_guide.md, again after
// any enemy sheet changes. preview.png shows every sheet with everything on it.
//
// The seats are MEASURED off the sheets: the top of the body above a few places
// along the back. Where the back holds still through the sheet there is one set of
// seats, so that a passing leg or feeler does not make a flame jump; where it bends
// (the Archback) there is one set a frame.
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const fs = require('node:fs');
const path = require('node:path');

const ART = 'art/enemies/status_marks', HERE = 'output/enemies/status_marks';
const PX = 2;                // pixels a world unit, as the enemies' own sheets
const TAU = Math.PI * 2;
const INK = '#20161a';

// --- the pictures ------------------------------------------------------------

const FLAME = { size: 20, frames: 12, cell: [36, 38], root: [18, 31] };
const BUBBLE = { radius: 6, cell: 16 };
const STRIKES = [18, 27, 40, 60, 90, 135], VARIANTS = 4, FRINGE = 4;

const hash = n => { const v = Math.sin(n * 127.1) * 43758.5; return v - Math.floor(v); };

function flame(c, x, y, s, phase) {
    const sway = Math.sin(phase) * .22 * s, up = s * (1 + .18 * Math.sin(phase * 2 + 1));
    const tongue = k => {
        const w = s * .42 * k, u = up * k;
        c.beginPath();
        c.moveTo(x - w, y - w * .4);
        c.bezierCurveTo(x - w * 1.3, y - u * .5, x + sway * .2 - w * .1, y - u * .55, x + sway, y - u);
        c.bezierCurveTo(x + sway * .6 + w * .7, y - u * .62, x + w * 1.35, y - u * .45, x + w, y - w * .4);
        c.bezierCurveTo(x + w * .7, y + w * .5, x - w * .7, y + w * .5, x - w, y - w * .4);
        c.closePath();
    };
    c.lineJoin = 'round';
    tongue(1); c.lineWidth = 3.2; c.strokeStyle = INK; c.stroke(); c.fillStyle = '#e2521c'; c.fill();
    tongue(.74); c.fillStyle = '#ff9540'; c.fill();
    tongue(.42); c.fillStyle = '#ffe07a'; c.fill();
}

function bubble(c, x, y, r) {
    c.beginPath(); c.arc(x, y, r, 0, TAU);
    c.lineWidth = 2.6; c.strokeStyle = INK; c.stroke(); c.fillStyle = '#8fcf3c'; c.fill();
    c.beginPath(); c.arc(x - r * .3, y - r * .32, r * .34, 0, TAU); c.fillStyle = '#e6ffb0'; c.fill();
}

// Jagged, thick in the middle and thin at both ends, from (x, y) to the right.
const swing = length => 3.6 + length * .028;
function strike(c, x, y, length, seed) {
    const steps = 6, width = 2 + length * .015, along = [];
    for (let i = 0; i <= steps; i++) {
        const off = i === 0 || i === steps ? 0 : (i % 2 ? 1 : -1) * swing(length) * (.45 + .75 * hash(seed * 7 + i));
        along.push([x + length * i / steps, y + off]);
    }
    const body = m => {
        c.beginPath();
        const half = i => width * m * Math.sin(Math.PI * (.08 + .84 * i / steps));
        along.forEach((p, i) => i ? c.lineTo(p[0], p[1] + half(i)) : c.moveTo(p[0], p[1] + half(0)));
        for (let i = steps; i >= 0; i--) c.lineTo(along[i][0], along[i][1] - half(i));
        c.closePath();
    };
    c.lineJoin = 'round';
    body(1); c.lineWidth = 3; c.strokeStyle = INK; c.stroke(); c.fillStyle = '#ffe24a'; c.fill();
    body(.4); c.fillStyle = '#fffbe0'; c.fill();
}

function pictures() {
    const width = FLAME.cell[0] * FLAME.frames;
    const drawn = [], regions = { flame: { size: FLAME.size, frames: FLAME.frames, root: FLAME.root }, bubble: {}, strikes: [] };
    let y = 0;
    regions.flame.cell = [0, y, ...FLAME.cell];
    for (let i = 0; i < FLAME.frames; i++)
        drawn.push(c => flame(c, i * FLAME.cell[0] + FLAME.root[0], FLAME.root[1], FLAME.size, TAU * i / FLAME.frames));
    y += FLAME.cell[1];
    let x = BUBBLE.cell, row = BUBBLE.cell;
    regions.bubble = { radius: BUBBLE.radius, cell: [0, y, BUBBLE.cell, BUBBLE.cell] };
    const at = y + BUBBLE.cell / 2;
    drawn.push(c => bubble(c, BUBBLE.cell / 2, at, BUBBLE.radius));
    STRIKES.forEach((length, n) => {
        const w = Math.ceil(length + FRINGE * 2), h = Math.ceil(swing(length) * 1.2 + FRINGE) * 2, cells = [];
        for (let v = 0; v < VARIANTS; v++) {
            if (x + w > width) { x = 0; y += row; row = 0; }
            const px = x + FRINGE, py = y + h / 2;
            cells.push([x, y, w, h]);
            drawn.push(c => strike(c, px, py, length, n * 11 + v * 3 + 1));
            x += w; row = Math.max(row, h);
        }
        regions.strikes.push({ length, cells });
    });
    const canvas = createCanvas(width * PX, (y + row) * PX), c = canvas.getContext('2d');
    c.scale(PX, PX);
    drawn.forEach(draw => draw(c));
    fs.writeFileSync(`${ART}/marks.png`, canvas.toBuffer('image/png'));
    return [canvas, { pixels_per_unit: PX, ...regions }];
}

// --- the seats ---------------------------------------------------------------

// Where along the body, from its left edge to its right, for a creature facing left.
const PLACES = { flames: [.42, .72, .57], bubbles: [.36, .82, .62] };
const OWN = {
    // The spout on its neck: behind it there is only the neck, and then a leg.
    'spinecaster/walk': { flames: [.42, .62, .52], bubbles: [.38, .64, .52] },
    'spinecaster/volley': { flames: [.42, .62, .52], bubbles: [.38, .64, .52] },
    'spinecaster/burst': { flames: [.42, .62, .52], bubbles: [.38, .64, .52] },
    // Its wings beat, so the seats are on the body, where the wings are at their lowest.
    'sicklewing/walk': { ...PLACES, lowest: true },
};
const SKIP = ['burstback_fuse', 'burstback_embers'];  // a corpse: it wears nothing
const STEADY = 3;                                      // world units a back may move and still hold still

const field = (text, name) => (text.match(new RegExp('^' + name + ' = (.+)$', 'm')) || [])[1];
const middle = list => [...list].sort((a, b) => a - b)[list.length >> 1];
const round = v => Math.round(v * 1e4) / 1e4;

async function sheets() {
    const out = [];
    for (const file of fs.readdirSync('content/appearances').filter(f => f.endsWith('.tres')).sort()) {
        const look = file.slice(0, -5), text = fs.readFileSync('content/appearances/' + file, 'utf8');
        const found = text.match(/res:\/\/(art\/enemies\/([a-z0-9_]+\/[a-z0-9_]+)\.png)/);
        if (!found || SKIP.includes(look)) continue;
        const image = await loadImage(found[1]), frames = +field(text, 'frames');
        const layout = text.match(/res:\/\/(art\/[a-z0-9_\/]+\.json)/);
        const height = layout ? image.height * JSON.parse(fs.readFileSync(layout[1])).units_per_pixel : +field(text, 'height');
        out.push({ look, key: found[2], image, frames, w: image.width / frames, h: image.height, unit: image.height / height });
    }
    return out;
}

// Every length is a share of the cell's height, so a change of size in content/ needs no new file.
function measure(s) {
    const c = createCanvas(s.image.width, s.h).getContext('2d');
    c.drawImage(s.image, 0, 0);
    const data = c.getImageData(0, 0, s.image.width, s.h).data;
    const solid = (n, x, y) => data[(y * s.image.width + n * s.w + x) * 4 + 3] > 128;
    const tops = [], lows = [];
    for (let n = 0; n < s.frames; n++) {
        const top = [], low = [];
        for (let x = 0; x < s.w; x++) {
            let a = 0, b = s.h - 1;
            while (a < s.h && !solid(n, x, a)) a++;
            while (b >= 0 && !solid(n, x, b)) b--;
            top.push(a); low.push(b);
        }
        tops.push(top); lows.push(low);
    }
    const profile = tops[0].map((_, x) => middle(tops.map(t => t[x])));
    const filled = profile.map((y, x) => y < s.h ? x : -1).filter(x => x >= 0);
    const left = filled[0], right = filled[filled.length - 1];
    const feet = middle(lows.map(l => Math.max(...l))), top = Math.min(...profile);
    const reach = Math.max(1, Math.round(4 * s.unit));
    const places = OWN[s.key] || PLACES;
    const seat = (f, n) => {
        const x = Math.round(left + (right - left) * f);
        const near = n < 0 ? [profile[x]] : tops[n].slice(x - reach, x + reach + 1);
        return [round(x / s.h), round(Math.min(...near) / s.h)];
    };
    if (places.lowest) for (let x = 0; x < s.w; x++) profile[x] = tops.map(t => t[x]).sort((a, b) => a - b)[Math.floor(s.frames * .9)];
    const bends = !places.lowest && [...places.flames, ...places.bubbles].some(f => {
        const ys = tops.map((_, n) => seat(f, n)[1]).sort((a, b) => a - b), end = ys.length - 1;
        return (ys[Math.round(end * .9)] - ys[Math.round(end * .1)]) * s.h / s.unit > STEADY;
    });
    const all = names => (bends ? tops.map((_, n) => n) : [-1]).map(n => names.map(f => seat(f, n)).flat());
    return {
        left: round(left / s.h), right: round(right / s.h), top: round(top / s.h), feet: round(feet / s.h),
        flames: all(places.flames), bubbles: all(places.bubbles),
    };
}

function preview(list, marks, atlas, backs) {
    const cell = 230, across = 8, zoom = 1, each = 3;
    const rows = [];
    for (const s of list) for (let i = 0; i < (backs[s.key].flames.length > 1 ? each : 1); i++) rows.push([s, Math.floor(s.frames * i / each)]);
    const canvas = createCanvas(across * cell * zoom, Math.ceil(rows.length / across) * cell * zoom), c = canvas.getContext('2d');
    c.scale(zoom, zoom); c.fillStyle = '#4a4038'; c.fillRect(0, 0, 9999, 9999);
    const put = (r, x, y, w, h) => c.drawImage(atlas, r[0] * PX, r[1] * PX, r[2] * PX, r[3] * PX, x, y, w, h);
    rows.forEach(([s, n], i) => {
        const h = s.h / s.unit, w = s.w / s.unit, ox = (i % across) * cell + (cell - w) / 2, oy = Math.floor(i / across) * cell + (cell - h) / 2 + 12;
        const back = backs[s.key], k = Math.sqrt((back.feet - back.top) * h / 50);
        c.drawImage(s.image, n * s.w, 0, s.w, s.h, ox, oy, w, h);
        const f = back.flames[n % back.flames.length], b = back.bubbles[n % back.bubbles.length];
        [15, 16, 21].forEach((size, j) => {
            const z = size * k / FLAME.size, r = marks.flame;
            put([r.cell[0] + j * 3 * r.cell[2], r.cell[1], r.cell[2], r.cell[3]], ox + f[j * 2] * h - r.root[0] * z, oy + f[j * 2 + 1] * h + 4 * k - r.root[1] * z, r.cell[2] * z, r.cell[3] * z);
        });
        [0, 1, 2].forEach(j => { const z = Math.sqrt(k) * .8; put(marks.bubble.cell, ox + b[j * 2] * h - 8 * z, oy + b[j * 2 + 1] * h - (4 + j * 6) * k - 8 * z, 16 * z, 16 * z); });
        c.fillStyle = '#fff'; c.font = '11px Arial'; c.fillText(`${s.key} ${n}${back.flames.length > 1 ? ' bends' : ''}`, (i % across) * cell + 4, Math.floor(i / across) * cell + 12);
    });
    fs.writeFileSync(`${HERE}/preview.png`, canvas.toBuffer('image/png'));
}

(async () => {
    fs.mkdirSync(ART, { recursive: true });
    const [atlas, marks] = pictures();
    const list = await sheets(), backs = {};
    for (const s of list) backs[s.key] = measure(s);
    const line = o => JSON.stringify(o);
    const parts = Object.entries(marks).map(([k, v]) => `  "${k}": ${line(v)}`);
    const seats = Object.entries(backs).map(([k, v]) => `    "${k}": ${line(v)}`);
    fs.writeFileSync(`${ART}/marks.json`, `{\n${parts.join(',\n')},\n  "backs": {\n${seats.join(',\n')}\n  }\n}\n`);
    preview(list, marks, atlas, backs);
    console.log(list.length + ' sheets, ' + Object.values(backs).filter(b => b.flames.length > 1).length + ' bend');
})();
