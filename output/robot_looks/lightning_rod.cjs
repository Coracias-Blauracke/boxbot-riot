// A knight who stands where it strikes: a great helm of copper gone green, a rod on top and a cable that leads it down the back.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const patina = '#4fa892', copper = '#d9763c', brass = '#ffc53a', bolt = '#ffe95c', steel = '#c3cede';

// Green runs down over what is still copper.
const runs = (from, to, y, long) => {
    const count = Math.round((to - from) / 7);
    const step = (to - from) / count;
    return `M${from} -2H${to}` + Array.from({ length: count }, (_, i) => {
        const x = to - step * i;
        return `V${y + long[i % long.length]}Q${x - step * 0.3} ${y + long[i % long.length] + 4} ${x - step * 0.6} ${y + long[i % long.length]}V${y}H${x - step}`;
    }).join('') + 'Z';
};

function plateSide(ctx) {
    shape(ctx, runs(-1, 26, 4, [3, 8, 5]), dark(patina, 0.36), 1.2);
    for (const x of [5, 20]) shape(ctx, circle(x, 20, 1.3), dark(brass, 0.2), 0.8);
}

function plateFront(ctx) {
    shape(ctx, 'M-18 18.4L1 21.4L18 18.4', null, 1.3);
    shape(ctx, runs(-18, 18, 3.4, [6, 2, 4, 8, 3]), patina, 1.2);
    shape(ctx, 'M3.4 5.4L-4.6 14.4H.2L-2.4 21L6.6 11.6H1.8Z', bolt, 1.3);
}

const helmSide = ctx => {
    shape(ctx, 'M-1 22H29V26H-1Z', dark(copper, 0.36), 1.2);
    for (const [x, y] of [[5, 5], [23, 5], [5, 18], [23, 18]]) shape(ctx, circle(x, y, 1.2), dark(brass, 0.2), 0.8);
};

function helmFront(ctx) {
    // a cross of bare copper with the slits in its arms
    shape(ctx, 'M-25 7H-3V-1H5V7H25V15H5V29H-3V15H-25Z', copper, 1.3);
    shape(ctx, 'M-25 24H-3M5 24H25', null, 1.2);
    for (const side of [-1, 1]) for (const [x, y] of [[8.4, 19], [13, 19], [17.6, 19]]) shape(ctx, circle(1 + side * x, y, 1.3), ink, 0);
    for (const x of [-21, -12, 14, 22]) shape(ctx, circle(x, 3.2, 1.2), brass, 0.8);
}

const eye = (x, wide) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - wide / 2, 8.6, wide, 5, 1), ink, 0);
    shape(ctx, corners([[x - 3, 9.4], [x + 4, 9.4], [x + 3, 12.8], [x - 2, 12.8]]), bolt, 0);
});

function rodAndCap(ctx) {
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    const dome = `M${left.join(' ')}L-20 -12L0 -17L20 -12L${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, dome, light(patina, 0.18), 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, `M-30 4V-20H0L${front.join(' ')}Z`, dark(patina, 0.3), 0);
    ctx.restore();
    shape(ctx, dome);
    shape(ctx, `M0 -17L${front.join(' ')}`, null, 1.3);
    // the rod: a copper ball, two crossbars and a gilt point
    const bar = (line, color, width) => {
        shape(ctx, line, null, width + 3);
        shape(ctx, line, null, width, color);
    };
    bar('M0 -17V-50', copper, 3.4);
    bar('M-11 -31V-38M11 -31V-38M-11 -31H11', brass, 2);
    shape(ctx, rounded(-6, -20.4, 12, 5.4, 1.6), brass, 1.5);
    shape(ctx, circle(0, -42, 5.4), copper, 1.5);
    shape(ctx, circle(1.6, -43.8, 1.5), '#ffe0c8', 0);
    shape(ctx, corners([[-2.6, -47.4], [0, -63], [2.6, -47.4]]), light(brass, 0.4), 1.5);
}

// The cable, from the helm to a clamp by the ground.
function cable(ctx) {
    const line = 'M-22 -4Q-41 -9 -41 12V38Q-41 52 -31 53H-12';
    shape(ctx, line, null, 7);
    shape(ctx, line, null, 4, copper);
    ctx.save();
    ctx.setLineDash([1.4, 3]);
    ctx.lineCap = 'butt';
    shape(ctx, line, null, 4, dark(copper, 0.4));
    ctx.restore();
    for (const y of [14, 32]) shape(ctx, rounded(-45.4, y, 9, 4.6, 1.2), steel, 1.4);
}

module.exports = {
    feet: '#4f9c8a',
    hands: '#d98a5a',
    torso: { ...coat(copper), sidePaint: plateSide, frontPaint: plateFront },
    head: { ...coat(patina), sidePaint: helmSide, frontPaint: helmFront },
    layers: [
        { slot: 'back', place: 'behind', paint: cable },
        { slot: 'near_eye', place: 'on_head', paint: eye(-12, 16) },
        { slot: 'far_eye', place: 'on_head', paint: eye(13.6, 15) },
        { slot: 'crown', place: 'on_head', paint: rodAndCap },
    ],
};
