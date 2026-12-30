// A spearman: a steel helmet with a crest, a tunic and three spears on the back.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, point, onPlane, bodyOutline } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, rounded, coat } = require('./paint.cjs');
const steel = '#a0afca', violet = '#8b4fe0', leather = '#6b4030', brass = '#e8b445', glow = '#d9fbff';

// Strips of a skirt under a belt, on both planes.
function skirt(ctx, from, to, shade) {
    for (let x = from; x < to; x += 5.6) {
        shape(ctx, `M${x} 16H${x + 5.6}V26H${x}Z`, dark(steel, shade), 1.1);
    }
    shape(ctx, `M${from - 1} 12.6H${to + 1}V17H${from - 1}Z`, dark(leather, shade), 1.2);
}

const tunicSide = ctx => skirt(ctx, 1, 23, 0.36);

function tunic(ctx) {
    skirt(ctx, -16.8, 16, 0);
    // the strap that carries the spears
    shape(ctx, 'M-17 -1H-9L13 13H4.5L-17 2Z', leather, 1.2);
    shape(ctx, rounded(-3.2, 11.8, 7, 6, 1.4), brass, 1.2);
}

function cheek(ctx) {
    shape(ctx, 'M-1 21.5H29V25.4H-1Z', violet, 1.2);
    shape(ctx, 'M29 7Q18 7 17 17.4', null, 1.2);
}

// The opening of the helmet, with the nose guard between the eyes.
function opening(ctx) {
    shape(ctx, 'M-20 8.6Q-10 5.6 -3.4 8.2L-2 17.4H1L2.4 8.2Q10 5.6 20 8.6L18.6 16.4Q12 19.6 5.4 17.6L4 30H-5L-6.4 17.6Q-13 19.6 -18.6 16.4Z',
        '#1b1f33', 1.4);
    shape(ctx, 'M-3.2 5V17.6L-.5 21L2.2 17.6V5Z', light(steel, 0.35), 1.2);
    shape(ctx, 'M-25 -1H25V4.4H-25Z', violet, 1.2);
}

const eye = x => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, `M${x - 4.4} 11.2L${x + 4.4} 11.2V13.4Q${x} 16.6 ${x - 4.4} 13.4Z`, glow, 0);
});

// Runs from the front of the lid to its back.
function crest(ctx) {
    const [front, back] = [point(1, HEAD[3], 12), point(1, HEAD[3], -12)];
    const holder = `M${back[0] - 3} ${back[1] - 4}L${front[0] + 3} ${front[1] - 4}V${front[1] - .2}L${back[0] - 3} ${back[1]}Z`;
    const brush = `M${back[0] - 3} ${back[1] - 3.4}Q${back[0] - 9} -12 ${back[0] - 8} -17Q0 -29 ${front[0] + 6} -17`
        + `Q${front[0] + 8} -11 ${front[0] + 3} ${front[1] - 3.4}Z`;
    shape(ctx, brush, violet, 0);
    ctx.save();
    ctx.clip(new Path2D(brush));
    shape(ctx, 'M-24 -10Q0 -18 24 -9V2H-24Z', dark(violet, 0.3), 0);
    for (let i = 0; i <= 5; i++) {
        const x = back[0] - 1 + i * 4.4;
        shape(ctx, `M${x} -4L${x + (i - 2.5) * 1.8} ${-19 + Math.abs(i - 2.5) * 1.2}`, null, 1.1);
    }
    ctx.restore();
    shape(ctx, brush);
    shape(ctx, holder, brass, 1.3);
}

// Side by side, all at one angle.
function spears(ctx) {
    ctx.lineCap = 'butt';
    for (const x of [-15, -23, -31]) {
        ctx.save();
        ctx.translate(x, -8);
        ctx.rotate(-0.2);
        shape(ctx, 'M0 0V58', null, 2.6 + bodyOutline * 2);
        shape(ctx, 'M0 0V57', null, 2.6, '#a9693f');
        const tip = [[0, -15], [4.2, -5], [1.8, 1], [-1.8, 1], [-4.2, -5]];
        shape(ctx, corners(tip), '#dfe8f5');
        shape(ctx, corners([[0, -13], [0, 0], [-1.4, 0], [-3.4, -5]]), dark(steel, 0.1), 0);
        shape(ctx, 'M-2.6 1H2.6V4.6H-2.6Z', brass, 1.3);
        ctx.restore();
    }
}

module.exports = {
    feet: '#a987e6',
    hands: '#b9a2e8',
    torso: { ...coat(violet), sidePaint: tunicSide, frontPaint: tunic },
    head: { ...coat(steel), sidePaint: cheek, frontPaint: opening },
    layers: [
        { slot: 'back', place: 'behind', paint: spears },
        { slot: 'near_eye', place: 'on_head', paint: eye(-10.6) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.8) },
        { slot: 'crown', place: 'on_head', paint: crest },
    ],
};
