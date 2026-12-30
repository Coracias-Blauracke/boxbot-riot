// A vampire: black hair to a point on the forehead, fangs, a waistcoat and a cape with a high red collar.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, coat } = require('./paint.cjs');
const wine = '#8e1238', skin = '#d9cbe6', hair = '#2a2338', night = '#3a2f52', linen = '#fff0e0', gold = '#e8b445';

const waistcoatSide = ctx => shape(ctx, 'M-1 18.6H26V26H-1Z', dark(night, 0.36), 1.2);

function waistcoat(ctx) {
    shape(ctx, 'M-18 18.6H18V26H-18Z', night, 1.2);
    shape(ctx, 'M-9 -1H11L1 16Z', linen, 1.2);
    // a frill under a red stone
    shape(ctx, 'M1 3L-5.4 7.4L-3 8.4L-5 13L1 11.4L7 13L5 8.4L7.4 7.4Z', '#ffffff', 1.1);
    shape(ctx, circle(1, 3.6, 3), '#ff3048', 1.3);
    shape(ctx, 'M1 16V18.6', null, 1.2);
    for (const x of [-12, 13]) shape(ctx, circle(x, 13.6, 1.3), gold, 0.8);
}

function hairSide(ctx) {
    shape(ctx, 'M-1 -1H29V5Q22 8 21 16L17 20L15 12Q10 11 8 18V29H-1Z', dark(hair, 0.2), 1.2);
    // a pointed ear
    shape(ctx, 'M10 21Q6 15 5.4 6.6Q13 9 15.6 14Q16.4 20 12.6 21.6Z', dark(skin, 0.14), 1.3);
}

function face(ctx) {
    shape(ctx, 'M-25 -1H25V8Q19 5 15.6 2.4Q8 2 0 9.4Q-8 2 -15.6 2.4Q-19 5 -25 8Z', hair, 1.2);
    shape(ctx, 'M-9.6 20.4Q1 24 12 19.4Q9 26 1 26Q-7 26 -9.6 20.4Z', '#6d1230', 1.4);
    for (const x of [-5.4, 7]) shape(ctx, `M${x - 1.9} ${x < 0 ? 21.4 : 21.2}H${x + 1.9}L${x} 26.6Z`, '#ffffff', 0.9);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, `M${x - 4.8} ${inner < 0 ? 10.4 : 13.4}L${x + 4.8} ${inner < 0 ? 13.4 : 10.4}Q${x + 4.4} 17.4 ${x} 17.4Q${x - 4.4} 17.4 ${x - 4.8} ${inner < 0 ? 10.4 : 13.4}Z`, '#fff6d8', 1.2);
    shape(ctx, circle(x + 0.6, 14.6, 1.9), '#e0142e', 0);
    shape(ctx, `M${x - 5.8} ${inner < 0 ? 8.6 : 12.4}L${x + 5.8} ${inner < 0 ? 12.4 : 8.6}`, null, 2.4, hair);
});

function slickHair(ctx) {
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    const outline = `M${left.join(' ')}Q${left[0] - 6} -5 ${left[0] - 5} -10Q-26 -8.4 -22 -10Q-4 -16.6 14 -12.4Q26 -10 ${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, outline, hair, 0);
    ctx.save();
    ctx.clip(new Path2D(outline));
    for (const [x, tall] of [[-16, -9], [-2, -12], [12, -10]]) shape(ctx, `M${x + 6} 0Q${x + 2} ${tall + 2} ${x - 8} ${tall}`, null, 1.9, light(hair, 0.32));
    ctx.restore();
    shape(ctx, outline);
}

// The cape hangs behind the body; its collar stands up on both sides of the head.
function cape(ctx) {
    const cloth = 'M-20 30Q-27 44 -31 60L-22 57.4L-14 62L-4 58L6 62L15 57.4L24 60Q24 44 19 30Z';
    shape(ctx, cloth, night);
    const collar = 'M-14 40L-27 32Q-36 18 -41 -9Q-32 -4 -24 -2H22Q30 -5 39 -11Q36 14 26 31L14 40Z';
    shape(ctx, collar, wine, 0);
    ctx.save();
    ctx.clip(new Path2D(collar));
    shape(ctx, 'M-27 33Q-37 18 -42 -10L-37.4 -7.6Q-33 14 -22 33Z', dark(night, 0.1), 0);
    shape(ctx, 'M30 -6Q31 14 22 33H40V-12Z', light('#d31f45', 0.08), 0);
    shape(ctx, 'M-31 2Q-28 18 -24 26', null, 1.6, '#d31f45');
    ctx.restore();
    shape(ctx, collar);
}

module.exports = {
    feet: '#5a4a72',
    hands: '#cdbfe0',
    torso: { ...coat(wine), sidePaint: waistcoatSide, frontPaint: waistcoat },
    head: { ...coat(skin), sidePaint: hairSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: cape },
        { slot: 'near_eye', place: 'on_head', paint: eye(-9.4, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.8, 1) },
        { slot: 'crown', place: 'on_head', paint: slickHair },
    ],
};
