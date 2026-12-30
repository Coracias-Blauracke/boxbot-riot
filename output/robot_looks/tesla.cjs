// An electrician of genius: pink hair standing on end, round spectacles, a wide grin and a navy tailcoat.
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, coat } = require('./paint.cjs');
const pink = '#ff5fb4', skin = '#ffe0c4', navy = '#2f3a72', bolt = '#ffe45c', cream = '#fff3dc';

const zigzag = 'L12 9.4H15L8 22L10 13.4H6.4Z';

function coatSide(ctx) {
    shape(ctx, 'M12.6 2' + zigzag, dark(bolt, 0.25), 1.2);
    shape(ctx, 'M-1 21H26', null, 1.8, dark(pink, 0.3));
}

function coatFront(ctx) {
    shape(ctx, 'M-9 -1H11L1 15Z', cream, 1.2);
    shape(ctx, 'M1 4L-5.6 .6V8ZM1 4L7.6 .6V8Z', pink, 1.2);
    shape(ctx, 'M1 15V25', null, 1.3);
    for (const x of [-4, 6]) for (const y of [15.6, 20]) shape(ctx, circle(x, y, 1.1), bolt, 0.8);
    shape(ctx, 'M-9 -1L-13 7L-8 8L1 15', null, 1.2);
    shape(ctx, 'M11 -1L15 7L10 8L1 15', null, 1.2);
}

function earSide(ctx) {
    shape(ctx, 'M-1 -1H29V6H24V14H19V7H-1Z', dark(pink, 0.3), 1.2);
    shape(ctx, 'M11 12Q6 12 6 17Q6 21.6 11 21.6Q14 21 14 17Q14 12 11 12Z', dark(skin, 0.18), 1.2);
}

function face(ctx) {
    const grin = 'M-7.6 21Q1 22.6 10 20.4Q8.6 27 1 27Q-6 27 -7.6 21Z';
    shape(ctx, grin, '#ffffff', 1.4);
    shape(ctx, 'M-6 24Q1 25.2 8.6 23.6M-2.4 21.8V26.4M1.2 22V27M4.8 21.6V26.4', null, 0.9);
    shape(ctx, grin, null, 1.4);
}

const eye = x => ctx => onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 0.6, ...HEAD.slice(2)], () => {
    shape(ctx, circle(x, 12, 6), '#e9fbff', 0);
    shape(ctx, circle(x + 0.8, 12.2, 2.2), ink, 0);
    shape(ctx, circle(x, 12, 6), null, 2.8);
    shape(ctx, circle(x, 12, 6), null, 1.1, bolt);
    shape(ctx, `M${x + (x < 0 ? 6 : -6)} 11.4L${x < 0 ? 0 : 0.4} 11`, null, 1.4);
    shape(ctx, `M${x - 4.6} ${x < 0 ? 2.6 : 4}L${x + 4.6} ${x < 0 ? 4 : 2.6}`, null, 2, dark(pink, 0.35));
});

// Straight spikes all round, long and short in turn.
function ball(ctx) {
    const [x, y] = [0, 4];
    const spikes = (out, inner) => corners(Array.from({ length: 34 }, (_, i) => {
        const angle = Math.PI * 0.86 + i * Math.PI * 1.28 / 33;
        const reach = i % 2 ? inner : out * (i % 4 ? 0.88 : 1);
        return [x + Math.cos(angle) * reach * 1.04, y + Math.sin(angle) * reach];
    }).concat([[20, 20], [-20, 20]]));
    shape(ctx, spikes(41, 29), pink);
    shape(ctx, spikes(35, 26), light(pink, 0.35), 0);
}

function tuft(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    const [left, front, right] = [point(-24, HEAD[3], -14), point(-24, HEAD[3], 14), point(24, HEAD[3], 14)];
    const tips = [[-24, -17], [-13, -25], [-1, -28], [11, -25], [23, -17]];
    let path = `M${left.join(' ')}`;
    tips.forEach(([tx, ty], i) => {
        path += `L${x + tx} ${y + ty}`;
        path += i < 4 ? `L${x + tx + 7} ${y + ty * 0.52 - 1}` : `L${right.join(' ')}`;
    });
    shape(ctx, path + `L${front.join(' ')}Z`, pink);
    shape(ctx, corners([[-20, -4], [-12, -17], [-7, -6]]) + corners([[-5, -5], [-1, -20], [5, -6]]) + corners([[8, -5], [11, -17], [17, -5]]), light(pink, 0.35), 0);
}

module.exports = {
    feet: '#4a5596',
    hands: '#ffc9a4',
    torso: { ...coat(navy), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: earSide, frontPaint: face },
    layers: [
        { slot: 'behind_head', place: 'behind_head', paint: ball },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9) },
        { slot: 'crown', place: 'on_head', paint: tuft },
    ],
};
