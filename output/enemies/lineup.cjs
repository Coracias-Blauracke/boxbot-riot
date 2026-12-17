// Every enemy with painted art, side by side on one floor at the size the game
// draws it, beside the player's robot for scale (lineup.png), and the same
// enemies walking, three to a row, for sending to people (lineup.gif). Run from
// the project root using the Scuttleback toolchain in ENEMY_ART_GUIDE.md.
//
// Sizes, offsets, colliders and stats are READ from content/, never typed here,
// so the picture cannot drift from the game. Each creature is its first walk
// frame, taken from the full-resolution drawing its generator writes beside
// itself (<species>.png, four times the sheet's frame). A creature drawn in
// layers (LayeredFlipbookData) is placed by its layers.json, as the game does.
const { createCanvas, loadImage } = require('@napi-rs/canvas');
const sharp = require('sharp');
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');

const scale = 8;              // pixels per world unit; the game's closest zoom on 4K is 2
const gap = 18, margin = 36;  // world units
const background = '#1C1F29', ink = '#E8E2D4', muted = '#9A968C';
const MAX_HP = 0, ARMOR = 3, MOVEMENT_SPEED = 14;  // StatTypes.Stat

function field(text, name) {
    const m = text.match(new RegExp('^' + name + ' = (.+)$', 'm'));
    return m ? m[1].trim() : null;
}
function stats(text) {
    const out = {};
    for (const block of text.split('[sub_resource')) {
        const stat = block.match(/^stat = (\d+)$/m), value = block.match(/^value = ([\d.]+)$/m);
        if (stat && value && /^modifier_type = 0$/m.test(block)) out[+stat[1]] = +value[1];
    }
    return out;
}
function translations() {
    const po = fs.readFileSync('content/locale/en.po', 'utf8');
    const out = {};
    for (const m of po.matchAll(/msgid "([^"]+)"\r?\nmsgstr "([^"]*)"/g)) out[m[1]] = m[2];
    return out;
}

function enemies() {
    const names = translations();
    const out = [];
    for (const file of fs.readdirSync('content/enemies').filter(f => f.endsWith('.tres')).sort()) {
        const text = fs.readFileSync(path.join('content/enemies', file), 'utf8');
        const look = text.match(/path="res:\/\/(content\/appearances\/[a-z0-9_]+\.tres)"/);
        if (!look || !/^flipbook = /m.test(text)) continue;
        const book = fs.readFileSync(look[1], 'utf8');
        const sheet = book.match(/path="res:\/\/(art\/enemies\/([a-z0-9_]+)\/[a-z0-9_]+\.png)"/);
        const offset = (field(book, 'offset') || 'Vector2(0, 0)').match(/Vector2\(([-\d.]+), ([-\d.]+)\)/);
        const s = stats(text);
        const layout = book.match(/path="res:\/\/(art\/[a-z0-9_\/]+\.json)"/);
        if (layout) {
            out.push(layered(text, book, layout[1], names, s));
            continue;
        }
        out.push({
            name: names[JSON.parse(field(text, 'display_key'))],
            species: sheet[2],
            frames: +field(book, 'frames'),
            height: +field(book, 'height'),
            offsetY: +offset[2],
            collider: +field(text, 'collider_radius'),
            hp: s[MAX_HP] || 0,
            armor: s[ARMOR] || 0,
            speed: s[MOVEMENT_SPEED] || 0,
            cycle: +field(book, 'cycle_length'),
            // FlipbookData.timed_loop: played by the clock, not by distance.
            timed: field(book, 'timed_loop') === 'true',
            fps: +(field(book, 'frames_per_second') ?? 20),
            sheet: sheet[1],
            // Actor._draw_flipbook: the floor 0.42 of the height below the
            // centre, a round shadow shadow_scale (0.42 unless authored) of
            // the width across.
            shadowScale: +(field(book, 'shadow_scale') ?? 0.42),
            foot: +field(book, 'height') * 0.92,
            shadowX: 0, shadowRx: 0, shadowRatio: 0.22,
        });
        const bug = out[out.length - 1];
        bug.draw = (ctx, frame, left, top) => ctx.drawImage(bug.image, frame * bug.cell, 0, bug.cell,
            bug.image.height, left, top, bug.width, bug.height);
    }
    // Smallest first, so the eye reads the row as a size ladder.
    return out.sort((a, b) => a.collider - b.collider || a.name.localeCompare(b.name));
}

