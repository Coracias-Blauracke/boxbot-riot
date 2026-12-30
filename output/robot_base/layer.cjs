// One picture worn by the robot, and where it goes: an AppearanceLayer.
const { createCanvas } = require('@napi-rs/canvas');
const fs = require('node:fs');
const path = require('node:path');
const { PIXELS_PER_UNIT, frameScale, enterFrame } = require('./shell.cjs');

// AppearanceLayer.Place
const PLACES = ['behind', 'on_torso', 'on_head', 'behind_head', 'in_front', 'on_hand', 'on_foot', 'on_leg'];
// AppearanceLayer.Plays
const PLAYS = ['always', 'walking', 'attacking'];
const scale = frameScale(PIXELS_PER_UNIT);

function save(file, canvas) {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, canvas.toBuffer('image/png'));
}

// A layer is cut to whole world units with one clear unit round the drawing. One that moves
// is a row of frames cut alike, and `paint` gets the number of the frame. On a hand, a foot
// or a leg the origin is the middle of that part and a unit is a world unit.
function layer(file, paint, { place, frames = 1 } = {}) {
    const half = 100 * PIXELS_PER_UNIT;
    const drawings = Array.from({ length: frames }, (_, frame) => {
        const canvas = createCanvas(half * 2, half * 2);
        const ctx = canvas.getContext('2d');
        ctx.translate(half, half);
        ctx.lineCap = 'round';
        if (['on_hand', 'on_foot', 'on_leg'].includes(place)) {
            ctx.scale(PIXELS_PER_UNIT, PIXELS_PER_UNIT);
            ctx.lineJoin = 'round';
        } else {
            enterFrame(ctx, scale);
        }
        paint(ctx, frame);
        return canvas;
    });
    const [xs, ys] = [[], []];
    for (const canvas of drawings) {
        const { data } = canvas.getContext('2d').getImageData(0, 0, half * 2, half * 2);
        for (let y = 0; y < half * 2; y++) {
            for (let x = 0; x < half * 2; x++) {
                if (data[(y * half * 2 + x) * 4 + 3]) xs.push(x), ys.push(y);
            }
        }
    }
    const low = list => Math.floor(list.reduce((a, b) => Math.min(a, b)) / PIXELS_PER_UNIT) - 1;
    const high = list => Math.ceil((list.reduce((a, b) => Math.max(a, b)) + 1) / PIXELS_PER_UNIT) + 1;
    const [left, top, right, bottom] = [low(xs), low(ys), high(xs), high(ys)];
    const [width, height] = [right - left, bottom - top].map(size => size * PIXELS_PER_UNIT);
    const picture = createCanvas(width * frames, height);
    const ctx = picture.getContext('2d');
    drawings.forEach((canvas, i) => ctx.drawImage(canvas,
        left * PIXELS_PER_UNIT, top * PIXELS_PER_UNIT, width, height, i * width, 0, width, height));
    save(file, picture);
    return { offset: [(left + right) / 2 - 100, (top + bottom) / 2 - 100], height: bottom - top };
}

module.exports = { PLACES, PLAYS, save, layer };
