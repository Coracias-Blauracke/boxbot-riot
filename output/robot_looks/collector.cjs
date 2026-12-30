// A butterfly collector: a pith helmet with a butterfly on it, round glasses and a net on the back.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const cork = '#fbeec2', jacket = '#e3cd86', skin = '#f6c8a4', teal = '#2aa7a0', wing = '#4a8df0', leather = '#8a5230';

function jacketSide(ctx) {
    shape(ctx, rounded(6.4, 9, 12, 9.4, 1.4), dark(jacket, 0.48), 1.2);
    shape(ctx, 'M6.4 12.4H18.4', null, 1.1);
}

function jacketFront(ctx) {
    shape(ctx, 'M1 8V25', null, 1.3);
    for (const x of [-14, 5]) {
        shape(ctx, rounded(x, 12, 10, 8, 1.2), dark(jacket, 0.16), 1.2);
        shape(ctx, `M${x} 12H${x + 10}L${x + 5} 16.4Z`, light(jacket, 0.2), 1.1);
    }
    // a neckerchief
    shape(ctx, 'M-12 -1H14L1 9Z', teal, 1.3);
    shape(ctx, 'M1 6L-3.4 12.4L1 11.4L5.4 12.4Z', light(teal, 0.2), 1.2);
}

const headSide = ctx => shape(ctx, 'M12 11Q7 11 7 16Q7 20.6 12 20.6Q15 20 15 16Q15 11 12 11Z', dark(skin, 0.2), 1.2);

function face(ctx) {
    shape(ctx, 'M-5 22Q.6 26.6 7 21.6', null, 1.9);
    for (const [x, y] of [[-17, 21], [-14, 23], [17, 20.6], [14.4, 22.6]]) shape(ctx, circle(x, y, 0.9), '#d98a6a', 0);
}

const lens = x => ctx => onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 0.8, ...HEAD.slice(2)], () => {
    shape(ctx, circle(x, 12.4, 6.8), '#ffffff', 0);
    shape(ctx, circle(x + 1, 12.6, 2.6), ink, 0);
    shape(ctx, circle(x + 1.8, 11.4, 0.9), '#ffffff', 0);
    shape(ctx, circle(x, 12.4, 6.8), null, 2.4, '#5a2f4c');
    shape(ctx, `M${x + (x < 0 ? 7 : -7)} 12L.4 11.4`, null, 1.9, '#5a2f4c');
});

function pithHelmet(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    const dome = 'M-24 -2Q-23 -20 -4 -24.4Q0 -25.4 4 -24.4Q23 -20 24 -4Z';
    shape(ctx, dome, cork, 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    shape(ctx, 'M-26 0V-27H-3Q-13 -16 -11 2Z', dark(cork, 0.26), 0);
    shape(ctx, 'M-26 -7.4Q0 -1.4 26 -8.4V2H-26Z', leather, 1.2);
    ctx.restore();
    shape(ctx, 'M0 -24.6Q-10 -16 -9 -5M2 -24.6Q14 -18 16 -6', null, 1.1);
    shape(ctx, dome);
    shape(ctx, rounded(-3, -28, 6, 4.4, 1.6), cork, 1.4);
    const brim = 'M-24 -4Q-35 -2 -37 5.4Q-24 5 -8 7.4Q12 7 36 2.6Q34 -4 24 -6Q8 -.6 -6 -.4Q-16 -1 -24 -4Z';
    shape(ctx, brim, light(cork, 0.3), 0);
    shape(ctx, 'M-37 5.4Q-24 5 -8 7.4Q12 7 36 2.6L35 -.4Q12 4 -8 4Q-24 2 -36 2.6Z', dark(cork, 0.3), 0);
    shape(ctx, brim);
    // it has sat down where it is safe
    ctx.save();
    ctx.translate(8, -12.6);
    ctx.rotate(0.22);
    for (const side of [-1, 1]) {
        shape(ctx, `M0 0Q${side * 3} -8.4 ${side * 9.4} -7.6Q${side * 11} -2 ${side * 5} .6Q${side * 9} 4 ${side * 5.4} 6.6Q${side * 1.4} 6 0 1Z`, side < 0 ? dark(wing, 0.2) : wing, 1.3);
        shape(ctx, circle(side * 6.4, -4, 1.4), '#ffe45c', 0);
        shape(ctx, `M0 -3L${side * 2.4} -7.6`, null, 1);
    }
    shape(ctx, 'M0 -3.4V4.6', null, 2.4);
    ctx.restore();
    ctx.restore();
}

function net(ctx) {
    const [x, y] = [-40, -17];
    shape(ctx, 'M-14 56L-33 -2', null, 6.4);
    shape(ctx, 'M-14 56L-33 -2', null, 3.4, '#c98a4a');
    // the bag hangs from the far side of the hoop
    const bag = `M${x - 14} ${y + 3}Q${x - 21} ${y + 28} ${x - 12} ${y + 44}Q${x - 2} ${y + 38} ${x + 8} ${y + 14}Z`;
    shape(ctx, bag, '#d9f4ea', 0);
    ctx.save();
    ctx.clip(new Path2D(bag));
    for (let i = 0; i < 9; i++) shape(ctx, `M${x - 26 + i * 5} ${y}L${x - 32 + i * 5} ${y + 46}M${x - 24} ${y + 4 + i * 5}L${x + 12} ${y + 8 + i * 5}`, null, 0.9, '#5fae9c');
    ctx.restore();
    shape(ctx, bag);
    const hoop = new Path2D();
    hoop.ellipse(x, y, 15.6, 12.4, -0.36, 0, 2 * Math.PI);
    shape(ctx, hoop, '#a8dccc', 0);
    ctx.save();
    ctx.clip(hoop);
    for (let i = -4; i < 5; i++) shape(ctx, `M${x + i * 5 - 6} ${y - 18}L${x + i * 5 + 6} ${y + 18}M${x - 18} ${y + i * 5 + 5}L${x + 18} ${y + i * 5 - 5}`, null, 0.9, '#5fae9c');
    ctx.restore();
    shape(ctx, hoop, null, 6);
    shape(ctx, hoop, null, 3, '#e8b445');
}

module.exports = {
    feet: '#8a5c3c',
    hands: '#f6c8a4',
    torso: { ...coat(jacket), sidePaint: jacketSide, frontPaint: jacketFront },
    head: { ...coat(skin), sidePaint: headSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: net },
        { slot: 'near_eye', place: 'on_head', paint: lens(-8.6) },
        { slot: 'far_eye', place: 'on_head', paint: lens(9.4) },
        { slot: 'crown', place: 'on_head', paint: pithHelmet },
    ],
};
