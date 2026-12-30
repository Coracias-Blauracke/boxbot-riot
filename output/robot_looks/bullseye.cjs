// A gunslinger: a wide black hat, a green scarf over the mouth and a green poncho.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const green = '#2fa35c', felt = '#3b3a52', skin = '#e9bd8c', cream = '#f1e6c9', red = '#e0483e';

function ponchoSide(ctx) {
    shape(ctx, 'M-1 -1H26V21L-1 13Z', dark(green, 0.36), 1.2);
    shape(ctx, 'M-1 6.6L26 14.4', null, 2.6, dark(cream, 0.3));
}

// The poncho hangs to a point, and a target is sewn on it.
function poncho(ctx) {
    shape(ctx, 'M-18 -1H18V13L1 24L-18 21Z', green, 1.3);
    shape(ctx, 'M-18 14.2L1 17.4L18 6.4', null, 2.6, cream);
    for (const [radius, color] of [[5.4, cream], [3.7, red], [1.8, cream]]) {
        shape(ctx, circle(1, 7.4, radius), color, radius > 5 ? 1.1 : 0);
    }
}

function scarfSide(ctx) {
    shape(ctx, 'M-1 13L29 16.4V30H-1Z', dark(green, 0.36), 1.3);
    for (const [x, y] of [[6, 19], [14, 24], [22, 20.4]]) shape(ctx, circle(x, y, 1.2), dark(cream, 0.3), 0);
}

function scarf(ctx) {
    shape(ctx, 'M-26 16.6Q0 21 26 16V30H-26Z', green, 1.3);
    for (const [x, y] of [[-17, 23], [-8.4, 25.4], [0, 22.6], [8.4, 25.4], [17, 22.4]]) shape(ctx, circle(x, y, 1.3), cream, 0);
}

const eye = (x, narrow) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 4, 8 + narrow, 8, 7 - narrow, 2.4), ink, 0);
    shape(ctx, rounded(x + 0.2, 10 + narrow, 2.6, 2.6 - narrow * 0.4, 1), '#ffffff', 0);
    shape(ctx, `M${x - 5.6} ${7 + narrow}L${x + 5.6} ${7.8 + narrow}`, null, 2);
});

// The brim covers all of the lid.
function hat(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const crown = 'M-15.5 -2L-13.4 -17Q-12 -22.4 -6.4 -21Q0 -17.6 6 -21.6Q12 -23.4 13.6 -17.6L16 -2Z';
    shape(ctx, crown, felt, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-17 -24H-6L-8 0H-17Z', dark(felt, 0.45), 0);
    shape(ctx, 'M-18 -9Q0 -4.6 18 -9.4V-1H-18Z', green, 1.2);
    ctx.restore();
    shape(ctx, crown);
    const brim = 'M-38 -7.6Q-39.4 -10 -36 -9.6Q-25 -3 -14 -3.4Q0 -1 15 -3.6Q27 -3.6 35.4 -10.6Q39 -11.4 37.8 -8.4Q28 4.4 0 5Q-28 4 -38 -7.6Z';
    shape(ctx, brim, light(felt, 0.12), 0);
    shape(ctx, 'M-38 -7.6Q-28 1.6 0 2.2Q28 1.6 37.8 -8.4Q28 4.4 0 5Q-28 4 -38 -7.6Z', dark(felt, 0.35), 0);
    shape(ctx, brim);
    ctx.restore();
}

module.exports = {
    feet: '#8b6244',
    hands: '#e9c39a',
    torso: { ...coat('#6a5a52'), top: light(green, 0.3), sidePaint: ponchoSide, frontPaint: poncho },
    head: { ...coat(skin), sidePaint: scarfSide, frontPaint: scarf },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: eye(-9.5, 0) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9, 1.6) },
        { slot: 'crown', place: 'on_head', paint: hat },
    ],
};
