// An army engineer: a steel helmet with a net and leaves in it, black paint under the eyes and a reel of wire on the back.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const drab = '#6b7a42', steel = '#55643a', leaf = '#7cc23a', skin = '#dba274', wood = '#c98a4a', wire = '#ff8a2e', web = '#c9b87c';

const patches = [['M-20 3Q-10 -2 -7 5Q-3 10 -10 11Q-18 10 -20 3Z', 0.45], ['M6 -2Q18 -2 19 5Q12 10 7 5Z', 0.45], ['M-8 21Q0 15 5 20Q10 27 0 27Q-7 26 -8 21Z', 0.45], ['M12 14Q18 11 19 18Q15 22 11 19Z', 0.45]];

function coatSide(ctx) {
    shape(ctx, 'M3 3Q12 -1 14 6Q11 12 5 9ZM15 15Q24 12 26 19Q20 24 14 20Z', dark(drab, 0.62), 0);
    shape(ctx, 'M-1 15H26V19H-1Z', dark(web, 0.36), 1.2);
}

function coatFront(ctx) {
    for (const [patch, shade] of patches) shape(ctx, patch, dark(drab, shade), 0);
    shape(ctx, 'M1 -1V26', null, 1.3);
    // webbing with two pouches
    for (const x of [-12, 9]) shape(ctx, `M${x} -1H${x + 4}V16H${x}Z`, web, 1.2);
    shape(ctx, 'M-18 15H18V19H-18Z', web, 1.2);
    for (const x of [-14, 6]) {
        shape(ctx, rounded(x, 13, 9, 9, 1.2), dark(web, 0.18), 1.3);
        shape(ctx, `M${x} 16.4H${x + 9}`, null, 1.1);
    }
}

const headSide = ctx => {
    shape(ctx, 'M18 -1Q17 14 24 30', null, 3.6);
    shape(ctx, 'M18 -1Q17 14 24 30', null, 1.6, dark(web, 0.3));
    shape(ctx, 'M10.4 11Q5.6 11 5.6 15.6Q5.6 20 10.4 20Q13.6 19.4 13.6 15.6Q13.6 11 10.4 11Z', dark(skin, 0.2), 1.2);
};

function face(ctx) {
    for (const x of [-10.4, 11]) shape(ctx, `M${x - 6.4} 16.4L${x + 6.4} 16V19.6L${x - 5} 20.2Z`, ink, 0);
    shape(ctx, 'M-5 24.4H7.4', null, 1.9);
    shape(ctx, 'M-25 27Q0 31 25 26', null, 3, web);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 4, 7.6, 8, 7, 3), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 11.2, 2), ink, 0);
    shape(ctx, `M${x - 5} ${inner < 0 ? 5.6 : 7}L${x + 5} ${inner < 0 ? 7 : 5.6}`, null, 2.4, '#4a3226');
});

function helmet(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    const sprig = (x, y, angle, long, color) => {
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(angle);
        shape(ctx, `M0 1Q${-long * 0.42} ${-long * 0.5} 0 ${-long}Q${long * 0.42} ${-long * 0.5} 0 1Z`, color, 1.4);
        shape(ctx, `M0 0V${-long * 0.66}`, null, 1, dark(color, 0.45));
        ctx.restore();
    };
    for (const [x, y, angle, long, color] of [[-20, -13, -1, 15, dark(leaf, 0.2)], [-14, -18, -0.4, 17, leaf], [-3, -20, -0.7, 14, dark(leaf, 0.2)], [4, -20, 0.1, 18, leaf], [14, -18, 0.6, 16, dark(leaf, 0.12)], [21, -12, 1.1, 15, leaf]]) sprig(x, y, angle, long, color);
    const dome = 'M-29 .6Q-29 -20 -5 -23Q14 -24.6 24 -13Q29 -8 29.4 -1L34 1.6Q20 4.4 -5 7.4Q-24 5.4 -31.4 2.4Z';
    shape(ctx, dome, steel, 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, 'M-34 6V-26H-14Q-20 -10 -10 8Z', dark(steel, 0.38), 0);
    for (let i = -5; i < 8; i++) shape(ctx, `M${i * 8 - 12} -26Q${i * 8} -8 ${i * 8 - 2} 10M${i * 8 + 12} -26Q${i * 8 - 4} -10 ${i * 8 - 10} 10`, null, 0.9, light(steel, 0.4));
    ctx.restore();
    shape(ctx, dome);
    shape(ctx, 'M-30 -1Q-5 5 32 -.6', null, 3.8);
    shape(ctx, 'M-30 -1Q-5 5 32 -.6', null, 1.7, web);
    for (const [x, y, angle, long, color] of [[-12, .4, 0.5, 13, leaf], [-8, 1, -0.5, 12, dark(leaf, 0.2)], [16, -.6, 0.3, 13, leaf]]) sprig(x, y, angle, long, color);
    ctx.restore();
}

// A wooden reel on a frame, wound with wire.
function reel(ctx) {
    const oval = (x, y, wide, tall) => {
        const drawn = new Path2D();
        drawn.ellipse(x, y, wide, tall, 0, 0, 2 * Math.PI);
        return drawn;
    };
    const [x, y, long] = [-45, 24, 23];
    shape(ctx, 'M-14 44H-24M-14 8H-24', null, 6);
    shape(ctx, 'M-14 44H-24M-14 8H-24', null, 3, '#59607a');
    shape(ctx, oval(x + long, y - 2, 9, 25), dark(wood, 0.4));
    const drum = `M${x} ${y - 18}L${x + long} ${y - 20}V${y + 16}L${x} ${y + 18}Z`;
    shape(ctx, drum, wire, 0);
    ctx.save();
    ctx.clip(new Path2D(drum));
    shape(ctx, `M${x} ${y + 7}L${x + long} ${y + 5}V${y + 30}H${x}Z`, dark(wire, 0.32), 0);
    for (let i = 0; i < 7; i++) shape(ctx, `M${x + 5 + i * 3.4} ${y - 22}Q${x + 9 + i * 3.4} ${y} ${x + 5 + i * 3.4} ${y + 20}`, null, 1, dark(wire, 0.55));
    ctx.restore();
    shape(ctx, drum);
    shape(ctx, oval(x, y, 9.4, 25), wood);
    shape(ctx, oval(x, y, 6.6, 19.4), null, 1.1, dark(wood, 0.4));
    shape(ctx, oval(x, y, 3, 6.6), '#59607a', 1.4);
    // the end of the wire
    const end = `M${x + 16} ${y + 17}Q${x + 17} ${y + 32} ${x + 7} ${y + 33}`;
    shape(ctx, end, null, 4.2);
    shape(ctx, end, null, 1.9, wire);
}

module.exports = {
    feet: '#5a4a3c',
    hands: '#dba274',
    torso: { ...coat(drab), sidePaint: coatSide, frontPaint: coatFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: reel },
        { slot: 'near_eye', place: 'on_head', paint: eye(-8.6, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.6, 1) },
        { slot: 'crown', place: 'on_head', paint: helmet },
    ],
};