// A body and a head on one walk clock: the picture is the box round both
// cells, the floor and shadow come from the layout. Its frames are composed from
// the game's own sheets, head first so the body covers the end of the neck.
function layered(text, book, layoutPath, names, s) {
    const data = JSON.parse(fs.readFileSync(layoutPath, 'utf8'));
    const dir = path.dirname(layoutPath), k = data.units_per_pixel;
    const body = { ...data.sheets.body_walk, at: data.body_origin };
    const head = { ...data.sheets.head_idle, at: data.idle_origin };
    const x0 = Math.min(body.at.x, head.at.x), y0 = Math.min(body.at.y, head.at.y);
    const x1 = Math.max(body.at.x + body.width, head.at.x + head.width);
    const y1 = Math.max(body.at.y + body.height, head.at.y + head.height);
    const bug = {
        name: names[JSON.parse(field(text, 'display_key'))],
        species: path.basename(dir),
        frames: +field(book, 'frames'),
        width: (x1 - x0) * k,
        height: (y1 - y0) * k,
        collider: +field(text, 'collider_radius'),
        hp: s[MAX_HP] || 0, armor: s[ARMOR] || 0, speed: s[MOVEMENT_SPEED] || 0,
        cycle: +field(book, 'cycle_length'),
        foot: (data.shadow.y - y0) * k,
        shadowX: (data.shadow.x - (x0 + x1) / 2) * k,
        shadowRx: data.shadow.rx * k, shadowRatio: data.shadow.ry / data.shadow.rx,
        layers: [head, body],
    };
    bug.load = async () => {
        for (const layer of bug.layers) layer.image = await loadImage(path.join(dir, layer.file));
    };
    bug.draw = (ctx, frame, left, top) => {
        for (const layer of bug.layers)
            ctx.drawImage(layer.image, frame * layer.width, 0, layer.width, layer.height,
                left + (layer.at.x - x0) * k, top + (layer.at.y - y0) * k, layer.width * k, layer.height * k);
    };
    return bug;
}

// The robot's sources are large and untrimmed; prepare_art trims them, so trim
// them the same way and draw them at the sizes robot_base.tres authors.
async function robot() {
    const look = fs.readFileSync('content/appearances/robot_base.tres', 'utf8');
    const trimmed = async file => loadImage(await sharp(file).trim({ threshold: 10 }).png().toBuffer());
    const body = await trimmed('output/robot_base/empty_base.png');
    const foot = await trimmed('output/robot_base/foot.png');
    const bodyHeight = +field(look, 'body_height');
    const bodyY = +field(look, 'body_offset').match(/, ([-\d.]+)\)/)[1];
    const footWidth = +field(look, 'foot_width'), footSpacing = +field(look, 'foot_spacing');
    const footY = +field(look, 'foot_y');
    const footHeight = footWidth * foot.height / foot.width;
    const bodyWidth = bodyHeight * body.width / body.height;
    return {
        width: Math.max(bodyWidth, footSpacing + footWidth),
        // Actor._draw_parts: the floor sits a little below the feet' centres.
        top: (footY + footHeight * 0.35) - (bodyY - bodyHeight / 2),
        draw(ctx, x, floor) {
            const origin = floor - (footY + footHeight * 0.35);
            // Facing left like every creature here; the foot art already does.
            for (const i of [0, 1]) {
                const fx = x - (i - 0.5) * footSpacing;
                ctx.drawImage(foot, fx - footWidth / 2, origin + footY - footHeight / 2, footWidth, footHeight);
            }
            ctx.save();
            ctx.translate(x, origin + bodyY);
            ctx.scale(-1, 1);
            ctx.drawImage(body, -bodyWidth / 2, -bodyHeight / 2, bodyWidth, bodyHeight);
            ctx.restore();
        },
    };
}

