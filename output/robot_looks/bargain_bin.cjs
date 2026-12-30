// A market trader: a paper cap with a price on it, black curls, a pencil behind the ear and a striped apron.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, shape, corners, circle, coat } = require('./paint.cjs');
const red = '#e8353c', white = '#fff6ea', shirt = '#4fb8e8', skin = '#c98a5e', hair = '#2c2438', yellow = '#ffd63c';

// A price that shouts, and goes down.
const burst = (ctx, x, y, radius, width = 1.2) => {
    shape(ctx, corners(Array.from({ length: 20 }, (_, i) => {
        const angle = i * Math.PI / 10;
        const reach = i % 2 ? radius * 0.74 : radius;
        return [x + Math.cos(angle) * reach, y + Math.sin(angle) * reach];
    })), yellow, width);
    const size = radius * 0.5;
    shape(ctx, corners([[-0.3, -1], [0.3, -1], [0.3, 0], [0.86, 0], [0, 1.1], [-0.86, 0], [-0.3, 0]].map(([a, b]) => [x + a * size, y + b * size])), red, radius > 7 ? 1 : 0.7);
};

function shirtSide(ctx) {
    shape(ctx, 'M-1 13H26V17H-1Z', dark(white, 0.3), 1.2);
}

function apron(ctx) {
    const outline = 'M-9 -1H11L12 7H18V26H-18V7H-10Z';
    shape(ctx, outline, white, 0);
    ctx.save();
    ctx.clip(new Path2D(outline));
    for (let i = 0; i < 6; i++) shape(ctx, `M${-19 + i * 7.4} -2H${-15.4 + i * 7.4}V27H${-19 + i * 7.4}Z`, red, 0);
    ctx.restore();
    shape(ctx, outline, null, 1.3);
    burst(ctx, -9, 17.4, 6);
    burst(ctx, 10, 13, 5);
}

const headSide = ctx => {
    shape(ctx, 'M-1 -1H29V8Q25 8 25 13Q21 14 20 18Q20 24 15 24Q12 28 7 25Q2 27 -1 24Z', dark(hair, 0.1), 1.2);
    shape(ctx, 'M19 13Q15 13 15 17Q15 21 19 21Q22 20.4 22 17Q22 13 19 13Z', dark(skin, 0.18), 1.2);
};

function face(ctx) {
    shape(ctx, 'M-25 -1H25V5Q12 9 4 5Q-8 10 -25 8Z', hair, 1.2);
    shape(ctx, 'M-9 18Q1 21.4 11 17.4Q9.6 26.4 1 26.4Q-7.6 26.4 -9 18Z', '#ffffff', 1.4);
    // a gap between two teeth
    shape(ctx, 'M-.4 20.2H2.6V24H-.4Z', ink, 0);
    shape(ctx, 'M-9 18Q1 21.4 11 17.4', null, 1.4);
    for (const x of [-17, 18]) shape(ctx, circle(x, 18, 2.6), '#e8745c', 0);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 12.6, 3.9), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.8, 12.8, 2.1), ink, 0);
});

function pencil(ctx) {
    onPlane(ctx, 'side', [HEAD[0] + 1.6, ...HEAD.slice(1)], () => {
        ctx.translate(16, 13);
        ctx.rotate(-0.24);
        shape(ctx, 'M-16 -2.2H9V2.2H-16Z', '#ffa62e', 1.3);
        shape(ctx, 'M9 -2.2L15 0L9 2.2Z', '#f4d8ac', 1.2);
        shape(ctx, 'M12.8 -.8L15 0L12.8 .8Z', ink, 0);
        shape(ctx, 'M-19 -2.2H-15V2.2H-19Z', '#ff7f9c', 1.2);
    });
}

function paperCap(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    // it stands on the hair
    shape(ctx, 'M-28 0Q-31 -5 -26 -8Q-14 -11 0 -10Q16 -12 26 -9Q31 -6 28 -1Q10 -1 -7 3Z', hair);
    const cap = 'M-24 -5L-20 -20Q0 -26 23 -21L26 -8Q10 -8 -6 -3.4Z';
    shape(ctx, cap, white, 0);
    ctx.save();
    ctx.clip(new Path2D(cap));
    shape(ctx, 'M-26 -2V-26H-6L-6 0Z', dark(white, 0.24), 0);
    shape(ctx, 'M-26 -8.4L-6 -7L28 -13V-18L-6 -12L-26 -13.4Z', red, 1.1);
    ctx.restore();
    shape(ctx, cap);
    shape(ctx, 'M-6 -3.4V-22.6', null, 1.2);
    burst(ctx, 13, -21, 9.4, 1.5);
    ctx.restore();
}

module.exports = {
    feet: '#e8707a',
    hands: '#d9a077',
    torso: { ...coat(shirt), sidePaint: shirtSide, frontPaint: apron },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.6) },
        { slot: 'temple', place: 'on_head', paint: pencil },
        { slot: 'crown', place: 'on_head', paint: paperCap },
    ],
};
