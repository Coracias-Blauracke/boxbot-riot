// A private eye: a brown fedora low over the eyes, stubble and a trench coat with its collar turned up.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const cloth = '#cdb488', felt = '#6e452e', skin = '#e2ac86', stubble = '#a98474', shirt = '#eef0f4', tie = '#a02c3a';

function coatSide(ctx) {
    shape(ctx, 'M-1 14.4H26V18.4H-1Z', dark(cloth, 0.55), 1.2);
    shape(ctx, 'M6 4L18 3.4V8.6L6 9.4Z', dark(cloth, 0.46), 1.1);
}

function coatFront(ctx) {
    shape(ctx, 'M-8 -1H10L1 13Z', shirt, 1.2);
    shape(ctx, 'M-1.6 0H3.8L2.8 3.4L4.6 10L1 14L-2.4 10L-.8 3.4Z', tie, 1.2);
    shape(ctx, 'M1 13V25', null, 1.3);
    for (const x of [-8, 9]) shape(ctx, circle(x, 11, 1.4), '#6e452e', 0.9);
    shape(ctx, 'M-18 14.4H18V18.4H-18Z', dark(cloth, 0.3), 1.2);
    shape(ctx, rounded(-3, 13.2, 8, 6.4, 1), '#e8b445', 1.2);
    shape(ctx, 'M-13 21.6L-6 20.8M7 20.8L14 21.6', null, 1.2);
}

const headSide = ctx => {
    shape(ctx, 'M-1 17Q14 19 29 14V30H-1Z', dark(stubble, 0.34), 0);
    shape(ctx, 'M12 9Q7 9 7 14Q7 18.6 12 18.6Q15 18 15 14Q15 9 12 9Z', dark(skin, 0.18), 1.2);
};

function face(ctx) {
    // the shadow of the brim, and three days without a razor
    shape(ctx, 'M-25 -1H25V7H-25Z', dark(skin, 0.34), 0);
    shape(ctx, 'M-25 14Q-15 21 -6 18Q1 15.6 8 18Q17 21 25 14V30H-25Z', stubble, 0);
    shape(ctx, 'M-6 22.6Q1 21 9 23.4', null, 1.9);
    for (const [x, y] of [[-15, 21], [-11, 24.4], [-17, 25], [14, 22], [17, 25.4], [12, 26], [0, 26]]) shape(ctx, circle(x, y, 0.7), '#4a3438', 0);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, `M${x - 4.4} 9H${x + 4.4}V11.4Q${x + 4} 13.8 ${x} 13.8Q${x - 4} 13.8 ${x - 4.4} 11.4Z`, '#ffffff', 1.1);
    shape(ctx, circle(x + 1.2, 11, 1.8), '#151722', 0);
    shape(ctx, `M${x - 5} ${inner < 0 ? 7.6 : 9}L${x + 5} ${inner < 0 ? 9 : 7.6}`, null, 2.6);
});

function fedora(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    const crown = 'M-20 -2L-17.6 -19Q-14 -25.4 -6 -21.4Q2 -18.4 8 -22.6Q16.4 -25 17.6 -17L20.4 -3Z';
    shape(ctx, crown, felt, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-22 -27H-8L-11 0H-22Z', dark(felt, 0.42), 0);
    shape(ctx, 'M-22 -9.4Q0 -4.4 22 -10V0H-22Z', '#2f2a3c', 1.2);
    ctx.restore();
    shape(ctx, 'M-4 -20.6Q2 -15.6 7 -15', null, 1.4);
    shape(ctx, crown);
    // turned down in front, up at the back
    const brim = 'M-33.6 -8Q-24 -3.4 -8 -3.4Q14 -3.4 33 1.4Q36.4 3.4 33.6 6Q14 8.4 -6 7Q-26 4.6 -34.4 -4.6Q-36 -8 -33.6 -8Z';
    shape(ctx, brim, light(felt, 0.14), 0);
    shape(ctx, 'M-34.4 -4.6Q-26 4.6 -6 7Q14 8.4 33.6 6L34 4Q12 5 -6 3.6Q-24 1.4 -34.4 -4.6Z', dark(felt, 0.35), 0);
    shape(ctx, brim);
    ctx.restore();
}

function collar(ctx) {
    const wide = [TORSO[0] + 6, TORSO[1] + 6, TORSO[2], TORSO[3]];
    onPlane(ctx, 'side', wide, () => {
        shape(ctx, 'M0 -13.6L36 -9V3Q18 6.4 3 4Z', dark(cloth, 0.38));
    });
    onPlane(ctx, 'front', wide, () => {
        shape(ctx, corners([[-23, -9], [-13, -8.4], [0, 6], [-8, 9], [-23, 3]]), cloth);
        shape(ctx, corners([[23, -10.4], [14, -8.4], [2, 6], [9, 9], [22, 3]]), light(cloth, 0.22));
    });
}

module.exports = {
    feet: '#5c4034',
    hands: '#e2ac86',
    torso: { ...coat(cloth), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'neck', place: 'in_front', paint: collar },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.6, 1) },
        { slot: 'crown', place: 'on_head', paint: fedora },
    ],
};
