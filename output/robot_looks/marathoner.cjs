// A long-distance runner: a tall head of curls, a white sweatband with loose ends and a red vest with a number.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const red = '#f0323c', white = '#fff4e4', skin = '#8a5238', hair = '#26203a';

function vestSide(ctx) {
    shape(ctx, 'M7 -1Q6.4 9 13 9Q19.4 9 19 -1Z', dark(skin, 0.36), 1.2);
    shape(ctx, 'M-1 13H26V16.4H-1Z', dark(white, 0.3), 1);
    shape(ctx, 'M-1 20H26V26H-1Z', dark(hair, 0.1), 1.2);
}

function vestFront(ctx) {
    shape(ctx, 'M-18 20H18V26H-18Z', light(hair, 0.12), 1.2);
    shape(ctx, 'M-6 -1Q1 8 8 -1Z', skin, 1.2);
    shape(ctx, rounded(-10.4, 5.6, 22, 13, 1), white, 1.2);
    // an eight, which is the same in a mirror: the body is turned over when it faces left
    for (const [y, radius] of [[9.6, 2.1], [14.4, 2.5]]) shape(ctx, circle(0.6, y, radius), null, 2.2);
}

const headSide = ctx => {
    shape(ctx, 'M-1 -1H29V3H25V12H19V4H-1Z', dark(hair, 0.1), 0);
    shape(ctx, 'M11.4 12.4Q6.6 12.4 6.6 17Q6.6 21.6 11.4 21.6Q14.6 21 14.6 17Q14.6 12.4 11.4 12.4Z', dark(skin, 0.14), 1.2);
};

function face(ctx) {
    shape(ctx, 'M-6.6 20.6Q1 23.4 9.4 19.6Q8 26.4 1.4 26.4Q-5 26.4 -6.6 20.6Z', '#ffffff', 1.4);
    for (const x of [-15.4, 16.4]) shape(ctx, `M${x} 17.6Q${x + 1.6} 20.6 ${x} 21.8Q${x - 1.6} 20.6 ${x} 17.6Z`, '#8fdcff', 0.9);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 3.8, 10, 7.6, 7, 3), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 13.6, 2), ink, 0);
    shape(ctx, `M${x - 4.4} ${inner < 0 ? 8.4 : 9.6}L${x + 4.4} ${inner < 0 ? 9.6 : 8.4}`, null, 2, hair);
});

function flatTop(ctx) {
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    // curls all the way round
    const edge = [[-27.4, -1], [-31, -8], [-31.4, -15], [-29, -21.6], [-22, -25.4], [-14, -27], [-6, -28], [2, -28.6], [10, -28.6], [18, -27.4], [25.4, -24], [30.4, -18], [31, -11], [28, -3]];
    const curls = `M${left.join(' ')}L${edge[0].join(' ')}` + edge.slice(1).map(([x, y], i) => {
        const [a, b] = edge[i];
        const long = Math.hypot(x - a, y - b);
        return `A${long * 0.56} ${long * 0.56} 0 0 1 ${x} ${y}`;
    }).join('') + `L${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, curls, hair, 0);
    ctx.save();
    ctx.clip(new Path2D(curls));
    shape(ctx, `M-36 -32H-14Q-20 -14 ${front.join(' ')}L-36 4Z`, dark(hair, 0.5), 0);
    for (const [x, y] of [[-6, -20], [4, -22], [14, -20], [22, -14], [-1, -13], [10, -11], [18, -6], [2, -5]]) {
        shape(ctx, `M${x - 2.6} ${y}A2.6 2.6 0 0 1 ${x + 2.6} ${y}`, null, 1.3, light(hair, 0.32));
    }
    ctx.restore();
    shape(ctx, curls);
}

// The band is on the head for good; its ends fly out behind.
function bandEnds(ctx) {
    shape(ctx, 'M-24 4L-38 -3L-47 0L-42.6 3.4L-46 7.4L-36 5.4L-24 11Z', white, 1.5);
    shape(ctx, 'M-24 6L-35 7L-42 13L-37 13.6L-37.6 18L-31 13.4L-24 12Z', dark(white, 0.2), 1.5);
}

function band(ctx) {
    onPlane(ctx, 'side', [HEAD[0] + 1, ...HEAD.slice(1)], () => shape(ctx, 'M-1 .6H29V7H-1Z', dark(white, 0.28), 1.3));
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1, ...HEAD.slice(2)], () => {
        shape(ctx, 'M-24.6 .6H24.6V7H-24.6Z', white, 1.3);
        shape(ctx, 'M-24 3.8H24', null, 1.7, red);
    });
}

module.exports = {
    feet: '#ff5a5a',
    hands: '#a5684a',
    torso: { ...coat(red), sidePaint: vestSide, frontPaint: vestFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'behind_head', place: 'behind_head', paint: bandEnds },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.4, 1) },
        { slot: 'crown', place: 'on_head', paint: flatTop },
        { slot: 'forehead', place: 'on_head', paint: band },
    ],
};
