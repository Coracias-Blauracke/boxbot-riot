'use strict';

const assert = require('node:assert/strict');
const {createCanvas: create_canvas, Path2D: Shape} = require('@napi-rs/canvas');
const sharp = require('sharp');

const scale = 2;
const gap = 8;
const overlap = 48;
const align = n => Math.ceil(n / 4) * 4;
const counts = {
    band_top: 4, band_bottom: 4, band_side: 4,
    corner_top_left: 1, corner_top_right: 1, corner_bottom_left: 1, corner_bottom_right: 1,
    prop_top: 4, prop_bottom: 5, prop_side: 4,
};

// Independent streams keep edits to one piece from moving any other piece.
function range_for(key) {
    let state = 2166136261;
    for (const ch of key) state = Math.imul(state ^ ch.codePointAt(0), 16777619);
    return (low, high) => {
        state = (state + 0x6d2b79f5) | 0;
        let x = Math.imul(state ^ (state >>> 15), state | 1);
        x ^= x + Math.imul(x ^ (x >>> 7), x | 61);
        return low + (high - low) * ((x ^ (x >>> 14)) >>> 0) / 4294967296;
    };
}

function drawing(c, ink) {
    function paint(shape, fill, width, stroke) {
        if (fill) {
            c.fillStyle = fill;
            c.fill(shape);
        }
        if (width) {
            c.lineWidth = width;
            c.strokeStyle = stroke;
            c.stroke(shape);
        }
    }
    function poly(points, fill, width = 2, stroke = ink) {
        const shape = new Shape();
        shape.moveTo(points[0], points[1]);
        for (let i = 2; i < points.length; i += 2) shape.lineTo(points[i], points[i + 1]);
        if (fill) shape.closePath();
        paint(shape, fill, width, stroke);
    }
    function path(d, fill, width = 2, stroke = ink) {
        paint(new Shape(d), fill, width, stroke);
    }
    function circ(x, y, radius, fill, width = 1.6) {
        const shape = new Shape();
        shape.arc(x, y, radius, 0, Math.PI * 2);
        paint(shape, fill, width, ink);
    }
    function at(x, y, angle, size, draw) {
        c.save();
        c.translate(x, y);
        c.rotate(angle);
        c.scale(size, size);
        draw();
        c.restore();
    }
    return {poly, circ, at, path, line: (d, color, width = 2) => path(d, null, width, color)};
}

function lightness(rgb) {
    const linear = rgb.map(n => n <= 10 ? n / 3294.6 : ((n / 255 + 0.055) / 1.055) ** 2.4);
    const y = 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
    return y <= 216 / 24389 ? y * 24389 / 27 : 116 * Math.cbrt(y) - 16;
}

