// The items of the fists build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, star } = require('../robot_looks/paint.cjs');
const { red, gun, brass, rod, off, block } = require('./parts.cjs');

// --- Hand Wraps: bandages round the hands, and round the ankles -------------------------------
// A fist weapon is drawn with a hand of its own, which covers what is on the robot's.

const linen = '#f7ecd2';

function bandage(ctx, outline, turns, tail) {
    shape(ctx, tail, linen, 1.1);
    shape(ctx, outline, linen, 0);
    ctx.save();
    ctx.clip(new Path2D(outline));
    for (const turn of turns) shape(ctx, turn, null, 1, dark('#b79f78', 0.1));
    ctx.restore();
    shape(ctx, outline, null, 1.3);
}

const handWrap = ctx => bandage(ctx, 'M-4.2 -5.6L2.2 -6.2Q3.4 -.4 2.2 5L-4.4 4.6Q-6.2 0 -4.2 -5.6Z',
    ['M-7 -1.4L3 -4', 'M-7 1.8L3 -1', 'M-7 4.8L3 2.2'], 'M-2 4L0 4.6L-1.2 9.2L-3.8 8.6Z');

const ankleWrap = ctx => bandage(ctx, 'M-7.6 -8.6L1.6 -9.4L5.4 -4.4Q-.6 -.6 -8.6 -1.6Z',
    ['M-9 -5.4L4 -7.6', 'M-9 -2.6L6 -5.4'], 'M-7.4 -3.4L-9.6 2.6L-6.6 3.2L-5 -2.4Z');

// --- Close Quarters: a magnifying glass before the near eye ----------------------------------------

function magnifier(ctx) {
    const at = [-8.6, 11];
    // the arm that carries it, bolted to the face
    off(ctx, 'front', HEAD, 0.4, () => shape(ctx, rounded(at[0] - 3, -0.4, 6, 5, 1.2), gun, 1.2));
    const plane = [HEAD[0], HEAD[1] + 4, HEAD[2], HEAD[3]];
    onPlane(ctx, 'front', plane, () => {
        ctx.save();
        ctx.translate(...at);
        ctx.rotate(0.62);
        rod(ctx, 'M0 8V12', brass, 2.6, 1.3);
        shape(ctx, rounded(-2.8, 10.8, 5.6, 10, 2.2), '#8a4a30');
        shape(ctx, 'M-.8 13V18', null, 1.2, light('#8a4a30', 0.35));
        ctx.restore();
        shape(ctx, circle(...at, 8.8), null, 6);
        shape(ctx, circle(...at, 8.8), '#bfe9fb', 3, brass);
        shape(ctx, circle(...at, 7.2), null, 1);
        // what it makes large
        shape(ctx, circle(at[0] + 0.6, at[1] + 0.4, 4.3), ink, 0);
        shape(ctx, circle(at[0] + 2.4, at[1] - 1.4, 1.7), '#ffffff', 0);
        shape(ctx, 'M-13.8 10.2Q-13 6.6 -9.8 5.6', null, 1.7, '#ffffff');
    });
}

// --- Second Skin: a hockey mask; whatever is in the eyes looks out through its holes -----------------

function hockeyMask(ctx) {
    const [white, strap] = ['#fff6df', '#2c3145'];
    off(ctx, 'side', HEAD, 0.4, () => shape(ctx, 'M0 8.4H28V12.4H0Z', strap, 1));
    const eyes = [-9.4, 9.4];
    off(ctx, 'front', HEAD, 0, () => eyes.forEach(x => shape(ctx, circle(x, 12.4, 6), 'rgba(21, 23, 34, 0.5)', 0)));
    // The holes run the other way round, which leaves them out.
    const hole = x => `M${x - 5.6} 12.4A5.6 5 0 0 0 ${x + 5.6} 12.4A5.6 5 0 0 0 ${x - 5.6} 12.4Z`;
    const outline = 'M-20 6Q-20 .4 -13 .4H13Q20 .4 20 6V15Q19 23 12 27.4Q0 31 -12 27.4Q-19 23 -20 15Z' + eyes.map(hole).join('');
    block(ctx, 'front', HEAD, outline, 1, 3.4, white, dark(white, 0.3));
    off(ctx, 'front', HEAD, 3.4, () => {
        for (const side of [-1, 1]) {
            shape(ctx, `M${side * 12.4} 19.4L${side * 18.6} 16.8L${side * 15.6} 23Z`, red, 1);
            for (const [x, y] of [[3.6, 20.4], [8.2, 21], [3.6, 24.8], [8.2, 25]]) shape(ctx, circle(side * x, y, 1.3), ink, 0);
        }
        shape(ctx, 'M-3.6 .8H3.6L0 7.4Z', red, 1);
    });
}

