// A field surgeon: a puffed mint cap with a round mirror, a mint mask and a long cream coat with a stethoscope.
const { ink, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const cream = '#fbe7c2', mint = '#58d6a8', skin = '#c98d68', hair = '#4a2c3a', coral = '#ff6a5c', steel = '#c3cede';

function coatSide(ctx) {
    shape(ctx, rounded(6, 10.6, 13, 9.4, 1.6), dark(cream, 0.2), 1.2);
    shape(ctx, 'M9 7V13M12 7.6V13', null, 2.4, dark(coral, 0.2));
    shape(ctx, 'M6 13H19', null, 1.2);
}

function coatFront(ctx) {
    shape(ctx, 'M-9 -1H11L1 13Z', mint, 1.2);
    shape(ctx, 'M1 13V25', null, 1.3);
    shape(ctx, rounded(5.6, 15, 9.4, 7, 1), light(cream, 0.4), 1.1);
    // a red heart on the pocket
    shape(ctx, 'M10.3 21L6.9 17.8Q6.8 15.9 8.6 16Q9.8 16 10.3 17.2Q10.8 16 12 16Q13.8 15.9 13.7 17.8Z', coral, 0);
    for (const y of [17, 21.6]) shape(ctx, circle(-2, y, 1.1), ink, 0);
}

function stethoscope(ctx) {
    onPlane(ctx, 'side', [TORSO[0] + 1, ...TORSO.slice(1)], () => shape(ctx, 'M-1 .6H25', null, 4.4));
    onPlane(ctx, 'side', [TORSO[0] + 1, ...TORSO.slice(1)], () => shape(ctx, 'M-1 .6H25', null, 2, coral));
    onPlane(ctx, 'front', [TORSO[0], TORSO[1] + 1.4, ...TORSO.slice(2)], () => {
        const hose = 'M-17 .6Q-9 0 -9 6V10M17 .6Q11 0 11 6Q11 11 5 12Q-1 13 -3 10';
        shape(ctx, hose, null, 4.4);
        shape(ctx, hose, null, 2, coral);
        shape(ctx, circle(-9, 13, 4.4), steel, 1.4);
        shape(ctx, circle(-9, 13, 2), light(steel, 0.6), 0);
    });
}

function maskSide(ctx) {
    shape(ctx, 'M-1 -1H29V5L18 7V13H13V7H-1Z', dark(hair, 0.1), 0);
    shape(ctx, 'M29 15L12 14M29 25L12 18', null, 1.5, dark('#ffffff', 0.3));
    shape(ctx, 'M11 11.4Q6.4 11.4 6.4 16Q6.4 20.6 11 20.6Q14.4 20 14.4 16Q14.4 11.4 11 11.4Z', dark(skin, 0.16), 1.2);
}

function mask(ctx) {
    shape(ctx, 'M-25 14.6Q-8 18 .6 15.4Q9 18 25 14.6V30H-25Z', mint, 1.3);
    for (const y of [20, 24]) shape(ctx, `M-19 ${y}Q0 ${y + 3} 19 ${y}`, null, 1.1, dark(mint, 0.4));
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 4, 6.8, 8, 7.2, 3.2), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 10.6, 2.1), ink, 0);
    shape(ctx, `M${x - 4.8} ${inner < 0 ? 5 : 4}L${x + 4.8} ${inner < 0 ? 4 : 5}`, null, 2.2, hair);
});

function cap(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const puff = 'M-27 -2Q-35 -10 -28 -18Q-24 -24 -15 -22.4Q-8 -28 2 -24.6Q12 -28.6 20 -22.6Q31 -22 32 -13Q33 -6 27 -3Z';
    shape(ctx, puff, mint);
    shape(ctx, 'M-15 -20Q-17 -12 -14 -6M2 -22Q1 -13 3 -7M19 -20Q21 -12 18 -6', null, 1.3, dark(mint, 0.4));
    shape(ctx, 'M-26 -12Q-25 -18 -19 -18.6', null, 2, light(mint, 0.65));
    const band = 'M-28 -4.6Q0 -10 28 -7.4V.6Q14 .4 -7 4.4L-28 2Z';
    shape(ctx, band, light(mint, 0.45), 1.6);
    ctx.restore();
    // the mirror is on the band, before the forehead
    for (let out = 0; out <= 3; out += 0.4) {
        onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1 + out, ...HEAD.slice(2)], () => shape(ctx, circle(1, -5.6, 7.2), '#8290b0', 1.6));
    }
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 4, ...HEAD.slice(2)], () => {
        shape(ctx, circle(1, -5.6, 7.2), '#e2f3ff', 1.6);
        shape(ctx, 'M-2.6 -2.6L3 -9.4', null, 2, '#ffffff');
        shape(ctx, circle(1, -5.6, 1.7), ink, 0);
    });
}

module.exports = {
    feet: '#e9d2a8',
    hands: '#7fe0bc',
    torso: { ...coat(cream), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: maskSide, frontPaint: mask },
    layers: [
        { slot: 'neck', place: 'on_torso', paint: stethoscope },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.4, 1) },
        { slot: 'crown', place: 'on_head', paint: cap },
    ],
};
