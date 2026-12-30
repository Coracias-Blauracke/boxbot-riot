// A demolition worker: a hard hat with a lamp, ear defenders, a beard and a safety vest.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const orange = '#ff7a1f', hat = '#ffcf33', skin = '#b57a56', beard = '#5a3426', tape = '#eef4dc', denim = '#3c4866';

function vestSide(ctx) {
    shape(ctx, 'M-1 19.6H26V26H-1Z', dark(denim, 0.36), 1.2);
    shape(ctx, 'M-1 11H26V15.4H-1Z', dark(tape, 0.3), 1.1);
}

function vest(ctx) {
    shape(ctx, 'M-18 19.6H18V26H-18Z', denim, 1.2);
    shape(ctx, 'M-5 -1H7L1 8Z', '#46506b', 1.2);
    shape(ctx, 'M-18 11H18V15.4H-18Z', tape, 1.1);
    for (const x of [-12.6, 10]) shape(ctx, `M${x} -1H${x + 4}V11H${x}Z`, tape, 1.1);
    shape(ctx, 'M1 8V19.6', null, 1.3);
}

const beardSide = ctx => shape(ctx, 'M29 13H21Q18 15 17 20L10 30H29Z', dark(beard, 0.3), 1.2);

function beardFront(ctx) {
    shape(ctx, 'M-26 13H-19Q-17 19.4 -9 18Q0 14.8 9 18Q17 19.4 19 13H26V30H-26Z', beard, 1.2);
    shape(ctx, 'M-6 22.4H7Q6.4 25.8 .5 25.8Q-5.4 25.8 -6 22.4Z', '#fff1dc', 1.2);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 11.4, 3.5), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.8, 11.8, 1.7), ink, 0);
    shape(ctx, `M${x - 5.6} ${7 + (inner < 0 ? 0 : 2)}L${x + 5.6} ${7 + (inner < 0 ? 2 : 0)}`, null, 3.2, beard);
});

function earDefender(ctx) {
    const [cup, x, y] = ['#d8342f', 13, 14.5];
    for (let out = 0; out <= 6; out += 0.4) {
        onPlane(ctx, 'side', [HEAD[0] + out, ...HEAD.slice(1)], () => {
            shape(ctx, rounded(x - 6.6, y - 8, 13.2, 16, 5.6), out < 3 ? '#2a2f45' : dark(cup, 0.35), out < 0.3 || out > 5.7 ? 1.6 : 0.9);
        });
    }
    onPlane(ctx, 'side', [HEAD[0] + 6, ...HEAD.slice(1)], () => {
        shape(ctx, rounded(x - 6.6, y - 8, 13.2, 16, 5.6), cup);
        shape(ctx, rounded(x - 3.2, y - 4.6, 6.4, 9.2, 2.8), light(cup, 0.3), 1);
    });
}

// Its brim covers the lid.
function hardHat(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const dome = 'M-25 -1Q-25 -21 0 -21.6Q25 -21 25 -3Z';
    shape(ctx, dome, hat, 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, 'M-26 -24H-6Q-15 -12 -14 2H-26Z', dark(hat, 0.24), 0);
    shape(ctx, 'M-1 -24H6Q12 -12 12 2H4Q4 -12 -1 -24Z', light(hat, 0.45), 1.1);
    ctx.restore();
    shape(ctx, dome);
    const brim = 'M-28 -1.6L-8 -2L27 -5.6Q33 -5.4 34 -2.4Q34 -.6 31 -.2L-5 5.4Q-8 5.8 -12 4.6L-28 2Q-30 0 -28 -1.6Z';
    shape(ctx, brim, light(hat, 0.15), 0);
    shape(ctx, 'M-30 .6L-6 3L34 -2.6V1L-6 7L-30 3Z', 'rgba(60,30,40,.22)', 0);
    shape(ctx, brim);
    shape(ctx, rounded(9, -15.6, 11, 10, 2.6), '#4a5470', 1.4);
    shape(ctx, circle(15, -10.6, 3.6), '#fff8c8', 1.2);
    ctx.restore();
}

module.exports = {
    feet: '#d9a15a',
    hands: '#ffb066',
    torso: { ...coat(orange), sidePaint: vestSide, frontPaint: vest },
    head: { ...coat(skin), sidePaint: beardSide, frontPaint: beardFront },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: eye(-10, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.4, 1) },
        { slot: 'temple', place: 'on_head', paint: earDefender },
        { slot: 'crown', place: 'on_head', paint: hardHat },
    ],
};
