// A trapper: a raccoon for a hat with its striped tail, a buckskin coat with fringes and a steel trap on the belt.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, coat } = require('./paint.cjs');
const hide = '#d58f45', fur = '#8d8a98', mask = '#34324a', pale = '#efe6da', skin = '#e6a87e', beard = '#6a4030', steel = '#c3cede';

const fringe = (from, to, y, long) => {
    const count = Math.round((to - from) / 3);
    const step = (to - from) / count;
    return `M${from} ${y}H${to}` + Array.from({ length: count }, (_, i) => `L${to - step * (i + 0.5)} ${y + long}L${to - step * (i + 1)} ${y + long * 0.3}`).join('') + 'Z';
};

function coatSide(ctx) {
    shape(ctx, fringe(-1, 26, 7.6, 7), dark(light(hide, 0.4), 0.3), 1.1);
    shape(ctx, 'M-1 16H26V20H-1Z', dark('#5a3526', 0.3), 1.2);
}

function coatFront(ctx) {
    shape(ctx, 'M-6 -1H8L1 7Z', '#c0453c', 1.2);
    shape(ctx, 'M1 7V17', null, 1.3);
    shape(ctx, fringe(-18, 18, 7.6, 7), light(hide, 0.4), 1.1);
    shape(ctx, 'M-18 16H18V20H-18Z', '#5a3526', 1.2);
}

const headSide = ctx => {
    shape(ctx, 'M29 13H21Q19 17 19 30H29Z', dark(beard, 0.3), 1.2);
    shape(ctx, 'M11.4 11Q6.6 11 6.6 15.6Q6.6 20 11.4 20Q14.6 19.4 14.6 15.6Q14.6 11 11.4 11Z', dark(skin, 0.2), 1.2);
};

function face(ctx) {
    shape(ctx, 'M-25 13H-19Q-17 19 -9 17.4Q1 14 10 17.4Q18 19 20 13H25V30H-25Z', beard, 1.3);
    shape(ctx, 'M-6 21.6Q1 25.6 8.4 21.2Q7 25 1 25.4Q-4.6 25 -6 21.6Z', '#ffffff', 1.3);
    shape(ctx, 'M-2.6 13.6Q1 11.4 4.8 13.6Q5.6 17 1 17.2Q-3.4 17 -2.6 13.6Z', dark(skin, 0.1), 1.1);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 11, 3.6), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.9, 11.2, 1.9), ink, 0);
});

function raccoon(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    for (const x of [-15, 20]) {
        shape(ctx, corners([[x - 7, -15], [x - 1.4, -29], [x + 6.4, -16]]), fur, 1.5);
        shape(ctx, corners([[x - 2.4, -17], [x - 0.6, -24], [x + 3, -17.6]]), mask, 0);
    }
    // ragged at the hem all the way round
    const body = 'M-27 3L-30 -2L-29 -9Q-25 -19 -9 -20.4Q9 -22 23 -18Q30 -13 29.4 -4L28 2L23.6 -.6L19.6 4L14.6 .8L10 5.4L5 2L.4 7L-3.6 3.4L-8 8.4L-12 4L-16.6 6.4L-20 2L-24 5Z';
    shape(ctx, body, fur, 0);
    ctx.save();
    ctx.clip(new Path2D(body));
    shape(ctx, 'M-32 8V-22H-16Q-13 -8 -9 9Z', dark(fur, 0.32), 0);
    // its face: a black mask over a pale muzzle
    shape(ctx, 'M-7 -14Q0 -17 6 -11.4Q13 -17 24 -13Q26 -6 18 -3.4Q11 -4 7 -8Q3 -3 -3 -3.4Q-9 -6 -7 -14Z', pale, 0);
    shape(ctx, 'M-6 -11.4Q0 -13.4 5 -9.4Q0 -4 -4 -5Q-7 -7 -6 -11.4ZM8 -9.4Q14 -13.4 22 -11.4Q22 -6 17 -4.6Q12 -4 8 -9.4Z', mask, 0);
    ctx.restore();
    shape(ctx, body);
    for (const x of [-0.6, 15.4]) shape(ctx, circle(x, -8.4, 1.3), '#ffffff', 0);
    shape(ctx, 'M4 -5.4Q6.6 -7 9.4 -5.4Q8.6 -2 6.6 -1.8Q4.4 -2.2 4 -5.4Z', ink, 0);
    ctx.restore();
}

function stripedTail(ctx) {
    const tail = 'M-19 -6Q-36 -10 -42 3Q-47 17 -41 31Q-38 38 -34 30Q-28 17 -26 8Q-22 4 -18 6Z';
    shape(ctx, tail, fur, 0);
    ctx.save();
    ctx.clip(new Path2D(tail));
    for (const line of ['M-50 28L-26 22', 'M-50 14L-22 12', 'M-46 -2L-24 6', 'M-31 -14L-20 2']) shape(ctx, line, null, 5, mask);
    shape(ctx, 'M-50 40V31H-28V40Z', mask, 0);
    ctx.restore();
    shape(ctx, tail);
}

function trap(ctx) {
    const wide = [TORSO[0], TORSO[1] + 3, TORSO[2], TORSO[3]];
    onPlane(ctx, 'front', wide, () => {
        const [x, y, across, up] = [2, 23.4, 11.4, 8.4];
        const spot = (t, way, reach) => [x - Math.cos(Math.PI * t) * across * reach, y + way * Math.sin(Math.PI * t) * up * reach];
        const steps = Array.from({ length: 13 }, (_, i) => i / 12);
        // two jaws, open, with long teeth
        shape(ctx, `M${x} 15V18`, null, 4);
        for (const way of [-1, 1]) {
            const teeth = Array.from({ length: 6 }, (_, i) => [spot((i + 0.4) / 6.8 + 0.03, way, 0.8), spot((i + 0.9) / 6.8 + 0.03, way, 0.3), spot((i + 1.4) / 6.8 + 0.03, way, 0.8)]).flat();
            shape(ctx, corners([...steps.map(t => spot(t, way, 1.08)), ...teeth.reverse()]), way < 0 ? dark(steel, 0.12) : light(steel, 0.35), 1.3);
        }
        for (const side of [-1, 1]) shape(ctx, circle(x + side * across, y, 2.8), '#6b7796', 1.3);
    });
}

module.exports = {
    feet: '#a86a3c',
    hands: '#e6a87e',
    torso: { ...coat(hide), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'behind_head', place: 'behind_head', paint: stripedTail },
        { slot: 'waist', place: 'on_torso', paint: trap },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(10) },
        { slot: 'crown', place: 'on_head', paint: raccoon },
    ],
};