// --- One-Two: a pair of boxing gloves hung round the neck by their laces ----------------------------------

function gloves(ctx) {
    off(ctx, 'front', TORSO, 1, () => {
        rod(ctx, 'M-9 0Q-6 -5 0 -5Q6 -5 9 0', '#fff6df', 1.5, 1);
    });
    const glove = (x, mirror, fist) => {
        const at = (points) => corners(points.map(([px, py]) => [x + px * mirror, py]));
        const cuff = at([[-4.6, -2.6], [4.6, -2.6], [5, 2], [-5, 2]]);
        block(ctx, 'front', TORSO, cuff, 1, 3.6, '#fff6df', dark('#fff6df', 0.3));
        const body = new Path2D();
        body.roundRect(x - 7.4, 0.8, 14.8, 14, 6.2);
        block(ctx, 'front', TORSO, body, 1, 5, fist, dark(fist, 0.4));
        off(ctx, 'front', TORSO, 5, () => {
            shape(ctx, rounded(x + mirror * 4.2 - 2.9, 1.6, 5.8, 9, 2.9), light(fist, 0.12), 1.2);
            shape(ctx, `M${x - 4} 6.6Q${x - 4} 3.8 ${x - 1.4} 3.6`, null, 1.5, light(fist, 0.6));
        });
    };
    glove(9.2, -1, red);
    glove(-8.8, 1, red);
}

// --- Title Belt: a champion's belt ----------------------------------------------------------------------------

function titleBelt(ctx) {
    const strap = '#2f3350';
    const box = TORSO;
    off(ctx, 'side', [box[0], box[1] + 1.4, ...box.slice(2)], 1.4, () => {
        shape(ctx, 'M0 13.4H27V22.4H0Z', strap, 1.4);
        shape(ctx, rounded(7.6, 11.6, 12, 12.6, 3), dark(brass, 0.22), 1.4);
        shape(ctx, circle(13.6, 17.9, 3.4), dark(red, 0.2), 1.1);
    });
    off(ctx, 'front', [box[0] + 1.4, ...box.slice(1)], 1.4, () => shape(ctx, 'M-18.4 13.4H18.4V22.4H-18.4Z', strap, 1.4));
    const plate = 'M-14 14Q-14 10 -9 10L-6 7.4L-2.8 9.4L0 6L2.8 9.4L6 7.4L9 10Q14 10 14 14V21.4Q14 25.4 9 25.8Q0 29 -9 25.8Q-14 25.4 -14 21.4Z';
    block(ctx, 'front', box, plate, 1, 5, brass, dark(brass, 0.4));
    off(ctx, 'front', box, 5, () => {
        shape(ctx, circle(0, 18, 7.2), light(brass, 0.4), 1.2);
        shape(ctx, circle(0, 18, 5.5), red, 0);
        shape(ctx, star(0, 18.4, 4.7), '#ffe9a8', 0);
        for (const side of [-1, 1]) shape(ctx, circle(side * 10.6, 18, 1.3), '#ffffff', 0.9);
    });
}

module.exports = {
    hand_wraps: [
        { slot: 'hands', place: 'on_hand', paint: handWrap },
        { slot: 'feet', place: 'on_foot', paint: ankleWrap },
    ],
    close_quarters: [{ slot: 'near_eye', place: 'on_head', paint: magnifier }],
    second_skin: [{ slot: 'visor', place: 'on_head', paint: hockeyMask }],
    one_two: [{ slot: 'neck', place: 'on_torso', paint: gloves }],
    title_belt: [{ slot: 'waist', place: 'on_torso', paint: titleBelt }],
};