async function render() {
    const bugs = enemies();
    for (const bug of bugs) {
        bug.still = await loadImage('output/enemies/' + bug.species + '/' + bug.species + '.png');
        if (!bug.layers) bug.width = bug.height * (bug.still.width / bug.still.height);
    }
    const player = await robot();
    const tallest = Math.max(player.top, ...bugs.map(b => b.foot));
    const floor = margin + tallest;
    const width = margin * 2 + player.width + bugs.reduce((sum, b) => sum + b.width, 0) + gap * bugs.length;
    const height = floor + 42;

    const canvas = createCanvas(Math.round(width * scale), Math.round(height * scale));
    const ctx = canvas.getContext('2d');
    ctx.fillStyle = background;
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.scale(scale, scale);
    ctx.textAlign = 'center';

    function label(x, title, detail) {
        ctx.fillStyle = ink;
        ctx.font = 'bold 7px sans-serif';
        ctx.fillText(title, x, floor + 20);
        ctx.fillStyle = muted;
        ctx.font = '4.5px sans-serif';
        ctx.fillText(detail, x, floor + 29);
    }
    function shadow(x, y, radius, ratio = 0.22) {
        ctx.fillStyle = 'rgba(0,0,0,0.3)';
        ctx.beginPath();
        ctx.ellipse(x, y, radius, radius * ratio, 0, 0, 2 * Math.PI);
        ctx.fill();
    }

    // The floor every picture stands on.
    ctx.strokeStyle = 'rgba(232,226,212,0.12)';
    ctx.lineWidth = 0.4;
    ctx.beginPath();
    ctx.moveTo(margin / 2, floor);
    ctx.lineTo(width - margin / 2, floor);
    ctx.stroke();

    let x = margin + player.width / 2;
    player.draw(ctx, x, floor);
    label(x, 'Robot', 'player, collider 24');
    x += player.width / 2 + gap;

    for (const bug of bugs) {
        const cx = x + bug.width / 2;
        shadow(cx + bug.shadowX, floor, bug.shadowRx || bug.width * (bug.shadowScale ?? 0.42), bug.shadowRatio);
        ctx.drawImage(bug.still, cx - bug.width / 2, floor - bug.foot, bug.width, bug.height);
        const armor = bug.armor ? ', armor ' + bug.armor : '';
        const species = bug.species[0].toUpperCase() + bug.species.slice(1);
        const title = species === bug.name ? bug.name : species + ' (' + bug.name + ')';
        label(cx, title, 'HP ' + bug.hp + armor + ', collider ' + bug.collider
            + ', ' + bug.width.toFixed(0) + ' x ' + bug.height.toFixed(0));
        x += bug.width + gap;
    }

    fs.writeFileSync(path.join(__dirname, 'lineup.png'), canvas.toBuffer('image/png'));
    console.log('lineup.png', canvas.width + ' x ' + canvas.height, bugs.map(b => b.species).join(', '));
}

