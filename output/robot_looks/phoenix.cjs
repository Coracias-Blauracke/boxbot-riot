// A bird out of the ashes: a golden beak, a high crest and tail of orange feathers, and fire in the seams of a grey body.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, coat } = require('./paint.cjs');
const ash = '#726d7c', ember = '#ff7a24', gold = '#ffc02e', red = '#e23a2c', pale = '#ffe88a';

const seam = (ctx, line) => {
    shape(ctx, line, null, 3.4);
    shape(ctx, line, null, 1.7, ember);
};

const bodySide = ctx => seam(ctx, 'M4 -1L9 8L5 15L12 26M9 8L20 12L26 8');

function bodyFront(ctx) {
    // breast feathers lie over each other
    for (const [y, from] of [[19, -18], [12.4, -13], [5.8, -18]]) {
        for (let x = from; x < 20; x += 9) shape(ctx, `M${x - 5} ${y - 7}V${y}Q${x} ${y + 7} ${x + 5} ${y}V${y - 7}Z`, y > 15 ? dark(ash, 0.16) : y > 10 ? ash : light(ash, 0.14), 1.2);
    }
    seam(ctx, 'M-12 -1L-6 8L-9 14L0 25M-6 8L6 12L9 20M6 12L18 5');
}

const headSide = ctx => {
    seam(ctx, 'M-1 21L8 16L14 21L20 30M8 16L5 8');
    shape(ctx, 'M16 8Q24 5 29 9V16Q22 12 16 14Z', dark(ember, 0.3), 1.2);
};

function face(ctx) {
    // a mask of small feathers round the eyes
    shape(ctx, 'M-25 -1H25V12Q20 21 13 18Q7 14 1 17Q-6 14 -12 18Q-19 21 -25 14Z', light(ash, 0.2), 1.3);
    seam(ctx, 'M-25 24L-16 21L-12 30M25 21L17 23L14 30');
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 9.6, 4), pale, 1.2);
    shape(ctx, circle(x + 0.9, 9.8, 1.8), ink, 0);
    shape(ctx, `M${x - 5.6} ${inner < 0 ? 3.4 : 7}L${x + 5.6} ${inner < 0 ? 7 : 3.4}`, null, 3, red);
});

function beak(ctx) {
    const at = (x, y, out) => point(x, HEAD[3] + y, HEAD[1] + out);
    const line = (...points) => corners(points);
    const [left, right, brow, tip] = [at(-8.6, 17, 0), at(10, 17, 0), at(0.6, 10.4, 1), at(0.6, 25.6, 19)];
    // under it the lower half, short
    shape(ctx, line(at(-6, 18, 0), at(8, 18, 0), at(0.6, 26, 11), at(-1, 26.4, 4)), dark(gold, 0.42));
    shape(ctx, line(left, brow, tip), dark(gold, 0.24));
    shape(ctx, `M${brow.join(' ')}Q${at(5, 11, 14).join(' ')} ${tip.join(' ')}L${right.join(' ')}Z`, gold);
    const [a, b] = [at(2.4, 13.4, 4), at(2.4, 17.4, 12)];
    shape(ctx, `M${a.join(' ')}L${b.join(' ')}`, null, 1.6, '#fff3b8');
}

// Broad feathers with a pale heart.
function plume(ctx, [x, y], angle, long, wide, color) {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    const vane = `M-1.8 1L${-wide} ${-long * 0.56}Q${-wide * 0.9} ${-long * 0.9} ${wide * 0.7} ${-long}Q${wide * 1.3} ${-long * 0.6} 1.8 1Z`;
    shape(ctx, vane, color, 0);
    ctx.save();
    ctx.clip(new Path2D(vane));
    shape(ctx, `M${-wide * 1.6} 0V${-long}H${-wide * 0.2}V0Z`, dark(color, 0.2), 0);
    shape(ctx, `M0 0L${-wide * 0.3} ${-long * 0.5}Q0 ${-long * 0.72} ${wide * 0.5} ${-long * 0.74}Q${wide * 0.7} ${-long * 0.5} 0 0Z`, color === gold ? pale : gold, 0);
    ctx.restore();
    shape(ctx, vane);
    ctx.restore();
}

function crest(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    // swept back from the brow
    for (const [at, angle, long, wide, color] of [
        [-18, -1.12, 34, 6.4, red], [-12, -0.8, 42, 7, ember], [-5, -0.48, 47, 7.4, red], [4, -0.2, 46, 7.4, ember], [12, 0.06, 36, 6.6, red],
        [-14, -0.94, 24, 5, gold], [-3, -0.5, 29, 5.4, gold], [9, -0.12, 27, 5.4, gold], [18, 0.14, 20, 5, ember],
    ]) plume(ctx, [x + at, y - 0.6], angle, long, wide, color);
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    shape(ctx, `M${left.join(' ')}Q-20 -7 -8 -5Q12 -9 ${right.join(' ')}L${front.join(' ')}Z`, light(ash, 0.3));
}

function tail(ctx) {
    for (const [angle, long, wide, color] of [[-2.2, 40, 7, red], [-1.36, 42, 7, red], [-1.96, 44, 7.4, ember], [-1.6, 47, 7.6, gold]]) plume(ctx, [-10, 48], angle, long, wide, color);
}

module.exports = {
    feet: '#ffb13c',
    hands: '#8a8494',
    torso: { ...coat(ash), sidePaint: bodySide, frontPaint: bodyFront },
    head: { ...coat(ash), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: tail },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(10.4, 1) },
        { slot: 'lower_face', place: 'on_head', paint: beak },
        { slot: 'crown', place: 'on_head', paint: crest },
    ],
};
