// A bomber's pilot: a brown leather cap with flaps, a ginger moustache and a jacket with a fleece collar.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const leather = '#b8642c', fleece = '#f6e3bd', skin = '#f0c09a', ginger = '#e0702a', red = '#d8342f', brass = '#e8b445';

function jacketSide(ctx) {
    shape(ctx, 'M-1 19.6H26V26H-1Z', dark(leather, 0.62), 1.2);
    // a badge on the sleeve
    shape(ctx, circle(13, 12.4, 4.4), dark(brass, 0.2), 1.1);
    shape(ctx, 'M10.4 12.4H15.6', null, 1.6);
}

function jacket(ctx) {
    shape(ctx, 'M-18 19.6H18V26H-18Z', dark(leather, 0.45), 1.2);
    shape(ctx, 'M1 -1V20', null, 1.7);
    shape(ctx, 'M1 8V19', null, 0.8, brass);
    for (const x of [-13, 6.4]) shape(ctx, rounded(x, 11, 7.4, 5.6, 1), dark(leather, 0.2), 1.1);
}

function capSide(ctx) {
    // the flap comes down over the ear
    shape(ctx, 'M-1 -1H29V7H25V17Q25 25 17 25H9Q4 25 4 19V11H-1Z', dark(leather, 0.36), 1.3);
    shape(ctx, circle(14.4, 14.6, 4.6), dark(leather, 0.6), 1.2);
    for (const [x, y] of [[14.4, 12], [12.4, 15.4], [16.4, 15.4]]) shape(ctx, circle(x, y, 0.8), dark(brass, 0.2), 0);
}

function face(ctx) {
    shape(ctx, 'M-25 -1H25V29H20V9Q20 6 16 6H-16Q-20 6 -20 10V29H-25Z', leather, 1.3);
    shape(ctx, 'M-7 25.4Q1 28.6 9 25', null, 1.7);
}

function moustache(ctx) {
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1, ...HEAD.slice(2)], () => {
        shape(ctx, 'M0 18Q-5 14.6 -10 18.4Q-14 21 -17.4 17.6Q-18.4 16 -20.6 16.4Q-21 24.6 -13 25.4Q-4 25.6 0 21.4Q4 25.6 13 25.4Q21 24.6 20.6 16.4'
            + 'Q18.4 16 17.4 17.6Q14 21 10 18.4Q5 14.6 0 18Z', ginger, 1.4);
        shape(ctx, 'M-15.6 22Q-10 23 -5 20.4M15.6 22Q10 23 5 20.4', null, 1.1, light(ginger, 0.4));
    });
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 3.8, 8.4, 7.6, 7.4, 3.2), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 12.4, 1.9), ink, 0);
    shape(ctx, `M${x - 4.8} 7.8L${x + 4.8} 7`, null, 2.6, ginger);
});

// A low round cap with its goggles pushed up on it.
function cap(ctx) {
    const [left, front, right] = [point(-24.6, HEAD[3], -14.6), point(-24.6, HEAD[3], 14.6), point(24.6, HEAD[3], 14.6)];
    const dome = `M${left.join(' ')}Q${left[0] + 1} -15 -8 -18.4Q4 -20.4 14 -17Q${right[0] - 1} -13 ${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, dome, light(leather, 0.1), 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, `M-30 -26H-8Q-16 -12 ${front.join(' ')}L-30 2Z`, dark(leather, 0.32), 0);
    ctx.restore();
    shape(ctx, dome);
    shape(ctx, 'M2 -19Q8 -10 9 -1', null, 1.2);
    onPlane(ctx, 'front', [HEAD[0] + 1, HEAD[1] + 1, HEAD[2], HEAD[3]], () => shape(ctx, 'M-25 -5H25V-1H-25Z', '#3b3346', 1.2));
    for (let out = 0; out <= 3; out += 0.4) {
        onPlane(ctx, 'front', [HEAD[0], HEAD[1] + out, ...HEAD.slice(2)], () => {
            for (const x of [-8.6, 8.6]) shape(ctx, rounded(x - 7.6, -8.6, 15.2, 10.6, 4.6), out < 2.8 ? dark(brass, 0.4) : brass, 1.4);
        });
    }
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 3, ...HEAD.slice(2)], () => {
        for (const x of [-8.6, 8.6]) {
            shape(ctx, rounded(x - 5.4, -6.6, 10.8, 6.6, 2.8), '#6fd0ff', 1.1);
            shape(ctx, `M${x - 3} -2L${x} -5`, null, 1.5, '#ffffff');
        }
    });
}

// Fleece stands out on all sides, and a scarf is tied over it.
function collar(ctx) {
    const wool = (from, to) => {
        const count = Math.round((to - from) / 5);
        const step = (to - from) / count;
        return `M${from} -3H${to}` + Array.from({ length: count }, (_, i) => `Q${to - step * (i + 0.5)} 12 ${to - step * (i + 1)} 5`).join('') + 'Z';
    };
    onPlane(ctx, 'side', [TORSO[0] + 3, TORSO[1] + 3, TORSO[2], TORSO[3]], () => shape(ctx, wool(-1, 31), dark(fleece, 0.28), 1.5));
    onPlane(ctx, 'front', [TORSO[0] + 3, TORSO[1] + 3, TORSO[2], TORSO[3]], () => {
        shape(ctx, wool(-20, 20), fleece, 1.5);
        shape(ctx, corners([[-6, -3], [8, -3], [1, 6]]), red, 1.3);
        shape(ctx, 'M-1 4L-4 14L1 12.4L4 15L4.4 4Z', red, 1.3);
    });
}

module.exports = {
    feet: '#8a5a3c',
    hands: '#c98a5c',
    torso: { ...coat(leather), sidePaint: jacketSide, frontPaint: jacket },
    head: { ...coat(skin), sidePaint: capSide, frontPaint: face },
    layers: [
        { slot: 'neck', place: 'on_torso', paint: collar },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(8.6) },
        { slot: 'lower_face', place: 'on_head', paint: moustache },
        { slot: 'crown', place: 'on_head', paint: cap },
    ],
};
