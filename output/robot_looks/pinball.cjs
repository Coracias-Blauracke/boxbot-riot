// A pinball table: one bumper for a hat, a bigger one on the chest.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, onPlane, bodyOutline } = require('../robot_base/shell.cjs');
const { dark, shape, circle, star, coat } = require('./paint.cjs');
const cream = '#efe3c4', red = '#e0483e', yellow = '#ffc83a', teal = '#37b3a8';

function flipper(ctx) {
    shape(ctx, 'M4 5L20 11Q23 13 20.5 15.4Q19 16.6 17 15.6L3 9.4Q.8 7.6 1.6 5.8Q2.6 4.4 4 5Z', yellow, 1.2);
    shape(ctx, circle(4.4, 7.3, 1.3), red, 0);
}

function bulbs(ctx) {
    for (const x of [-13.4, 13.4]) for (const y of [3.6, 20.4]) shape(ctx, circle(x, y, 1.9), yellow, 1);
}

function arrows(ctx) {
    [[5, red], [12.5, '#f58f3a'], [20, yellow]].forEach(([x, color]) => shape(ctx,
        `M${x - 2.6} 7.5L${x + 2} 14L${x - 2.6} 20.5H${x + 1}L${x + 5.6} 14L${x + 1} 7.5Z`, color, 1));
}

function grin(ctx) {
    shape(ctx, 'M-14 18.6H15L12.6 23.6Q11.6 25.8 9 25.8H-8Q-10.6 25.8 -11.6 23.6Z', cream, 1.4);
    for (const x of [-8.4, -3.8, 0.8, 5.4, 10]) shape(ctx, `M${x} 18.6V25.8`, null, 1);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 10.4, 7), ink, 0);
    shape(ctx, star(x, 10.6, 5.8), yellow, 0);
});

// Stands off the chest by three units.
function chestBumper(ctx) {
    const [width, depth, height, y] = TORSO;
    const [middle, radius, thickness, steps] = [12, 9.4, 3, 8];
    const ring = (out, size, color) =>
        onPlane(ctx, 'front', [width, depth + out, height, y], () => shape(ctx, circle(0, middle, size), color, 0));
    for (let i = 0; i < steps; i++) ring(thickness * i / steps, radius + bodyOutline / 2, ink);
    for (let i = 1; i < steps; i++) ring(thickness * i / steps, radius - bodyOutline / 2, dark(cream, 0.35));
    onPlane(ctx, 'front', [width, depth + thickness, height, y], () => {
        shape(ctx, circle(0, middle, radius), cream);
        shape(ctx, circle(0, middle, radius * 0.68), red, 1.2);
        shape(ctx, star(0, middle, 4.8), yellow, 0);
    });
}

// On a narrow post: the lid is too shallow for a wider foot with an outline.
function hat(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const post = 'M-5.5 -7V-.3Q0 .9 5.5 -.3V-7Z';
    shape(ctx, post, '#9aa7bd', 0);
    shape(ctx, 'M1.6 -7V.2L5.5 -.3V-7Z', '#6d7a92', 0);
    shape(ctx, post, null, 1.2);
    const dome = 'M-19 -5.4Q-18 -17.4 0 -18Q18 -17.4 19 -5.4Q0 -.4 -19 -5.4Z';
    shape(ctx, dome, red, 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    for (const s of [-1, 1]) {
        shape(ctx, `M${s * 3.4} -19Q${s * 5.6} -10 ${s * 5.6} 0H${s * 12.4}Q${s * 12} -10 ${s * 8} -19Z`, cream, 1);
    }
    shape(ctx, 'M-20 -7.6Q0 -2.6 20 -7.6V2H-20Z', 'rgba(30,20,60,.25)', 0);
    ctx.restore();
    shape(ctx, dome);
    ctx.restore();
}

module.exports = {
    feet: '#f0625a',
    hands: '#ffe3a4',
    torso: { ...coat(teal), sidePaint: flipper, frontPaint: bulbs },
    head: { ...coat(teal), sidePaint: arrows, frontPaint: grin },
    layers: [
        { slot: 'core', place: 'on_torso', paint: chestBumper },
        { slot: 'near_eye', place: 'on_head', paint: eye(-10) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9) },
        { slot: 'crown', place: 'on_head', paint: hat },
    ],
};
