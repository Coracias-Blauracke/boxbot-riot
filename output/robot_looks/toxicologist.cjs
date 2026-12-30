// A toxicologist in a suit of acid yellow: a hood with a window, a valve and a sign on the chest.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const suit = '#d6ea2c', tape = '#7d6bb0', skin = '#c9a58c', glass = '#2b2f4a';

function suitSide(ctx) {
    shape(ctx, 'M-1 17.4H26V21.4H-1Z', dark(tape, 0.3), 1.1);
    shape(ctx, 'M8 -1Q10 8 8 17.4', null, 1.2);
}

function suitFront(ctx) {
    shape(ctx, 'M-18 17.4H18V21.4H-18Z', tape, 1.1);
    // three open rings about one middle
    const [x, y] = [0.6, 8.6];
    for (const color of [null, suit]) {
        for (let i = 0; i < 3; i++) {
            const angle = -Math.PI / 2 + i * 2 * Math.PI / 3;
            const [cx, cy] = [x + Math.cos(angle) * 3.7, y + Math.sin(angle) * 3.7];
            if (color) shape(ctx, circle(cx + Math.cos(angle) * 0.9, cy + Math.sin(angle) * 0.9, 2.1), color, 0);
            else shape(ctx, circle(cx, cy, 4), ink, 0);
        }
    }
    shape(ctx, circle(x, y, 1.1), suit, 0);
}

function hoodSide(ctx) {
    shape(ctx, 'M-1 22.6H29V26.6H-1Z', dark(tape, 0.3), 1.1);
    shape(ctx, 'M10 -1Q13 10 10 22.6', null, 1.2);
}

function hoodFront(ctx) {
    shape(ctx, 'M-25 22.6H25V26.6H-25Z', tape, 1.1);
    const window = rounded(-20, 2.6, 40, 16.4, 5);
    shape(ctx, window, glass, 0);
    ctx.save();
    ctx.clip(window);
    shape(ctx, rounded(-17, 6, 34, 20, 7), skin, 0);
    shape(ctx, 'M-16.6 -2H-12.6L-20 14V6Z', '#8f97c8', 0);
    ctx.restore();
    shape(ctx, window, null, 3.6);
    shape(ctx, window, null, 1.3, '#9aa3bd');
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 11.6, 4.4), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 11.8, 2), ink, 0);
    shape(ctx, `M${x - 4.6} 6.6L${x + 4.6} 6`, null, 1.8, '#5a3a34');
});

const valve = ctx => {
    const at = [0.4, 23.4];
    for (let out = 0; out <= 3.6; out += 0.4) {
        onPlane(ctx, 'front', [HEAD[0], HEAD[1] + out, ...HEAD.slice(2)], () => shape(ctx, circle(...at, 5.2), '#5a6484', 1.5));
    }
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 3.6, ...HEAD.slice(2)], () => {
        shape(ctx, circle(...at, 5.2), '#c3cede', 1.3);
        for (const y of [-2, 0.2, 2.4]) shape(ctx, `M${at[0] - 2.8} ${at[1] + y}H${at[0] + 2.8}`, null, 1.1);
    });
};

// The hood stands round and high over the head, with a seam from its back to the window.
function hood(ctx) {
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    const dome = `M${left.join(' ')}Q${left[0] - 1} -16 -10 -21.6Q-1 -25.4 9 -22.4Q${right[0] + 1.4} -17.6 ${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, dome, suit, 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, `M-30 -26H-6Q-13 -14 ${front[0]} ${front[1] + 1}L-30 2Z`, dark(suit, 0.3), 0);
    shape(ctx, 'M4 -20.4Q16 -17.6 21 -8', null, 2.6, light(suit, 0.65));
    ctx.restore();
    shape(ctx, dome);
    shape(ctx, `M-5 -23.4Q-13 -13 ${front.join(' ')}`, null, 1.3);
}

module.exports = {
    feet: '#7a6aa8',
    hands: '#a493d8',
    torso: { ...coat(suit), sidePaint: suitSide, frontPaint: suitFront },
    head: { ...coat(suit), sidePaint: hoodSide, frontPaint: hoodFront },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(8.6) },
        { slot: 'lower_face', place: 'on_head', paint: valve },
        { slot: 'crown', place: 'on_head', paint: hood },
    ],
};
