// A polar explorer frozen through: an icy parka, a hood with a ring of fur, a beard of icicles.
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, rounded, coat } = require('./paint.cjs');
const parka = '#7fdcf2', fur = '#fff4e6', skin = '#5b8fe0', ice = '#dff7ff', toggle = '#a8603a', navy = '#33507f';


function parkaSide(ctx) {
    shape(ctx, rounded(5, 8, 13, 9, 2), dark(parka, 0.2), 1.2);
    shape(ctx, 'M5 11.4H18', null, 1.1);
    shape(ctx, 'M-1 19.4H26V26H-1Z', dark(fur, 0.28), 1.2);
}

function parkaFront(ctx) {
    shape(ctx, 'M1.4 -1V20', null, 1.4);
    for (const y of [5, 13]) {
        shape(ctx, `M-5.6 ${y}H8.4`, null, 1.3, navy);
        shape(ctx, rounded(-1.4, y - 1.7, 6, 3.4, 1.6), toggle, 1.1);
    }
    shape(ctx, 'M-18 19.4H18V26H-18Z', fur, 1.2);
}

const faceSide = ctx => shape(ctx, 'M-1 21H29V24.4H-1Z', navy, 1.1);

function face(ctx) {
    shape(ctx, rounded(-21, 0, 42, 32, 5), skin, 0);
    // the moustache froze, and the beard under it
    const spikes = [[-12, 4], [-6.6, 6], [-1.2, 4.6], [4.4, 6.6], [10, 4]];
    shape(ctx, 'M-16 17Q-8 13.6 0 16.6Q8 13.6 17 17V19.6H-16Z'
        + spikes.map(([x, long]) => `M${x - 3} 18H${x + 3}L${x} ${18.6 + long}Z`).join(''), ice, 1.6);
    shape(ctx, 'M-15 17.2Q-8 14.6 0 17.4Q8 14.6 16 17.2V19.4H-15Z', ice, 0);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 4.2, 6.6, 8.4, 6.8, 2.8), '#ffffff', 1.1);
    shape(ctx, rounded(x + 0.2, 8.4, 3.2, 4.4, 1.4), ink, 0);
    // a heavy lid, white with frost
    shape(ctx, `M${x - 5.4} 4.6H${x + 5.4}V8.6H${x - 5.4}Z`, ice, 1.1);
});

function hood(ctx) {
    const [w, d, y] = [HEAD[0] + 1.8, HEAD[1] + 1, HEAD[3]];
    const [left, front, right] = [point(-w, y, -d), point(-w, y, d), point(w, y, d)];
    const dome = `M${left.join(' ')}Q${left[0] + 1} -13 -9 -15.4Q12 -17 ${right[0] + 1} -10L${right.join(' ')}L${front.join(' ')}Z`;
    shape(ctx, dome, light(parka, 0.3));
    shape(ctx, `M-23 -4Q-19 -11.4 -8 -12.4`, null, 1.8, '#ffffff');
    // the fur stands off round the face, in the plane of the front
    const ring = (wide, tall, wave, count) => Array.from({ length: count * 2 }, (_, i) => {
        const angle = i * Math.PI / count;
        const bend = value => Math.sign(value) * Math.abs(value) ** 0.62;
        const reach = i % 2 ? 1 : 1 + wave;
        return [bend(Math.cos(angle)) * wide * reach, 12.6 + bend(Math.sin(angle)) * tall * reach];
    });
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 2.6, HEAD[2], HEAD[3]], () => {
        const outer = ring(24.4, 17, 0.13, 17);
        const inner = ring(19.4, 13.2, -0.09, 13).reverse();
        shape(ctx, corners(outer) + corners(inner), dark(fur, 0.22), 1.6);
        shape(ctx, corners(ring(23, 15.8, 0.08, 17)) + corners(ring(20.2, 14, -0.03, 13).reverse()), fur, 0);
    });
}

module.exports = {
    feet: '#6fa9cf',
    hands: '#8fc7ee',
    torso: { ...coat(parka), sidePaint: parkaSide, frontPaint: parkaFront },
    head: { ...coat(parka), sidePaint: faceSide, frontPaint: face },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: eye(-8) },
        { slot: 'far_eye', place: 'on_head', paint: eye(8.6) },
        { slot: 'crown', place: 'on_head', paint: hood },
    ],
};
