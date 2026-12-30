// A pool hustler: eyeshade, moustache, waistcoat and a cue on the back.
const { ink, HEAD, TORSO, point, polygon, onPlane, shell, bodyOutline } = require('../robot_base/shell.cjs');
const { mix, dark, light, shape, corners, rounded, coat } = require('./paint.cjs');
const cream = '#efe3c4', brass = '#e8b445', red = '#e0483e', tan = '#dca070';
const navy = '#46548a', green = '#36ad6c', hair = '#4a2c26';
const LID = mix(tan, hair, 0.32);

function waistcoatSide(ctx) {
    shape(ctx, 'M0 19.5H24V26H0Z', '#2a2f45', 1.2);
    shape(ctx, 'M5 0Q6 9 12 9Q18 9 19 0Z', dark(cream, 0.25), 1.2);
}

function waistcoat(ctx) {
    shape(ctx, 'M-17 17L-3 17L1 22L5 17L17 17V26H-17Z', '#39405c', 0);
    shape(ctx, 'M-17 17.6L-4 17.6L1 22L6 17.6L17 17.6', null, 1.3);
    shape(ctx, 'M-7 -1L9 -1L1 13Z', cream, 0);
    shape(ctx, 'M-9 -1L-7 -1L1 13L1 21', null, 1.3);
    shape(ctx, 'M11 -1L9 -1L1 13', null, 1.3);
    shape(ctx, 'M-12 -1L-8 -1L-.4 12.5L-8 8L-6 5.5L-10.5 4Z', light(navy, 0.2), 1);
    shape(ctx, 'M14 -1L10 -1L2.4 12.5L10 8L8 5.5L12.5 4Z', light(navy, 0.2), 1);
    shape(ctx, 'M8 13.5H14', null, 1.2);
    shape(ctx, rounded(-3.25, 14.35, 2.5, 2.5, 1.25), brass, 0);
}

function sideburn(ctx) {
    shape(ctx, 'M0 -1H28V5H24V13H18V5.5H0Z', hair, 1.1);
    shape(ctx, 'M13 13Q8 13 8 17.5Q8 22 13 22Q16 21 16 17.5Q16 13 13 13Z', tan, 1.2);
}

function moustache(ctx) {
    shape(ctx, 'M0 19.3Q-5 15.8 -10 19.5Q-13 21.8 -16 19.4Q-15.4 25.6 -8.5 25.2Q-3 25 0 22.4'
        + 'Q3 25 8.5 25.2Q15.4 25.6 16 19.4Q13 21.8 10 19.5Q5 15.8 0 19.3Z', hair, 1.1);
    // a toothpick
    for (const [color, width] of [[ink, 2.6], [cream, 1.1]]) shape(ctx, 'M9 25.8L23 27.6', null, width, color);
}

// Half closed.
const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 5, 8.5, 10, 9, 3), ink, 0);
    shape(ctx, rounded(x - 1.4, 12, 5, 4.6, 1.6), '#ffd873', 0);
    shape(ctx, `M${x - 5.6} 6H${x + 5.6}V12.6H${x - 5.6}Z`, LID, 1.1);
});

function eyeshade(ctx) {
    const [width, depth, height, y] = [25, 15, 5.2, 0];
    shell(ctx, width, depth, height, y, { ...coat(green), top: hair });
    ctx.lineWidth = 0.5;
    polygon(ctx, [point(-23.4, y, -13.4), point(23.4, y, -13.4), point(23.4, y, 13.4), point(-23.4, y, 13.4)], hair);
    const edge = y + height;
    shape(ctx, corners([
        point(-width, edge - 0.6, depth), point(width, edge - 0.6, depth),
        point(width - 3, edge + 3.6, depth + 9), point(-width + 5, edge + 3.6, depth + 9),
    ]), light(green, 0.12));
    shape(ctx, `M${point(-width + 9, edge + 1.8, depth + 4).join(' ')}L${point(width - 7, edge + 1.8, depth + 4).join(' ')}`,
        null, 1.1, light(green, 0.5));
}

const bowTie = ctx => onPlane(ctx, 'front', TORSO, () => {
    shape(ctx, 'M1 .2L-9 -4.4Q-10.4 .2 -9 5Z', red);
    shape(ctx, 'M1 .2L11 -4.4Q12.4 .2 11 5Z', red);
    shape(ctx, rounded(-1.8, -2.7, 5.6, 5.8, 1.5), light(red, 0.2), 1.4);
});

function cue(ctx) {
    const [from, to] = [[-30, 60], [4, -19]];
    const at = share => from.map((value, i) => value + (to[i] - value) * share).join(' ');
    ctx.lineCap = 'butt';
    for (const [start, end, width, color] of [
        [-0.02, 1.02, 2.6, cream], [0, 0.34, 3.6, '#7b2f3a'], [0.34, 0.38, 3.6, brass],
        [0.38, 0.93, 2.6, '#e0b06a'], [0.93, 0.97, 2.6, cream], [0.97, 1.01, 2.6, '#4aa3e0'],
    ]) {
        for (const [stroke, wide] of [[ink, width + bodyOutline * 2], [color, width]]) {
            shape(ctx, `M${at(start)}L${at(end)}`, null, wide, stroke);
        }
    }
}

module.exports = {
    feet: '#8a5a45',
    hands: '#e6b084',
    torso: { ...coat(navy), top: cream, sidePaint: waistcoatSide, frontPaint: waistcoat },
    head: { ...coat(tan), top: hair, sidePaint: sideburn, frontPaint: moustache },
    layers: [
        { slot: 'back', place: 'behind', paint: cue },
        { slot: 'near_eye', place: 'on_head', paint: eye(-9.5) },
        { slot: 'far_eye', place: 'on_head', paint: eye(8.5) },
        { slot: 'crown', place: 'on_head', paint: eyeshade },
        { slot: 'chest_plate', place: 'in_front', paint: bowTie },
    ],
};
