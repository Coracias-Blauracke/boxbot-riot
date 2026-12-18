// Run from the project root: node output/enemies/spawn_mounds/draw.cjs [floor ...]
// Draws the five mounds (C, D, F, H, I) in the colours of every desert floor,
// or of the floors named, and writes each floor's FloorData beside them.
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const { drawMound, ids } = require('./mound.cjs');
const { PALETTES } = require('../../floors/desert/draw.cjs');
const filter = require('../gif_filter.cjs');

const fps = 20, frames = 30, release = 20;
const scale = 2, width = 160 * scale, height = 80 * scale, floor = 60 * scale;

// Each piece travels with a stone, including its rotation and bounce.
// Paths are the silhouette, broken face, local material and a chipped edge.
const fragments = {
    white_sand: [
        'M-10 2 L-5 -7 L2 -10 L7 -4 L10 2 L3 5 L-5 5 Z',
        'M-9 2 L-4 -6 L2 -9 L0 1 L-4 4 Z',
        'M1 1 L6 -4 L8 2 L3 4 Z',
        'M-4 -6 L2 -9 L-1 -3 L-7 0 Z',
    ],
    sandstone: [
        'M-11 -3 Q-2 -10 11 -5 L8 1 L4 0 L2 5 L-6 4 Z',
        'M-10 -3 Q-2 -8 10 -4 L6 -1 L2 -2 L0 3 L-5 2 Z',
        'M-9 -2 Q-2 -6 8 -4 L7 -2 Q-2 -4 -7 0 Z',
        'M-6 1 L-2 -2 L1 0 L-2 0 L-4 2 Z',
    ],
    ash: [
        'M-11 0 L-6 -6 L9 -5 L6 -1 L10 0 L6 4 L-8 4 Z',
        'M-9 0 L-5 -5 L7 -4 L4 -1 L7 0 L4 2 L-7 2 Z',
        'M-7 1 L-4 -5 L-1 -5 L-4 1 Z M-2 1 L1 -4 L4 -4 L1 1 Z',
        'M-6 -4 L-5 -5 L7 -4 L4 -3 Z',
    ],
    basalt: [
        'M-12 1 L-6 -5 L5 -7 L11 0 L6 5 L-8 4 Z',
        'M-10 1 L-5 -4 L5 -6 L9 -1 L4 2 L-7 2 Z',
        'M-8 3 L-3 -2 L1 -1 L4 -6 L7 -4 L2 1 L-2 0 Z',
        'M-9 0 L-5 -4 L1 -5 L-5 -2 Z',
    ],
    oasis: [
        'M-10 4 Q-10 -4 -4 -6 L-3 -3 L0 -7 L10 -7 L6 -2 L2 -2 L4 0 Q0 5 -10 4 Z',
        'M-9 3 L-5 -4 L-3 -1 L1 -6 L8 -6 Z',
        'M-8 3 L1 0 L-1 2 Z M-8 1 L-5 -4 L-5 -1 Z',
        'M-9 3 L1 -4 L7 -6 Z',
    ],
    moon_ruins: [
        'M-8 -7 L8 -6 L8 1 L4 5 L-8 4 Z',
        'M-7 -6 L7 -5 L7 0 L4 3 L-7 2 Z',
        'M-5 -5 L5 -4 L5 -2 L-2 -2 L-2 2 L-5 2 Z',
        'M0 0 L5 0 L3 2 L0 2 Z',
    ],
    fossil_bed: [
        'M-10 1 Q-7 -9 3 -8 L10 -3 L8 3 L3 5 L-6 4 Z',
        'M-9 1 Q-5 -8 3 -7 L9 -3 L6 2 L-4 3 Z',
        'M-6 2 Q-5 -6 3 -5 Q9 -3 4 1 L0 0 L2 -2 L4 -1 Q1 -6 -3 2 Z',
        'M-8 0 Q-6 -7 1 -7 L-4 -4 Z',
    ],
    amethyst: [
        'M-9 2 L-7 -5 L0 -3 L5 -11 L10 -4 L6 4 L-3 5 Z',
        'M-8 2 L-6 -4 L0 -1 L5 -10 L3 2 L-3 4 Z',
        'M5 -9 L9 -4 L5 3 L3 2 Z M-7 1 L-4 -2 L-2 3 Z',
        'M0 -1 L5 -10 L3 -3 Z M-7 -4 L-1 -2 L-5 -1 Z',
    ],
};

function lift(hex, amount) {
    return '#' + hex.slice(1).match(/../g).map(pair =>
        Math.min(255, parseInt(pair, 16) + amount).toString(16).padStart(2, '0')).join('');
}

function lift(hex, amount) {
    return '#' + hex.slice(1).match(/../g).map(pair =>
        Math.min(255, parseInt(pair, 16) + amount).toString(16).padStart(2, '0')).join('');
}

function terrain(name) {
    const p = PALETTES[name];
    return {fragment: fragments[name], colors: {
        low: p.seam, mid: lift(p.face, 12), top: lift(p.rim, 34), light: lift(p.rim, 68),
        shale: p.base, face: lift(p.face, 30), rim: lift(p.rim, 56), deep: p.ink,
        accent: lift(p.paint, 18),
    }};
}

