// Run from the project root: node output/enemies/spawn_mounds/draw.cjs [C D F H I]
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const { drawMound, ids } = require('./mound.cjs');
const filter = require('../gif_filter.cjs');

const fps = 20, frames = 30, release = 20;
const scale = 3, width = 160 * scale, height = 80 * scale, floor = 60 * scale;
const art = path.resolve('art/enemies/spawn_mounds');

function build(id) {
    const name = 'spawn_mound_' + id;
    const sheet = createCanvas(frames * width, height);
    const cells = sheet.getContext('2d');
    for (let n = 0; n < frames; n++) {
        const cell = createCanvas(width, height);
        const c = cell.getContext('2d');
        c.translate(width / 2, floor);
        c.scale(scale, scale);
        drawMound(c, id, n / fps);
        cells.drawImage(cell, n * width, 0);
    }
    fs.writeFileSync(path.join(art, name + '.png'), sheet.toBuffer('image/png'));
    fs.writeFileSync(path.resolve('content/appearances', name + '.tres'), `[gd_resource type="Resource" script_class="FlipbookData" format=3]

[ext_resource type="Script" path="res://core/data/flipbook_data.gd" id="1_book"]
[ext_resource type="Texture2D" path="res://art/enemies/spawn_mounds/${name}.png" id="2_sheet"]

[resource]
script = ExtResource("1_book")
sheet = ExtResource("2_sheet")
frames = ${frames}
height = ${height / scale}.0
offset = Vector2(0, ${(height / 2 - floor) / scale}.0)
frames_per_second = ${fps}.0
shadow_scale = 0.0
`);
    return { id, name, sheet };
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

function preview(name, clips, bug) {
    const zoom = clips.length === 1 ? 3 : 1.4;
    const w = 160 * zoom, h = 80 * zoom + 40;
    const canvas = createCanvas(w * clips.length, h);
    const c = canvas.getContext('2d');
    const images = [];
    for (let n = 0; n < 2 * fps; n++) {
        c.fillStyle = '#1C1F29';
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
    const requested = [...new Set(process.argv.slice(2).map(id => id.toLowerCase()))];
    if (requested.some(id => !ids.includes(id))) throw new Error('Choose from ' + ids.join(', '));
    const bug = await loadImage('art/enemies/scuttleback/walk.png');
    fs.mkdirSync(art, { recursive: true });
    const clips = (requested.length ? requested : ids).map(build);
    for (const clip of clips) preview(clip.name, [clip], bug);
    if (!requested.length) preview('spawn_mounds', clips, bug);
}

main().catch(error => { console.error(error); process.exitCode = 1; });
