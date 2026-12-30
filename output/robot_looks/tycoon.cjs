// A tycoon: a tall silk hat, white side whiskers, a black coat with a fur collar and a gold chain over a gold waistcoat.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, coat } = require('./paint.cjs');
const black = '#34364e', silk = '#2a2b42', gold = '#ffc93c', whisker = '#f4f1ea', skin = '#f4b8a0', fur = '#a86a3c', band = '#c22c4a';

const coatSide = ctx => shape(ctx, 'M7 13H19V18H7Z', dark(black, 0.5), 1.2);

function coatFront(ctx) {
    shape(ctx, 'M-9 -1H11L9 26H-7Z', gold, 1.3);
    shape(ctx, 'M1 4V26', null, 1.2);
    for (const y of [11, 21]) shape(ctx, circle(1, y, 1.2), '#8a5a1c', 0);
    // the chain from pocket to pocket, and what hangs on it
    shape(ctx, 'M-7.6 13Q1 21 9.6 13', null, 3.6);
    shape(ctx, 'M-7.6 13Q1 21 9.6 13', null, 1.6, '#fff3b8');
    shape(ctx, circle(1, 18, 3), '#fff3b8', 1.2);
}

const headSide = ctx => {
    shape(ctx, 'M29 -1H16V10Q12 18 15 25Q21 30 29 28Z', dark(whisker, 0.3), 1.3);
    shape(ctx, 'M10 10Q5.4 10 5.4 14.6Q5.4 19 10 19Q13.2 18.4 13.2 14.6Q13.2 10 10 10Z', dark(skin, 0.2), 1.2);
};

function face(ctx) {
    // a red nose and a mouth that has said no
    shape(ctx, 'M-3.6 12.6Q1 9.4 5.6 12.6Q7.4 18 1 18.4Q-5.4 18 -3.6 12.6Z', '#f08a80', 1.2);
    shape(ctx, 'M-6 24.4Q1 21 8.4 24', null, 2);
}

function whiskers(ctx) {
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1, ...HEAD.slice(2)], () => {
        const left = 'M-25 0H-20Q-19 12 -12 17Q-6 19 -8 23Q-10 29 -17 31Q-19 27 -21 32Q-23 27 -26 29Z';
        const right = 'M25 0H21Q20 12 13.6 17Q8 19 10 23Q12 29 18 31Q20 27 22 31Q23 27 25 28Z';
        for (const outline of [left, right]) shape(ctx, outline, whisker, 1.4);
        for (const line of ['M-21 14Q-18 20 -13 22', 'M-22 21Q-19 25 -16 26', 'M22 14Q19 20 15 22', 'M22 21Q20 25 17 26']) shape(ctx, line, null, 1.1, dark(whisker, 0.3));
    });
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 9.6, 3.5), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.9, 10, 1.8), ink, 0);
    shape(ctx, `M${x - 5} ${inner < 0 ? 4.4 : 6.6}L${x + 5} ${inner < 0 ? 6.6 : 4.4}`, null, 3.2, whisker);
});

function silkHat(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    const crown = 'M-18 -1L-20.4 -38Q0 -42.4 20.4 -38L18 -1Z';
    shape(ctx, crown, silk, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-22 2V-44H-10L-8 2Z', dark(silk, 0.5), 0);
    shape(ctx, 'M8 -42H13.4L11.6 2H7Z', '#7c82b4', 0);
    shape(ctx, 'M-22 -12Q0 -7 22 -12V2H-22Z', band, 1.3);
    ctx.restore();
    shape(ctx, crown);
    const top = new Path2D();
    top.ellipse(0, -38.4, 20.4, 3, 0, 0, 2 * Math.PI);
    shape(ctx, top, light(silk, 0.22), 1.4);
    const brim = 'M-33 -6.6Q-35 -9.4 -31 -8.4Q-20 -3.4 0 -3Q20 -3.4 31 -8.4Q35 -9.4 33 -6Q24 4.4 0 5.4Q-24 4.4 -33 -6.6Z';
    shape(ctx, brim, light(silk, 0.12), 0);
    shape(ctx, 'M-33 -6.6Q-24 4.4 0 5.4Q24 4.4 33 -6Q20 1.6 0 2.2Q-20 1.6 -33 -6.6Z', dark(silk, 0.4), 0);
    shape(ctx, brim);
    ctx.restore();
}

function furCollar(ctx) {
    const wide = [TORSO[0] + 3.4, TORSO[1] + 3.4, TORSO[2], TORSO[3]];
    const tufts = (from, to, low) => {
        const count = Math.round((to - from) / 4.4);
        const step = (to - from) / count;
        return `M${from} -3H${to}` + Array.from({ length: count }, (_, i) => `L${to - step * (i + 0.5)} ${low(to - step * (i + 0.5)) + 3.4}L${to - step * (i + 1)} ${low(to - step * (i + 1))}`).join('') + 'Z';
    };
    onPlane(ctx, 'side', wide, () => shape(ctx, tufts(-1, 32, () => 5), dark(fur, 0.34), 1.5));
    onPlane(ctx, 'front', wide, () => {
        shape(ctx, tufts(-20.4, -5, x => 6 + (x + 20) * 0.34), fur, 1.5);
        shape(ctx, tufts(7, 20.4, x => 6 + (20 - x) * 0.34), light(fur, 0.12), 1.5);
        shape(ctx, 'M1 2L-6 -2V6.4ZM1 2L8 -2V6.4Z', band, 1.3);
        shape(ctx, circle(1, 2.2, 1.9), light(band, 0.3), 1.1);
    });
}

module.exports = {
    feet: '#4a4a62',
    hands: '#f7f4ee',
    torso: { ...coat(black), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'neck', place: 'on_torso', paint: furCollar },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(10, 1) },
        { slot: 'lower_face', place: 'on_head', paint: whiskers },
        { slot: 'crown', place: 'on_head', paint: silkHat },
    ],
};
