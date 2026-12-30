// Run from the project root. Only the neutral shell, foot and mounting guide.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const fs = require('node:fs');
const path = require('node:path');
const {
    ink, paper, side, gold, FRAME, PIXELS_PER_UNIT, OUTLINE, frameScale, enterFrame, shell,
    TORSO: torso, HEAD: head,
} = require('./shell.cjs');
const art = path.resolve('art/robots/base');
const FOOT = { width: 26, height: 19, world: 22 };
const footOutline = OUTLINE * FOOT.width / FOOT.world;
const footScale = pixels => pixels * FOOT.world / FOOT.width;

function save(name, canvas) {
    fs.writeFileSync(path.resolve(__dirname, name), canvas.toBuffer('image/png'));
}

function panel(ctx, x, y, width, height, radius, color) {
    ctx.beginPath();
    ctx.roundRect(x, y, width, height, radius);
    ctx.fillStyle = color;
    ctx.fill();
}

// A shared frame keeps the B1 gap and pivot at every display size.
function layer(scale, ...parts) {
    const canvas = createCanvas(Math.round(FRAME.width * scale), Math.round(FRAME.height * scale));
    const ctx = canvas.getContext('2d');
    ctx.translate(FRAME.width * scale / 2, FRAME.height * scale / 2);
    enterFrame(ctx, scale);
    for (const part of parts) shell(ctx, ...part);
    return canvas;
}

function foot(scale) {
    const canvas = createCanvas(Math.round(FOOT.width * scale), Math.round(FOOT.height * scale));
    const ctx = canvas.getContext('2d');
    // RobotFigure mirrors this left-facing source for a right-facing body.
    ctx.scale(-scale, scale);
    ctx.translate(-14, -62);
    ctx.lineJoin = 'round';
    const shoe = new Path2D('M-11 74L-10 69Q-9 65 -6 64L2 63Q4 63 5 65L7 67Q12 68 13 72L13 76Q13 78 10 78.5L2 80L-9 78Q-11 77 -11 74Z');
    ctx.save();
    ctx.clip(shoe);
    ctx.fillStyle = paper;
    ctx.fillRect(-13, 61, 29, 21);
    for (const [color, shape] of [
        [side, 'M-12 66L-6 64L-2 68L2 76L2 81H-12Z'],
        ['#fff', 'M-9 66L3 62L7 67L10 68L-1 70Z'],
        ['#58647a', 'M-13 73L1 76L15 74V81H-13Z'],
        [side, 'M-3 75L1 71L12 69L15 74L1 76Z'],
    ]) {
        ctx.fillStyle = color;
        ctx.fill(new Path2D(shape));
    }
    ctx.restore();
    ctx.strokeStyle = ink;
    ctx.lineWidth = footOutline * 0.55;
    ctx.stroke(new Path2D('M-3 75L1 71L12 69'));
    ctx.lineWidth = footOutline;
    ctx.stroke(shoe);
    return canvas;
}

const assembled = layer(16, torso, head);
const boot = foot(footScale(PIXELS_PER_UNIT));
save(path.join(art, 'body.png'), layer(frameScale(PIXELS_PER_UNIT), torso));
save(path.join(art, 'head.png'), layer(frameScale(PIXELS_PER_UNIT), head));
save(path.join(art, 'foot.png'), boot);
save('empty_base.png', assembled);
const largeBoot = foot(16);
save('foot.png', largeBoot);