function color_lightness(hex) {
    assert.match(hex, /^#[0-9a-f]{6}$/i);
    return lightness([...Buffer.from(hex.slice(1), 'hex')]);
}

// All drawing coordinates are relative to the movement line, in world units.
// Inspect pixels before trimming so a clipped drawing cannot pass validation.
function raster(spec, seed) {
    const {id, kind, stride = 0, draw} = spec;
    const band = kind.startsWith('band_');
    const corner = kind.startsWith('corner_');
    const side = kind.endsWith('_side');
    const top = kind.endsWith('_top');
    const left_corner = kind.endsWith('_left');
    const top_corner = kind.startsWith('corner_top');
    assert.match(id, /^[a-z][a-z0-9_]*$/);
    assert(Object.hasOwn(counts, kind), id);
    assert(band ? Number.isInteger(stride) && stride >= 240 && stride <= 360 : stride === 0, id);
    const half = stride / 2 + overlap;
    const origin = 256 * scale;
    const size = origin * 2;
    const canvas = create_canvas(size, size);
    const c = canvas.getContext('2d');
    c.setTransform(scale, 0, 0, scale, origin, origin);
    c.lineJoin = c.lineCap = 'round';
    draw(c, range_for(seed + '/' + id));
    const pixels = c.getImageData(0, 0, size, size).data;
    const index = (x, y) => 4 * (y * size + x);
    let x0 = size, y0 = size, x1 = 0, y1 = 0, weight = 0, sum = 0;
    const colors = new Map();
    for (let y = 0; y < size; y++) {
        for (let x = 0; x < size; x++) {
            const offset = index(x, y);
            const alpha = pixels[offset + 3];
            if (!alpha) continue;
            x0 = Math.min(x0, x);
            y0 = Math.min(y0, y);
            x1 = Math.max(x1, x + 1);
            y1 = Math.max(y1, y + 1);
            const red = pixels[offset], green = pixels[offset + 1], blue = pixels[offset + 2];
            const key = red * 65536 + green * 256 + blue;
            if (!colors.has(key)) colors.set(key, lightness([red, green, blue]));
            sum += colors.get(key) * alpha;
            weight += alpha;
            if (corner) {
                const dx = (x + 0.5 - origin) * (left_corner ? 1 : -1);
                const dy = (y + 0.5 - origin) * (top_corner ? 1 : -1);
                if (Math.min(dx, dy) > 24 * scale) throw Error(id + ' intrudes past corner limit');
            }
        }
    }
    assert(weight && x0 > 0 && y0 > 0 && x1 < size && y1 < size, id + ' empty or clipped');
    const extents = [origin - x0, origin - y0, x1 - origin, y1 - origin].map(n => n / scale);
    const [west, north, east, south] = extents;
    const span = side ? north + south : west + east;
    const inward = side ? east : top ? south : north;
    const outward = side ? west : top ? north : south;
    const dimensions = id + ' [left, top, right, bottom] ' + extents.join(', ');
    if (corner) {
        // Nothing is painted under the rubble: the game carries the floor on beneath it.
        assert(west <= (left_corner ? 96 : 160) && east <= (left_corner ? 160 : 96) &&
            north <= (top_corner ? 96 : 160) && south <= (top_corner ? 160 : 96), dimensions);
    } else if (band) {
        assert(outward > 64 && outward <= 96 && inward <= 16 && span > stride && span <= 2 * half, dimensions);
    } else {
        const [min_inward, max_inward] = spec.inward_range ?? [40, 80];
        assert(span >= 60 && span <= 200 && inward >= min_inward && inward <= max_inward &&
            outward > 0 && outward <= 64, dimensions);
    }

    const w = align(x1 - x0 + 4), h = align(y1 - y0 + 4);
    const pivot = [origin - x0 + 2, origin - y0 + 2];
    if (!band && !corner) {
        const axis = side ? 1 : 0;
        pivot[axis] = 2 + Math.floor(span * scale / 2);
    }
    assert(pivot[0] > 0 && pivot[0] < w && pivot[1] > 0 && pivot[1] < h, dimensions);
    const data = Buffer.alloc(w * h * 4);
    for (let y = y0; y < y1; y++) {
        data.set(pixels.subarray(index(x0, y), index(x1, y)), ((y - y0 + 2) * w + 2) * 4);
    }
    const meta = {id, kind, rect: [0, 0, w, h], pivot, stride: stride * scale, mirror: !corner};
    return {meta, data, sum, weight, span, inward};
}

function separate([x, y, w, h], [a, b, u, v], margin = 0) {
    return x + w + margin <= a || a + u + margin <= x ||
        y + h + margin <= b || b + v + margin <= y;
}

// Place the longest pieces first. Free rectangles can overlap one another,
// so split every intersecting rectangle after placing a cell.
function pack(tiles) {
    let free = [[gap, gap, 4096 - gap, 2048 - gap]];
    let width = 0, height = 0;
    const length = tile => Math.max(...tile.meta.rect.slice(2));
    for (const {meta} of [...tiles].sort((a, b) => length(b) - length(a))) {
        const w = meta.rect[2] + gap, h = meta.rect[3] + gap;
        const fits = free.filter(box => box[2] >= w && box[3] >= h);
        assert(fits.length, 'Atlas overflow at ' + meta.id);
        const [x, y] = fits.sort((a, b) => a[1] - b[1] || a[0] - b[0])[0];
        meta.rect[0] = x;
        meta.rect[1] = y;
        width = Math.max(width, x + w);
        height = Math.max(height, y + h);
        const next = [];
        for (const box of free) {
            const [a, b, u, v] = box;
            if (separate(box, [x, y, w, h])) {
                next.push(box);
                continue;
            }
            if (a < x) next.push([a, b, x - a, v]);
            if (b < y) next.push([a, b, u, y - b]);
            if (a + u > x + w) next.push([x + w, b, a + u - x - w, v]);
            if (b + v > y + h) next.push([a, y + h, u, b + v - y - h]);
        }
        free = next.filter(([a, b, u, v], i) => !next.some(([x, y, w, h], j) =>
            i !== j && x <= a && y <= b && x + w >= a + u && y + h >= b + v &&
            (j < i || w > u || h > v)));
    }
    assert(width <= 4096 && height <= 2048 && height % 4 === 0);
    const rgba = Buffer.alloc(width * height * 4);
    for (const [i, {meta, data}] of tiles.entries()) {
        const [x, y, w, h] = meta.rect;
        assert(meta.rect.every(n => n % 4 === 0) && x >= gap && y >= gap &&
            x + w + gap <= width && y + h + gap <= height, meta.id);
        for (let j = 0; j < i; j++) assert(separate(meta.rect, tiles[j].meta.rect, gap), meta.id);
        for (let row = 0; row < h; row++) {
            const start = row * w * 4;
            for (let col = 0; col < w; col++) {
                if (row && row < h - 1 && col && col < w - 1) continue;
                assert(data[start + col * 4 + 3] === 0, meta.id + ' touches cell edge');
            }
            data.copy(rgba, ((y + row) * width + x) * 4, start, start + w * 4);
        }
    }
    return {rgba, width, height};
}

// Carry edge RGB into transparent texels without changing coverage. Start
// with solid donors before partially covered ones to avoid dark fringes.
function bleed({rgba, width, height}) {
    const seen = new Uint8Array(width * height);
    let front = [];
    const offsets = [-1, 1, -width, width, -width - 1, -width + 1, width - 1, width + 1];
    for (let i = 0; i < seen.length; i++) {
        if (!rgba[4 * i + 3]) continue;
        seen[i] = 1;
        if (offsets.some(d => !rgba[4 * (i + d) + 3])) front.push(i);
    }
    front.sort((a, b) => rgba[b * 4 + 3] - rgba[a * 4 + 3]);
    for (let layer = 0; layer < gap; layer++) {
        const next = [];
        for (const i of front) {
            for (const d of offsets) {
                const j = i + d;
                if (seen[j]) continue;
                seen[j] = 1;
                for (let k = 0; k < 3; k++) rgba[j * 4 + k] = rgba[i * 4 + k];
                next.push(j);
            }
        }
        front = next;
    }
}

async function build({base, ground, backdrop, pieces}, seed) {
    const limit = color_lightness(base);
    assert(limit <= 35 && color_lightness(backdrop) <= color_lightness(ground), 'Invalid palette');
    assert(new Set(pieces.map(p => p.id)).size === pieces.length, 'Duplicate piece ID');
    const tiles = pieces.map(piece => raster(piece, seed));
    for (const [kind, count] of Object.entries(counts)) {
        const group = tiles.filter(tile => tile.meta.kind === kind);
        assert.equal(group.length, count, kind);
        if (kind.startsWith('prop_')) {
            assert(group.some(t => t.span <= 100) && group.some(t => t.span >= 135), kind + ' sizes');
        }
    }
    const average = tiles.reduce((n, t) => n + t.sum, 0) / tiles.reduce((n, t) => n + t.weight, 0);
    assert(average <= limit + 6, 'Walls too bright');
    const atlas = pack(tiles);
    bleed(atlas);
    const {rgba, width, height} = atlas;
    const png = await sharp(rgba, {raw: {width, height, channels: 4}}).png().toBuffer();
    const manifest = {version: 1, pixels_per_unit: scale, ground, backdrop, pieces: tiles.map(t => t.meta)};
    console.log(tiles.length + ' pieces, ' + width + 'x' + height +
        ', L* floor ' + limit.toFixed(1) + ', wall ' + average.toFixed(1));
    return {png, manifest};
}

module.exports = {build, drawing, overlap};