// One strip of thirty frames per mound, beside the floor it is made of.
function strip(name, id, soil) {
    const sheet = createCanvas(frames * width, height);
    const c = sheet.getContext('2d');
    for (let n = 0; n < frames; n++) {
        c.save();
        c.translate(n * width + width / 2, floor);
        c.scale(scale, scale);
        drawMound(c, id, n / fps, soil);
        c.restore();
    }
    fs.writeFileSync(path.resolve('art/floors', name, 'spawn_mound_' + id + '.png'), sheet.toBuffer('image/png'));
    return { id, sheet };
}

function floor_data(name) {
    const ext = ids.map((id, i) =>
        `[ext_resource type="Texture2D" path="res://art/floors/${name}/spawn_mound_${id}.png" id="${i + 4}_mound_${id}"]`);
    const subs = ids.map((id, i) => `[sub_resource type="Resource" id="Resource_${id}"]
script = ExtResource("2_book")
sheet = ExtResource("${i + 4}_mound_${id}")
frames = ${frames}
height = ${height / scale}.0
offset = Vector2(0, ${(height / 2 - floor) / scale}.0)
frames_per_second = ${fps}.0
shadow_scale = 0.0
`);
    fs.writeFileSync(path.resolve('content/floors', name + '.tres'), `[gd_resource type="Resource" script_class="FloorData" format=3]

[ext_resource type="Script" path="res://core/data/floor_data.gd" id="1_floor"]
[ext_resource type="Script" path="res://core/data/flipbook_data.gd" id="2_book"]
[ext_resource type="Texture2D" path="res://art/floors/${name}/floor.png" id="3_floor"]
${ext.join('\n')}

${subs.join('\n')}
[resource]
script = ExtResource("1_floor")
texture = ExtResource("3_floor")
mounds = Array[ExtResource("2_book")]([${ids.map(id => `SubResource("Resource_${id}")`).join(', ')}])
`);
}

// Only the review GIFs simulate the actor and ground shadows.
function previewActor(c, bug, age) {
    const clamp = x => Math.min(1, Math.max(0, x));
    const ease = x => clamp(x) ** 2 * (3 - 2 * clamp(x));
    const shadow = (x, y, w, h) => {
        c.fillStyle = '#101119aa';
        c.beginPath();
        c.ellipse(x, y, w, h, 0, 0, 2 * Math.PI);
        c.fill();
    };
    shadow(0, 1, 39 * (1 - ease(age / .42)) * (.6 + .4 * ease(age + 1)), 8);
    if (age < 0) return;
    const exit = ease(age / .18), dx = Math.max(0, age - .25) * 215;
    c.save();
    c.globalAlpha = 1 - ease((age - .58) / .25);
    shadow(-dx, 0, 37 * exit, 6 * exit);
    c.beginPath();
    c.rect(-80, -60, 160, 62);
    c.clip();
    c.translate(-dx, 34 * (1 - exit) - 4 * Math.sin(Math.PI * clamp(age / .23)));
    c.rotate(.17 * (1 - exit));
    c.drawImage(bug, 256 * (Math.floor(dx / 9) % 16), 0, 256, 120, -48, -41.4, 96, 45);
    c.restore();
}

// All five mounds of one floor side by side, on that floor's own colour.
function preview(name, clips, bug) {
    const zoom = 1.4;
    const w = 160 * zoom, h = 80 * zoom + 40;
    const canvas = createCanvas(w * clips.length, h);
    const c = canvas.getContext('2d');
    const images = [];
    for (let n = 0; n < 2 * fps; n++) {
        c.fillStyle = PALETTES[name].base;
        c.fillRect(0, 0, canvas.width, h);
        clips.forEach(({id, sheet}, i) => {
            c.save();
            c.translate((i + .5) * w, 0);
            c.fillStyle = '#dad7ce';
            c.font = 'bold 18px Segoe UI';
            c.textAlign = 'center';
            c.fillText(id.toUpperCase(), 0, 28);
            c.translate(0, 40 + zoom * floor / scale);
            c.scale(zoom, zoom);
            previewActor(c, bug, (n - release) / fps);
            if (n < frames) c.drawImage(sheet, n * width, 0, width, height,
                -width / (2 * scale), -floor / scale, width / scale, height / scale);
            c.restore();
        });
        images.push(canvas.toBuffer('image/png'));
    }
    execFileSync('ffmpeg', ['-loglevel', 'error', '-y', '-framerate', String(fps),
        '-f', 'image2pipe', '-vcodec', 'png', '-i', '-', '-filter_complex', filter,
        '-loop', '0', path.join(__dirname, name + '.gif')], { input: Buffer.concat(images) });
}

async function main() {
    const requested = [...new Set(process.argv.slice(2).map(name => name.toLowerCase()))];
    const names = requested.length ? requested : Object.keys(fragments);
    const unknown = names.filter(name => !fragments[name] || !PALETTES[name]);
    if (unknown.length) throw new Error('Unknown floor ' + unknown.join(', ') + '; choose from ' + Object.keys(fragments).join(', '));
    const bug = await loadImage('art/enemies/scuttleback/walk.png');
    fs.mkdirSync('content/floors', { recursive: true });
    for (const name of names) {
        const soil = terrain(name);
        const clips = ids.map(id => strip(name, id, soil));
        floor_data(name);
        preview(name, clips, bug);
    }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