// The same enemies WALKING, three to a row so the picture stays shareable. Each
// one plays its own sheet at the speed and cycle_length the game uses, over a
// floor that scrolls past at that speed, so the gait reads as it does in play.
// The loop is `seconds` long and every species fits a whole number of its own
// cycles into it - a few percent faster or slower than in the game - so the GIF
// loops without a hitch. A timed loop (the Grub's idle) plays by the clock at
// its own frames_per_second instead, while its floor still scrolls at its speed.
// Four seconds is the Grub's idle exactly, and puts every gait within 4% of
// its game pace (4.8 s fitted no idle and missed two gaits by 6.7%).
async function animate() {
    const animScale = 2, fps = 20, seconds = 4.0, perRow = 3;
    const cellGap = 14, top = 14, labelSpace = 22;
    const bugs = enemies();
    for (const bug of bugs) {
        if (bug.load) await bug.load();
        else {
            // A generator may leave a denser copy of a sheet for the lineup
            // alone (<sheet>_lineup.png beside its drawing) when the game's
            // sheet cannot grow - the Silkpod's. Same frames, same aspect.
            const dense = path.join('output/enemies', bug.species,
                path.basename(bug.sheet, '.png') + '_lineup.png');
            bug.image = await loadImage(fs.existsSync(dense) ? dense : bug.sheet);
            bug.cell = bug.image.width / bug.frames;
            bug.width = bug.height * bug.cell / bug.image.height;
        }
        // A timed loop fits whole loops of its own clock into the GIF; a gait
        // fits whole strides of the distance it walks.
        bug.loops = bug.timed
            ? Math.max(1, Math.round(seconds * bug.fps / bug.frames))
            : Math.max(1, Math.round(seconds * bug.speed / bug.cycle));
        bug.dash = bug.timed ? 40 : bug.cycle / Math.max(1, Math.round(bug.cycle / 40));
    }
    const cellW = Math.max(...bugs.map(b => b.width)) + cellGap;
    const cellH = top + Math.max(...bugs.map(b => b.foot)) + labelSpace;
    const rows = Math.ceil(bugs.length / perRow);
    const width = margin + perRow * cellW, height = margin + rows * cellH;
    const canvas = createCanvas(Math.round(width * animScale), Math.round(height * animScale));
    const ctx = canvas.getContext('2d');
    const work = path.resolve('.godot/lineup');
    fs.rmSync(work, { recursive: true, force: true });
    fs.mkdirSync(work, { recursive: true });
    const count = Math.round(fps * seconds);

    for (let f = 0; f < count; f++) {
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.fillStyle = background;
        ctx.fillRect(0, 0, canvas.width, canvas.height);
        ctx.scale(animScale, animScale);
        ctx.textAlign = 'center';
        bugs.forEach((bug, i) => {
            const row = Math.floor(i / perRow), inRow = Math.min(perRow, bugs.length - row * perRow);
            const left = margin / 2 + (perRow - inRow) * cellW / 2 + (i % perRow) * cellW;
            const cx = left + cellW / 2, floor = margin / 2 + row * cellH + cellH - labelSpace;
            const travelled = bug.timed
                ? f / count * seconds * bug.speed
                : f / count * bug.loops * bug.cycle;
            // The floor slides the way the creature is not going: it faces left.
            ctx.save();
            ctx.beginPath();
            ctx.rect(left + 4, floor - 2, cellW - 8, 4);
            ctx.clip();
            ctx.fillStyle = 'rgba(232,226,212,0.18)';
            for (let x = left - bug.dash + (travelled % bug.dash); x < left + cellW; x += bug.dash)
                ctx.fillRect(x, floor - 0.3, bug.dash * 0.45, 0.6);
            ctx.restore();
            ctx.fillStyle = 'rgba(0,0,0,0.3)';
            ctx.beginPath();
            const rx = bug.shadowRx || bug.width * (bug.shadowScale ?? 0.42);
            ctx.ellipse(cx + bug.shadowX, floor, rx, rx * bug.shadowRatio, 0, 0, 2 * Math.PI);
            ctx.fill();
            const frame = Math.floor(f / count * bug.loops * bug.frames) % bug.frames;
            bug.draw(ctx, frame, cx - bug.width / 2, floor - bug.foot);
            ctx.fillStyle = ink;
            ctx.font = 'bold 8px sans-serif';
            ctx.fillText(bug.name, cx, floor + 14);
        });
        fs.writeFileSync(path.join(work, String(f).padStart(3, '0') + '.png'), canvas.toBuffer('image/png'));
    }
    execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-framerate', String(fps), '-i', path.join(work, '%03d.png'),
        '-filter_complex', require('./gif_filter.cjs'),
        '-loop', '0', path.join(__dirname, 'lineup.gif')]);
    console.log('lineup.gif', canvas.width + ' x ' + canvas.height, count + ' frames',
        bugs.map(b => b.species + ' x' + b.loops).join(', '));
}

render().then(animate);
