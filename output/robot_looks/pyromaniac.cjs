// A pyromaniac: hair of flame, dark goggles, soot, a wide grin and a coat with fire at its hem.
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, shape, circle, coat } = require('./paint.cjs');
const red = '#e8302a', orange = '#ff7a2e', pale = '#ffe56b', skin = '#f2b99a', coal = '#3a3444', soot = '#6d4a4c';

const licks = (from, to, foot, tips) => {
    const step = (to - from) / tips.length;
    return `M${from} ${foot}` + tips.map((tip, i) => `Q${from + step * (i + 0.15)} ${tip + 3} ${from + step * (i + 0.62)} ${tip}`
        + `Q${from + step * (i + 0.72)} ${foot - 4} ${from + step * (i + 1)} ${foot - 4}`).join('') + `V${foot}Z`;
};

function coatSide(ctx) {
    shape(ctx, licks(-1, 26, 25.4, [12, 16, 11]), dark(red, 0.3), 1.2);
    shape(ctx, licks(-1, 26, 26.6, [18.6, 20.6, 18]), dark(orange, 0.25), 0);
}

function coatFront(ctx) {
    shape(ctx, 'M-8 -1H10L1 8Z', skin, 1.2);
    shape(ctx, 'M1 8V25', null, 1.3);
    shape(ctx, licks(-18, 18, 25.4, [12.6, 9, 14, 10]), red, 1.2);
    shape(ctx, licks(-18, 18, 26.6, [18.8, 16.4, 19.6, 17]), pale, 0);
}

function sootSide(ctx) {
    shape(ctx, 'M9 13Q14 9 18 13Q20 19 14 21Q9 20 9 13Z', dark(skin, 0.2), 1.3);
    shape(ctx, 'M-1 6H29V10H-1Z', dark(coal, 0.2), 1.1);
}

function face(ctx) {
    shape(ctx, 'M-25 23Q-18 19 -12 24L-10 30H-25ZM12 30Q15 24 25 23V30Z', soot, 0);
    shape(ctx, 'M-25 6H25V10H-25Z', coal, 1.1);
    // the grin goes from cheek to cheek
    const grin = 'M-11 18.6Q0 22 12 17.8Q10.6 26.4 1 26.4Q-9 26.4 -11 18.6Z';
    shape(ctx, grin, '#fff7e6', 1.4);
    for (const x of [-6, -2, 2, 6]) shape(ctx, `M${x} 20V25.4`, null, 0.9);
    shape(ctx, grin, null, 1.4);
}

const goggle = x => ctx => {
    for (let out = 0; out <= 3; out += 0.4) {
        onPlane(ctx, 'front', [HEAD[0], HEAD[1] + out, ...HEAD.slice(2)], () => shape(ctx, circle(x, 9.6, 6.6), '#8b93ab', 1.5));
    }
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 3, ...HEAD.slice(2)], () => {
        shape(ctx, circle(x, 9.6, 4.8), '#ff8a1e', 1.1);
        shape(ctx, circle(x + 0.6, 10, 1.7), ink, 0);
        shape(ctx, `M${x - 3.2} 8.6L${x - 0.8} 6.2`, null, 1.5, '#ffffff');
    });
};

function flameHair(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const outer = 'M-27.4 1.4Q-34 -7 -27 -17Q-26.4 -11 -22 -10.6Q-23 -22 -12 -29Q-13 -21 -7 -19Q-4 -28 5 -35Q3.4 -25 10 -20.6'
        + 'Q14 -22 15.6 -28Q22 -20 20 -12.4Q24 -12.4 27 -17.6Q32 -8 27.4 -.8L20 1Q8 -.6 -7 3.4Z';
    shape(ctx, outer, red);
    shape(ctx, 'M-22 .4Q-26 -5 -20.6 -9.6Q-17 -7 -16 -11Q-16 -18 -13 -20Q-12 -13 -6 -13Q-1 -17 1.6 -25Q4 -15 10.6 -13.6Q15 -14.4 16.4 -18'
        + 'Q18 -10 20.4 -8Q24 -7 25 -9.4Q26.6 -4 22 -1.4Q8 -2.6 -7 1.4Z', orange, 0);
    shape(ctx, 'M-14 -.4Q-16 -5 -10.6 -7Q-5 -7 -1 -13Q2 -7.4 8 -7Q13 -7 16 -9Q17 -4.6 13 -2.6Q4 -2.4 -7 0Z', pale, 0);
    ctx.restore();
}

module.exports = {
    feet: '#6a5f74',
    hands: '#eeb497',
    torso: { ...coat(coal), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: sootSide, frontPaint: face },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: goggle(-9.4) },
        { slot: 'far_eye', place: 'on_head', paint: goggle(9.4) },
        { slot: 'crown', place: 'on_head', paint: flameHair },
    ],
};
