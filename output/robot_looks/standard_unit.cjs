// The plain robot, straight from the factory: a friendly face, a stripe with a number and a tag on the ear.
const { ink, HEAD, onPlane } = require('../robot_base/shell.cjs');
const { dark, shape, circle, rounded } = require('./paint.cjs');
const orange = '#ff8a3c', yellow = '#ffd34a';

function stripeSide(ctx) {
    shape(ctx, 'M-1 8H26V16H-1Z', dark(orange, 0.32), 1.2);
    for (const x of [5, 19]) shape(ctx, circle(x, 20.4, 1.1), ink, 0);
}

function stripeFront(ctx) {
    shape(ctx, 'M-18 8H18V16H-18Z', orange, 1.2);
    shape(ctx, circle(0.6, 11.6, 7), '#ffffff', 1.3);
    // a nought, which is the same in a mirror
    shape(ctx, rounded(-1.6, 8, 4.4, 7.2, 2.2), null, 2.1);
}

const earSide = ctx => {
    shape(ctx, circle(13, 13, 5.4), '#ffffff', 1.3);
    shape(ctx, circle(13, 13, 2.2), dark(orange, 0.2), 1.1);
};

function face(ctx) {
    shape(ctx, 'M-4.6 19Q.8 24.4 6.4 18.6', null, 2);
    for (const x of [-16, 17]) shape(ctx, circle(x, 17.4, 2.7), '#ffb08c', 0);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 3.6, 6.4, 7.2, 9.4, 3.6), ink, 0);
    shape(ctx, circle(x + 1.2, 9.2, 1.6), '#ffffff', 0);
});

function tag(ctx) {
    onPlane(ctx, 'side', [HEAD[0] + 0.8, ...HEAD.slice(1)], () => {
        shape(ctx, 'M13 14L10 20', null, 1.4);
        shape(ctx, 'M9 18.4L13 21V29.6H4.4V21.4Z', yellow, 1.3);
        shape(ctx, circle(9, 21.2, 0.9), ink, 0);
        shape(ctx, 'M6.4 24.4H11M6.4 27H9.6', null, 1);
    });
}

module.exports = {
    feet: '#ffffff',
    hands: '#ffffff',
    torso: { sidePaint: stripeSide, frontPaint: stripeFront },
    head: { sidePaint: earSide, frontPaint: face },
    layers: [
        { slot: 'temple', place: 'on_head', paint: tag },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.4) },
    ],
};
