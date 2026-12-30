// A collector of junk: a rucksack taller than he is, a bobble hat, a long grey beard and a patched olive coat.
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const olive = '#8d9440', skin = '#e8b48c', beard = '#cfc8bd', sack = '#c98a3c', wool = '#a2ac3e', cream = '#ffe9c4', rope = '#e8cf9a';

const stitch = (ctx, line, color) => {
    ctx.save();
    ctx.setLineDash([1.6, 1.8]);
    shape(ctx, line, null, 1, color);
    ctx.restore();
};

function coatSide(ctx) {
    shape(ctx, 'M6 11L18 10L18.6 20L7 21Z', dark('#4a7fb0', 0.3), 1.2);
    shape(ctx, 'M-1 22.6H26', null, 1.3);
}

function coatFront(ctx) {
    shape(ctx, 'M2 -1V25', null, 1.4);
    shape(ctx, 'M-15 13L-4 12L-3.4 21.6L-14.4 22Z', '#c85f4a', 1.2);
    stitch(ctx, 'M-13.4 14.4L-5.4 13.6L-5 20.4L-13 20.6Z', cream);
    shape(ctx, 'M6.4 14.6H15.4V21.6H6.4Z', dark(olive, 0.25), 1.2);
    // the straps of the rucksack
    for (const x of [-13, 9]) shape(ctx, `M${x} -1H${x + 5}V10L${x + 2.4} 12.4L${x} 10Z`, '#8a5230', 1.2);
    shape(ctx, circle(2, 6, 1.3), cream, 0.9);
}

const headSide = ctx => {
    shape(ctx, 'M29 15H20Q18 18 17 22L12 30H29Z', dark(beard, 0.34), 1.2);
    shape(ctx, 'M11 11Q6 11 6 16Q6 20.6 11 20.6Q14.4 20 14.4 16Q14.4 11 11 11Z', dark(skin, 0.2), 1.2);
};

function face(ctx) {
    shape(ctx, 'M-4 12.4Q0 9.6 4.6 12.4Q6.4 17 1 17.6Q-5 17 -4 12.4Z', '#f08a6a', 1.2);
}

function longBeard(ctx) {
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1.4, ...HEAD.slice(2)], () => {
        shape(ctx, 'M-24 14Q-20 19 -13 17Q-6 14.6 0 18Q7 14.6 14 17Q20 19 24 14L23 26L17 31L13 29.6L9 37L4 33.6L0 40L-5 33.6L-9 36.6L-13 29.6L-18 31L-23.4 26Z', beard, 1.5);
        shape(ctx, 'M-5.6 22.4Q0 25.4 7 22', null, 1.6);
        for (const x of [-13, -3, 5, 13]) shape(ctx, `M${x} ${24 + Math.abs(x) % 3}V${29}`, null, 1.1, dark(beard, 0.32));
    });
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, circle(x, 9.6, 3.6), '#ffffff', 1.1);
    shape(ctx, circle(x + 0.9, 9.8, 1.9), ink, 0);
    shape(ctx, `M${x - 5} 5.4Q${x} 3.2 ${x + 5} 5.4`, null, 3, light(beard, 0.3));
});

function bobbleHat(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, 'M-25 -4Q-24 -21 -4 -23.4H4Q24 -21 25 -5Z', wool);
    shape(ctx, 'M-20 -9L-13 -15L-6 -9L1 -15L8 -9L15 -15L21 -10', null, 2.4, cream);
    shape(ctx, corners(Array.from({ length: 20 }, (_, i) => {
        const angle = i * Math.PI / 10;
        const reach = i % 2 ? 6.4 : 8;
        return [Math.cos(angle) * reach, -27 + Math.sin(angle) * reach];
    })), cream, 1.5);
    const cuff = 'M-29 -4.6Q0 -10 29 -7.4V2Q14 1.4 -7 5.4L-29 3Z';
    shape(ctx, cuff, dark(wool, 0.24), 1.6);
    for (let i = 0; i < 9; i++) shape(ctx, `M${-23 + i * 6} ${-4 - i * 0.2}V${1.6 - Math.max(0, i - 4) * 0.4}`, null, 1.1, dark(wool, 0.55));
    ctx.restore();
}

// Everything he owns, with a pipe out of the top and a pan on the side.
function rucksack(ctx) {
    shape(ctx, 'M-46 -10L-50 -33L-45.6 -34L-40 -10Z', '#a8603a', 1.5);
    shape(ctx, 'M-33 -10V-38', null, 6.2);
    shape(ctx, 'M-33 -10V-37', null, 3.2, '#9fb0c8');
    shape(ctx, rounded(-37.4, -41, 8.8, 5.4, 1.4), '#7a8aa8', 1.4);
    const bag = 'M-55 6Q-56 -12 -42 -13H-14V56H-46Q-56 56 -56 44Z';
    shape(ctx, bag, sack, 0);
    shape(ctx, 'M-55 6Q-56 -12 -42 -13H-40Q-48 -8 -47 8L-46 56Q-56 56 -56 44Z', dark(sack, 0.3), 0);
    shape(ctx, bag);
    // the flap and its buckle
    shape(ctx, 'M-55 4Q-56 -13 -42 -14H-14V12Q-34 17 -55 10Z', dark(sack, 0.16), 1.5);
    shape(ctx, 'M-38 12H-33V24H-38Z', '#8a5230', 1.3);
    shape(ctx, rounded(-39.4, 17, 7.8, 5.4, 1), '#e8b445', 1.2);
    shape(ctx, rounded(-52, 28, 21, 21, 3), light(sack, 0.12), 1.5);
    shape(ctx, 'M-52 34H-31', null, 1.3);
    // a pan hung on a loop of rope
    shape(ctx, 'M-55 10L-59 17', null, 4);
    shape(ctx, 'M-55 10L-59 17', null, 1.7, rope);
    shape(ctx, 'M-59.4 16V30', null, 5);
    shape(ctx, 'M-59.4 16V30', null, 2.4, '#7a8aa8');
    shape(ctx, circle(-59.4, 36, 7.4), '#56617f', 1.5);
    shape(ctx, circle(-59.4, 36, 4.6), '#3c4562', 0);
}

module.exports = {
    feet: '#7d5a3c',
    hands: '#e0a880',
    torso: { ...coat(olive), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: rucksack },
        { slot: 'near_eye', place: 'on_head', paint: eye(-9) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.6) },
        { slot: 'lower_face', place: 'on_head', paint: longBeard },
        { slot: 'crown', place: 'on_head', paint: bobbleHat },
    ],
};
