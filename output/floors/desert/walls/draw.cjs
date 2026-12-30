'use strict';

// node output/floors/desert/walls/draw.cjs [floor ...] [--seed=42]
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {createCanvas: create_canvas, loadImage: load_image} = require('@napi-rs/canvas');
const {build} = require('./common.cjs');

const art = path.resolve(__dirname, '../../../../art');
const floors = {
    sandstone: require('./sandstone.cjs'),
    fossil_bed: require('./fossil_bed.cjs'),
    ash: require('./ash.cjs'),
    oasis: require('./oasis.cjs'),
    white_sand: require('./white_sand.cjs'),
    moon_ruins: require('./moon_ruins.cjs'),
    basalt: require('./basalt.cjs'),
    amethyst: require('./amethyst.cjs'),
};

// This is a fixed visual test, independent of the runtime placement algorithm.
// The extra margin reveals the whole 96-unit band and its transition to backdrop.
async function preview(name, {png, manifest}) {
    const {pieces, pixels_per_unit: scale} = manifest;
    const width = 2048, height = 1536, margin = 128;
    const canvas = create_canvas((width + 2 * margin) * scale, (height + 2 * margin) * scale);
    const c = canvas.getContext('2d');
    const [atlas, floor, body, head, foot, hand, scuttleback, archback, shinglehide] = await Promise.all([
        load_image(png),
        ...['floors/' + name + '/floor', 'robots/base/body', 'robots/base/head', 'robots/base/foot', 'robots/base/hand_back',
            'enemies/scuttleback/walk', 'enemies/archback/crawl', 'enemies/shinglehide/walk']
            .map(file => load_image(path.join(art, file + '.png'))),
    ]);
    c.fillStyle = manifest.backdrop;
    c.fillRect(0, 0, canvas.width, canvas.height);
    c.scale(scale, scale);
    c.translate(margin, margin);
    // Under the wall the game mirrors the floor on and fades it into the ground.
    const under = 72;
    for (const i of [-1, 0, 1]) for (const j of [-1, 0, 1]) {
        c.save();
        c.beginPath();
        c.rect(-under, -under, width + 2 * under, height + 2 * under);
        c.clip();
        c.translate(i ? width * (i + 1) : 0, j ? height * (j + 1) : 0);
        c.scale(i ? -1 : 1, j ? -1 : 1);
        c.drawImage(floor, 0, 0, width, height);
        c.restore();
    }
    c.strokeStyle = manifest.ground;
    for (let depth = 16; depth < 96; depth++) {
        c.globalAlpha = Math.min(1, (depth - 16) / (under - 16));
        c.strokeRect(-depth - 0.5, -depth - 0.5, width + 2 * depth + 1, height + 2 * depth + 1);
    }
    c.globalAlpha = 1;

    const catalog = new Map(pieces.map(p => [p.id, p]));
    const used = new Set();
    function place(id, x, y, flip = false) {
        const part = catalog.get(id);
        assert(part && (!flip || part.mirror), 'Invalid preview placement: ' + id);
        used.add(id);
        const [px, py] = part.pivot;
        const [u, v, w, h] = part.rect;
        c.save();
        c.translate(x, y);
        c.scale((flip ? -1 : 1) / scale, 1 / scale);
        c.drawImage(atlas, u, v, w, h, -px, -py, w, h);
        c.restore();
    }
    for (const [vertical, y] of [['top', 0], ['bottom', height]]) {
        place('corner_' + vertical + '_left', 0, y);
        place('corner_' + vertical + '_right', width, y);
    }
    function course(edge, fixed, order, right = false) {
        const side = edge === 'side';
        let cursor = 160;
        for (const [index, letter] of [...order].entries()) {
            const id = edge + '_rubble_' + letter;
            const step = catalog.get(id).stride / scale;
            const middle = cursor + step / 2;
            place(id, side ? fixed : middle, side ? middle : fixed, side ? right : index % 2 === 1);
            cursor += step;
        }
        assert.equal(cursor + 160, side ? height : width);
    }
    course('top', 0, 'abacda');
    course('bottom', height, 'dacaba');
    course('side', 0, 'bcda');
    course('side', width, 'cadb', true);
    const layout = floors[name].preview_layout;
    for (const [id, x] of layout.top) {
        place(id, x, 0, x > 1400);
    }

    // Guide behind actors and foreground props, never part of the atlas.
    c.save();
    c.setLineDash([12, 8]);
    c.strokeStyle = '#b7eee2';
    c.lineWidth = 1.5;
    c.strokeRect(0, 0, width, height);
    c.restore();

    function robot(x, y) {
        c.save();
        c.translate(x, y);
        for (const sign of [-1, 1]) {
            c.save();
            c.scale(sign, 1);
            c.drawImage(foot, 0, 18.5, 22, 19);
            c.drawImage(hand, 22, -9, 15, 17);
            c.restore();
        }
        const bw = 60 * body.width / body.height;
        for (const layer of [body, head]) c.drawImage(layer, -bw / 2, -44, bw, 60);
        c.restore();
    }
    function enemy(image, frames, h, x, y, frame) {
        const cell = image.width / frames;
        const w = h * cell / image.height;
        c.beginPath();
        c.ellipse(x, y + h * 0.32, w * 0.37, h * 0.13, 0, 0, 2 * Math.PI);
        c.fillStyle = 'rgba(10,12,16,0.34)';
        c.fill();
        c.drawImage(image, frame * cell, 0, cell, image.height, x - w / 2, y - h / 2, w, h);
    }
    robot(965, 0);
    robot(0, 712);
    robot(width, 1010);
    robot(1015, height);
    robot(0, 0);
    enemy(scuttleback, 16, 45, 621, height - 46, 2);
    enemy(scuttleback, 16, 45, 382, 126, 5);
    enemy(shinglehide, 14, 86.4, 1370, 179, 2);
    enemy(archback, 24, 72, 179, 1020, 4);
    enemy(scuttleback, 16, 45, 1912, 658, 8);
    enemy(archback, 24, 72, 1615, 1320, 1);
    enemy(shinglehide, 14, 86.4, 795, 904, 9);
    for (const [id, x, flip] of layout.bottom) {
        place(id, x, height, flip);
    }
    for (const [id, left, right] of layout.side) {
        place(id, 0, left);
        place(id, width, right, true);
    }
    assert.equal(used.size, pieces.length);
    return canvas.toBuffer('image/png');
}

async function main(args) {
    const names = new Set();
    let seed = '42';
    for (const arg of args) {
        if (arg.startsWith('--seed=') && arg.length > 7) seed = arg.slice(7);
        else if (Object.hasOwn(floors, arg)) names.add(arg);
        else throw Error('Expected --seed=<value> or one of: ' + Object.keys(floors).join(', '));
    }
    if (!names.size) Object.keys(floors).forEach(name => names.add(name));
    for (const name of names) {
        const result = await build(floors[name], name + '/' + seed);
        const image = await preview(name, result);
        const dir = path.join(art, 'floors', name);
        fs.writeFileSync(path.join(dir, 'walls.png'), result.png);
        fs.writeFileSync(path.join(dir, 'walls.json'), JSON.stringify(result.manifest, null, 2) + '\n');
        fs.writeFileSync(path.join(__dirname, name + '_preview.png'), image);
        console.log('Rendered ' + name + ' with seed ' + seed);
    }
}

if (require.main === module) main(process.argv.slice(2)).catch(error => {
    console.error(error.message);
    process.exitCode = 1;
});
