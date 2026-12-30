// One picture worn by the robot, and where it goes: an AppearanceLayer.
const { createCanvas } = require('@napi-rs/canvas');
const fs = require('node:fs');
const path = require('node:path');
const { PIXELS_PER_UNIT, frameScale, enterFrame } = require('./shell.cjs');

// AppearanceLayer.Place
const PLACES = ['behind', 'on_torso', 'on_head', 'behind_head', 'in_front'];
const scale = frameScale(PIXELS_PER_UNIT);

function save(file, canvas) {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, canvas.toBuffer('image/png'));
}

// A layer is cut to whole world units with one clear unit round the drawing.
function layer(file, paint) {
    const half = 100 * PIXELS_PER_UNIT;
    const canvas = createCanvas(half * 2, half * 2);
    const ctx = canvas.getContext('2d');
    ctx.translate(half, half);
    ctx.lineCap = 'round';
    enterFrame(ctx, scale);
    paint(ctx);
    const { data } = ctx.getImageData(0, 0, half * 2, half * 2);
    const [xs, ys] = [[], []];
    for (let y = 0; y < half * 2; y++) {
        for (let x = 0; x < half * 2; x++) {
            if (data[(y * half * 2 + x) * 4 + 3]) xs.push(x), ys.push(y);
        }
    }
    const low = list => Math.floor(list.reduce((a, b) => Math.min(a, b)) / PIXELS_PER_UNIT) - 1;
    const high = list => Math.ceil((list.reduce((a, b) => Math.max(a, b)) + 1) / PIXELS_PER_UNIT) + 1;
    const [left, top, right, bottom] = [low(xs), low(ys), high(xs), high(ys)];
    const picture = createCanvas((right - left) * PIXELS_PER_UNIT, (bottom - top) * PIXELS_PER_UNIT);
    picture.getContext('2d').drawImage(canvas, -left * PIXELS_PER_UNIT, -top * PIXELS_PER_UNIT);
    save(file, picture);
    return { offset: [(left + right) / 2 - 100, (top + bottom) / 2 - 100], height: bottom - top };
}

module.exports = { PLACES, save, layer };
