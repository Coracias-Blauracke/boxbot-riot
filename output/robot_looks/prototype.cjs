// Not finished yet: bare steel, the lid open on wires and a lamp, black and yellow tape, and two eyes that are not a pair.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const metal = '#8b95a6', yellow = '#ffd02e', hole = '#262b3e';
const wires = ['#ff4f4f', '#3fa8ff', '#6fdc4a', '#ffb02e'];

const wire = (ctx, line, color) => {
    shape(ctx, line, null, 3.9);
    shape(ctx, line, null, 1.8, color);
};

function hazard(ctx, x, y, wide, tall, shade) {
    const strip = new Path2D(`M${x} ${y}H${x + wide}V${y + tall}H${x}Z`);
    shape(ctx, strip, dark(yellow, shade), 0);
    ctx.save();
    ctx.clip(strip);
    for (let at = x - tall; at < x + wide; at += 8) shape(ctx, corners([[at, y + tall], [at + tall, y], [at + tall + 4, y], [at + 4, y + tall]]), ink, 0);
    ctx.restore();
    shape(ctx, strip, null, 1.2);
}

const bolts = (ctx, list) => list.forEach(([x, y]) => shape(ctx, circle(x, y, 1.1), ink, 0));

function bodySide(ctx) {
    shape(ctx, 'M12.6 -1V26', null, 1.2);
    bolts(ctx, [[3.4, 4], [3.4, 20], [21, 4], [21, 20]]);
}

function bodyFront(ctx) {
    // the panel of the chest was never put on
    shape(ctx, rounded(-13.4, 2.6, 18, 13, 1.6), hole, 1.4);
    ctx.save();
    ctx.clip(rounded(-13.4, 2.6, 18, 13, 1.6));
    wires.forEach((color, i) => wire(ctx, `M${-15 + i * 5} 1Q${-6 - i * 2} 9 ${-14 + i * 6} 18`, color));
    ctx.restore();
    shape(ctx, rounded(-13.4, 2.6, 18, 13, 1.6), null, 1.4);
    shape(ctx, circle(11.4, 6, 2.6), '#ff4f4f', 1.2);
    bolts(ctx, [[9, 12.6], [14, 12.6]]);
    hazard(ctx, -18, 18.6, 36, 5.6, 0);
}

function headSide(ctx) {
    shape(ctx, 'M-1 20H29', null, 1.2);
    bolts(ctx, [[4, 4], [24, 4], [4, 24], [24, 24]]);
    // a welded patch
    shape(ctx, 'M8 7L20 6V16L9 17Z', dark(metal, 0.16), 1.3);
    for (const x of [10, 13, 16]) shape(ctx, `M${x} 5.4V8`, null, 1);
}

function face(ctx) {
    shape(ctx, 'M1 -1V7', null, 1.2);
    bolts(ctx, [[-21, 4], [21.4, 3], [-21, 24], [21, 24]]);
    // a loudspeaker for a mouth
    shape(ctx, rounded(-7, 19.4, 16, 6.6, 1.6), hole, 1.3);
    for (const x of [-3.4, 0, 3.4, 6]) shape(ctx, `M${x - .4} 20.4V25`, null, 1.2, '#aab6cc');
}

function bigEye(ctx) {
    const [x, y] = [-9.4, 11.4];
    const plane = out => [HEAD[0], HEAD[1] + out, ...HEAD.slice(2)];
    for (let out = 0; out <= 6; out += 0.35) onPlane(ctx, 'front', plane(out), () => shape(ctx, circle(x, y, 8.4), ink, 0));
    for (let out = 0.6; out < 6; out += 0.35) onPlane(ctx, 'front', plane(out), () => shape(ctx, circle(x, y, 7), dark(metal, 0.36), 0));
    onPlane(ctx, 'front', plane(6), () => {
        shape(ctx, circle(x, y, 7.6), light(metal, 0.4), 1.5);
        shape(ctx, circle(x, y, 5.4), '#ff4338', 1.2);
        shape(ctx, circle(x + 0.6, y + 0.4, 2.4), '#5a1022', 0);
        shape(ctx, circle(x - 1.8, y - 2, 1.4), '#ffffff', 0);
    });
}

const smallEye = ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(5.6, 7.6, 10.4, 7.4, 1.4), hole, 1.4);
    shape(ctx, rounded(9.4, 9.2, 4.4, 4.4, 0.6), '#7dff6a', 0);
});

function openLid(ctx) {
    const spot = (x, y, z) => point(x, HEAD[3] + y, z);
    // the lid stands up on its hinge along the back edge
    const [a, b] = [spot(-23, 0, -13), spot(23, 0, -13)];
    const [c, d] = [[b[0] + 1, b[1] - 24], [a[0] - 3, a[1] - 22]];
    shape(ctx, corners([a, b, c, d]), metal);
    const inside = corners([[a[0] + 3, a[1] - 3], [b[0] - 3, b[1] - 3], [c[0] - 3, c[1] + 4], [d[0] + 4, d[1] + 4]]);
    shape(ctx, inside, dark(metal, 0.3), 1.2);
    for (const [x, y] of [[-20, -18], [2, -21], [-19, -8]]) shape(ctx, circle(x, y, 1.1), ink, 0);
    // what is in the head comes out of it
    shape(ctx, corners([spot(-21, 0, -11), spot(21, 0, -11), spot(21, 0, 11), spot(-21, 0, 11)]), hole, 1.3);
    wire(ctx, 'M-15 0Q-18 -17 -8 -14Q-1 -11 -4 0', wires[0]);
    wire(ctx, 'M-8 0Q-6 -20 5 -13Q9 -8 4 0', wires[1]);
    wire(ctx, 'M13 -1Q13 -12 20 -11Q27 -8 23 1L22 7', wires[3]);
    wire(ctx, 'M-17 1Q-28 -8 -29 0Q-29 6 -27 9', wires[2]);
    // a lamp on a spring
    for (const [width, color] of [[4, ink], [1.9, '#dfe8f5']]) shape(ctx, 'M9 0L5.6 -3L12.6 -5L5.6 -8L12.6 -10L5.6 -13L12.6 -15L9 -18', null, width, color);
    shape(ctx, 'M5 -18H13.4L12 -23H6.4Z', '#59607a', 1.4);
    shape(ctx, 'M5 -24Q1 -29 3 -33.4Q5.4 -38 9.4 -38Q14 -38 16 -33.4Q17.4 -29 13.4 -24Z', '#fff08a', 1.5);
    shape(ctx, 'M7 -25L8 -31L9.4 -28.6L11 -31L12 -25', null, 1.1, '#e08a2c');
    // the front wall of the box hides where they start
    const edge = [spot(-24, 0, 14), spot(24, 0, 14)];
    shape(ctx, corners([edge[0], edge[1], [edge[1][0], edge[1][1] + 3.4], [edge[0][0], edge[0][1] + 3.4]]), light(metal, 0.3), 1.4);
}

module.exports = {
    feet: '#7f8898',
    hands: '#a8b1c0',
    torso: { ...coat(metal), sidePaint: bodySide, frontPaint: bodyFront },
    head: { ...coat(metal), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'near_eye', place: 'on_head', paint: bigEye },
        { slot: 'far_eye', place: 'on_head', paint: smallEye },
        { slot: 'crown', place: 'on_head', paint: openLid },
    ],
};