// Guide coordinates in world units relative to the centre of the body.
// A label may be offset from the mount so the face and narrow gap stay visible.
const groups = [
    ['Head', '#ffbf63', [
        [1, 'Crown', 0, -28, 0, -40],
        [2, 'Rear corner', -24, -25, -29, -36],
        [3, 'Front corner', 24, -27, 30, -37],
        [4, 'Top cover', -8, -27, -13, -39],
        [5, 'Forehead', 9, -25],
        [6, 'Temple', -12, -16],
        [7, 'Near eye', 5, -13],
        [8, 'Far eye', 15, -14],
        [9, 'Visor', 22, -13, 33, -15],
        [10, 'Lower face', 10, -5],
        [25, 'Side panel', -21, -16, -33, -19],
        [26, 'Back of head', -24, -9, -33, -8],
    ]],
    ['Torso', '#60ebc0', [
        [11, 'Neck', 1, 2, 32, 0],
        [12, 'Shoulder top', -16, 5, -27, 6],
        [14, 'Chest plate', 15, 11],
        [15, 'Core', 8, 17],
        [16, 'Side panel', -10, 17],
        [17, 'Waist', 7, 26, 22, 28],
    ]],
    ['Moving parts', '#80d8ff', [
        [20, 'Hands at weapon grips', 32, 18],
        [21, 'Leg links', -11, 33, -28, 31],
        [22, 'Feet', -11, 42],
    ]],
    ['Back and surroundings', '#c4afff', [
        [18, 'Back', -18, 19, -31, 20],
        [19, 'Behind head', -18, 0, -36, -1],
        [23, 'Above head', 0, -51],
        [24, 'Ground', 0, 48, 0, 54],
    ]],
];

function guide() {
    const canvas = createCanvas(1440, 1210);
    const ctx = canvas.getContext('2d');
    const text = (value, x, y, size, color, align = 'left') => {
        ctx.fillStyle = color;
        ctx.font = 'bold ' + size + 'px "Segoe UI"';
        ctx.textAlign = align;
        ctx.fillText(String(value), x, y);
    };
    const dot = (x, y, radius, color) => {
        ctx.beginPath();
        ctx.arc(x, y, radius, 0, 2 * Math.PI);
        ctx.fillStyle = color;
        ctx.fill();
    };
    const marker = (id, x, y, color) => {
        dot(x, y, 19, ink);
        dot(x, y, 16.5, color);
        text(id, x, y + 6, 17, ink, 'center');
    };
    panel(ctx, 0, 0, 1440, 1210, 0, ink);
    text('Boxbot Riot   /   25 visual slots', 40, 67, 43, paper);
    text('BASE   B1      /      45°      /      V4', 1395, 62, 22, gold, 'right');
    panel(ctx, 32, 102, 488, 1076, 22, '#202938');
    panel(ctx, 536, 102, 872, 1076, 22, '#202938');
    const x = 983, y = 604, zoom = 8.8;
    const px = v => x + v * zoom;
    const py = v => y + v * zoom;
    const width = 60 * assembled.width / assembled.height;
    ctx.drawImage(assembled, px(-width / 2), py(-30), width * zoom, 60 * zoom);
    const height = 22 * boot.height / boot.width;
    ctx.save();
    ctx.translate(x, py(42));
    ctx.scale(-zoom, zoom);
    for (const centre of [-11, 11]) ctx.drawImage(largeBoot, centre - 11, -height / 2, 22, height);
    ctx.restore();
    let line = 115;
    for (const [title, color, entries] of groups) {
        text(title.toUpperCase(), 59, line += 42, 18, color);
        for (const [id, label, ax, ay, lx = ax, ly = ay] of entries) {
            line += 32;
            text(id, 80, line, 20, color, 'center');
            text(label, 115, line, 21, paper);
            if (lx !== ax || ly !== ay) {
                ctx.beginPath();
                ctx.moveTo(px(lx), py(ly));
                ctx.lineTo(px(ax), py(ay));
                ctx.lineWidth = 2;
                ctx.strokeStyle = color;
                ctx.stroke();
                dot(px(ax), py(ay), 4, color);
            }
            marker(id, px(lx), py(ly), color);
        }
    }
    text('Slot 13 retired   /   shoulder guard', 60, 1143, 18, '#b6c4d6');
    text('Facing right   /   Mirror the entire layout when facing left.', 972, 1143, 20, paper, 'center');
    save('slot_map_v4.png', canvas);
}

guide();

