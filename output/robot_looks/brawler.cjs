// A boxer: a padded blue head guard, a plaster, a towel round the neck and blue trunks.
const { ink, HEAD, TORSO, onPlane, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, rounded, coat } = require('./paint.cjs');
const blue = '#2f7bff', skin = '#d98a68', cream = '#fff3dc', hair = '#2b2233';

function trunksSide(ctx) {
    shape(ctx, 'M-1 13H26V26H-1Z', dark(blue, 0.36), 1.2);
    shape(ctx, 'M-1 11.6H26V15.6H-1Z', dark(cream, 0.3), 1.1);
}

function trunks(ctx) {
    shape(ctx, 'M-1 -1V8.4M-10 6.4Q-5 9.8 -1 7.4Q5 9.8 11 6.4', null, 1.2);
    shape(ctx, 'M-18 13H18V26H-18Z', blue, 1.2);
    shape(ctx, 'M12.6 15H18V26H12.6Z', cream, 1);
    shape(ctx, 'M-18 11.6H18V15.6H-18Z', cream, 1.1);
}

const jaw = ctx => {
    shape(ctx, 'M-5.6 20.4Q1 17.4 8 20.2Q7.6 24.8 1 24.8Q-5 24.8 -5.6 20.4Z', cream, 1.3);
    for (const x of [-1.8, 1.4, 4.6]) shape(ctx, `M${x} 19V24.6`, null, 0.8);
    // a plaster over the cheek
    shape(ctx, 'M11 15.6L18.6 18.6L17.4 22L9.8 19Z', '#ffe2a6', 1);
};

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 3.8, 9.8, 7.6, 6, 2.6), '#ffffff', 1.1);
    shape(ctx, rounded(x + 0.2, 10.6, 3, 4.4, 1.3), ink, 0);
    shape(ctx, `M${x - 4.6} ${inner < 0 ? 8.4 : 10.6}L${x + 4.6} ${inner < 0 ? 10.6 : 8.4}`, null, 2.4, hair);
});

// Thick pads that stand off the head: a brow, a cheek and an ear.
function headGuard(ctx) {
    const plane = (name, out, paint) => onPlane(ctx, name, name === 'front'
        ? [HEAD[0] + 2.4, HEAD[1] + out, HEAD[2], HEAD[3]] : [HEAD[0] + out, HEAD[1] + 2.4, HEAD[2], HEAD[3]], paint);
    plane('side', 2.4, () => {
        shape(ctx, 'M0 -2H32.8V29H20V21H9V8H0Z', dark(blue, 0.36));
        shape(ctx, rounded(8.4, 8.4, 13, 13.4, 5), dark(blue, 0.12), 1.4);
        shape(ctx, rounded(12, 12, 5.8, 6.2, 2.8), ink, 0);
    });
    plane('front', 2.4, () => {
        shape(ctx, 'M-26.4 -2H26.4V26Q22.4 26 21 20Q20.6 7.4 14 7.4H-14Q-19.6 7.4 -19 15Q-18.6 23 -14 26L-15 29H-26.4Z', blue);
        shape(ctx, 'M-9 -2H9V7.4H-9Z', cream, 1.2);
        shape(ctx, 'M-23.4 11V23', null, 1.6, light(blue, 0.45));
    });
    const [w, d, y] = [HEAD[0] + 2.4, HEAD[1] + 2.4, HEAD[3] - 2];
    shape(ctx, corners([point(-w, y, -d), point(w, y, -d), point(w, y, d), point(-w, y, d)]), light(blue, 0.42));
    shape(ctx, corners([point(-w + 6, y, -d + 4), point(w - 6, y, -d + 4), point(w - 6, y, d - 4), point(-w + 6, y, d - 4)]), hair, 0);
    // a tuft of hair through the open top
    const [x, base] = point(0, y, 0);
    shape(ctx, `M${x - 10} ${base}Q${x - 13} ${base - 8} ${x - 7} ${base - 11}L${x - 3} ${base - 8}L${x + 2} ${base - 13}`
        + `L${x + 5} ${base - 8}L${x + 11} ${base - 10}Q${x + 13} ${base - 4} ${x + 10} ${base - .6}Z`, hair);
}

function towel(ctx) {
    onPlane(ctx, 'side', [TORSO[0] + 1, ...TORSO.slice(1)], () => shape(ctx, 'M-1 -2H26V4H-1Z', dark(cream, 0.25), 1.3));
    onPlane(ctx, 'front', [TORSO[0], TORSO[1] + 1, ...TORSO.slice(2)], () => {
        shape(ctx, 'M-18 -2H18V3H-18Z', cream, 0);
        for (const x of [-17, 9]) {
            shape(ctx, `M${x} -2H${x + 8}V17H${x}Z`, cream);
            shape(ctx, `M${x + .8} 12.6H${x + 7.2}`, null, 1.9, blue);
        }
    });
}

module.exports = {
    feet: '#5f9bff',
    hands: '#f0a07c',
    torso: { ...coat(skin), sidePaint: trunksSide, frontPaint: trunks },
    head: { ...coat(skin), frontPaint: jaw },
    layers: [
        { slot: 'neck', place: 'on_torso', paint: towel },
        { slot: 'near_eye', place: 'on_head', paint: eye(-9, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.4, 1) },
        { slot: 'crown', place: 'on_head', paint: headGuard },
    ],
};
