// A porcupine in armour: a mane of quills over the head and back, a small snout and an iron breastplate.
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, coat } = require('./paint.cjs');
const fur = '#6b6f86', muzzle = '#e9cfae', iron = '#8f9db8', quill = '#fff0cf', tip = '#2b2d40', brass = '#e8b445';

function plateSide(ctx) {
    shape(ctx, 'M-1 8.6H26M-1 16.6H26', null, 1.3);
    for (const y of [4, 12.6, 21]) for (const x of [5, 19]) shape(ctx, circle(x, y, 1.1), dark(brass, 0.2), 0.7);
}

function plateFront(ctx) {
    shape(ctx, 'M1 -1V26', null, 1.3);
    shape(ctx, 'M-18 16.6L1 20L18 16.6', null, 1.3);
    shape(ctx, 'M-13 3Q-13 10 -6 12', null, 1.8, light(iron, 0.6));
    for (const [x, y] of [[-14, 21], [14, 21], [-4, 3], [6, 3]]) shape(ctx, circle(x, y, 1.2), brass, 0.8);
}

const furSide = ctx => {
    shape(ctx, 'M12.6 10Q6.6 10.4 7 16.4Q8 21.6 13.4 21Q18 19.4 17.4 14.4Q16.6 10 12.6 10Z', dark(muzzle, 0.3), 1.3);
    shape(ctx, 'M10.6 15.6Q12 12.6 14.4 15', null, 1.2);
};

function face(ctx) {
    // the pale mask of the snout, with two long teeth
    shape(ctx, 'M-15 30Q-17 17 -6 15.4Q1 13.6 8 15.4Q19 17 17 30Z', muzzle, 1.2);
    shape(ctx, 'M-3.4 24H1V29.6H-3.4ZM1 24H5.4V29.6H1Z', '#ffffff', 1);
    shape(ctx, 'M-8.4 22.4Q-3.6 25.4 1 22.6Q5.6 25.4 10.4 22.4', null, 1.4);
    shape(ctx, 'M-4.4 15.6Q1 13 6.4 15.6Q6 20.4 1 21.4Q-4 20.4 -4.4 15.6Z', ink, 0);
    shape(ctx, circle(-1, 16.6, 1.1), '#ffffff', 0);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 10.4, 3.7), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.8, 10.8, 1.9), ink, 0);
    shape(ctx, `M${x - 5} ${inner < 0 ? 5.4 : 8.4}L${x + 5} ${inner < 0 ? 8.4 : 5.4}`, null, 2.6, tip);
});

// Every quill is seated under the ones before it.
function quills(ctx, [x, y], list, wide) {
    for (const [angle, from, long] of list) {
        const [c, s] = [Math.cos(angle), Math.sin(angle)];
        const at = (along, across) => [x + c * along - s * across, y + s * along + c * across];
        shape(ctx, corners([at(from, -wide), at(from + long * 0.6, -wide * 0.8), at(from + long, 0), at(from + long * 0.6, wide * 0.8), at(from, wide)]), quill, 1.5);
        shape(ctx, corners([at(from + long * 0.66, -wide * 0.72), at(from + long, 0), at(from + long * 0.66, wide * 0.72)]), tip, 0);
    }
}

function backQuills(ctx) {
    const row = (from, to, count, start, long) => Array.from({ length: count }, (_, i) => [from + (to - from) * i / (count - 1), start, long + (i % 2 ? 0 : 4)]);
    quills(ctx, [-8, 34], row(2.3, 4.2, 9, 8, 33), 3.4);
    quills(ctx, [-8, 34], row(2.42, 4.1, 8, 6, 24), 3.4);
}

function mane(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    const row = (count, reach, long, y0) => {
        for (let i = 0; i < count; i++) {
            const share = i / (count - 1) - 0.5;
            // they lie back, away from the face
            quills(ctx, [x + share * reach, y + y0], [[-Math.PI / 2 - 0.42 + share * 0.9, 0, long - Math.abs(share) * 7]], 3.1);
        }
    };
    row(9, 44, 29, -0.6);
    row(8, 40, 19, 0);
    shape(ctx, `M${left.join(' ')}Q-20 -7 -7 -6Q14 -9 ${right.join(' ')}L${front.join(' ')}Z`, light(fur, 0.12));
}

module.exports = {
    feet: '#7a7f98',
    hands: '#e0c4a2',
    torso: { ...coat(iron), sidePaint: plateSide, frontPaint: plateFront },
    head: { ...coat(fur), sidePaint: furSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: backQuills },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(10, 1) },
        { slot: 'crown', place: 'on_head', paint: mane },
    ],
};
