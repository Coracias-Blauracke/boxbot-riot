// A works foreman: a flat tweed cap, grey whiskers, a mustard waistcoat and two machine arms on the back.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded, coat } = require('./paint.cjs');
const mustard = '#e2ac2c', shirt = '#dfe6ee', skin = '#f0b896', whisker = '#8f94a8', tweed = '#59607a', red = '#d8443a', steel = '#c3cede', arm = '#ffc22e';

function waistcoatSide(ctx) {
    // the shirt sleeve shows at the shoulder
    shape(ctx, 'M5.6 -1Q5 10 12.6 10Q20 10 19.4 -1Z', dark(shirt, 0.3), 1.2);
    shape(ctx, 'M-1 20H26V26H-1Z', dark(tweed, 0.36), 1.2);
}

function waistcoatFront(ctx) {
    shape(ctx, 'M-18 20H18V26H-18Z', tweed, 1.2);
    shape(ctx, 'M-8 -1H10L1 12Z', shirt, 1.2);
    shape(ctx, 'M-1.4 1H3.4L2.4 4L4.4 11L1 14L-2.4 11L-.4 4Z', red, 1.2);
    shape(ctx, 'M1 14V20', null, 1.2);
    // a watch on its chain
    shape(ctx, 'M1 17Q6 20 10 15.4', null, 1.5, '#fff0b8');
    shape(ctx, circle(11, 14.6, 2.7), '#fff0b8', 1.1);
    shape(ctx, rounded(-13.6, 8.4, 7, 5.4, 1), dark(mustard, 0.2), 1.1);
    shape(ctx, 'M-11.6 9V4.6M-8.8 9V5.4', null, 1.8, '#3f86e8');
}

const whiskerSide = ctx => {
    shape(ctx, 'M29 -1H18V9Q15 18 19 25Q23 27 29 24Z', dark(whisker, 0.36), 1.2);
    shape(ctx, 'M11 11Q6 11 6 16Q6 20.6 11 20.6Q14.4 20 14.4 16Q14.4 11 11 11Z', dark(skin, 0.2), 1.2);
};

function face(ctx) {
    // side whiskers that meet the moustache, a bare chin
    shape(ctx, 'M-25 -1H-18Q-20 12 -14 16Q-6 13.6 1 17Q8 13.6 15 16Q21 12 19 -1H25V25Q14 27.4 8.4 21.6Q4 23.4 1 20.6Q-3 23.4 -7.4 21.6Q-13 27.4 -25 25Z', whisker, 1.3);
    shape(ctx, 'M-4 24.4H6', null, 1.6);
}

const eye = (x, inner) => ctx => onPlane(ctx, 'front', HEAD, () => {
    shape(ctx, rounded(x - 3.8, 7.4, 7.6, 6.4, 2.6), '#ffffff', 1.1);
    shape(ctx, circle(x + 1, 10.8, 1.9), ink, 0);
    shape(ctx, `M${x - 4.8} ${inner < 0 ? 5 : 7}L${x + 4.8} ${inner < 0 ? 7 : 5}`, null, 2.8, dark(whisker, 0.3));
});

function flatCap(ctx) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const crown = 'M-29 2Q-33 -9 -20 -12.4Q0 -16 22 -11.4Q32 -9 30 -3L24 -1.6L-7 3Z';
    shape(ctx, crown, tweed, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-34 4V-14H-19Q-22 -6 -8 4Z', dark(tweed, 0.34), 0);
    for (let i = -3; i < 6; i++) shape(ctx, `M${i * 7} -16L${i * 7 - 6} 4M${i * 7 - 8} -14L${i * 7 + 4} 4`, null, 0.9, light(tweed, 0.3));
    ctx.restore();
    shape(ctx, crown);
    shape(ctx, 'M-6.4 3Q12 4.6 31 -3.4Q37 -2 36 1.6Q20 9.4 -2 7.4Q-8 6.4 -6.4 3Z', dark(tweed, 0.18), 1.6);
    ctx.restore();
}

// Rigid tubes between joints; one ends in a claw, the other in a spanner.
function machineArms(ctx) {
    const limb = (line, color, width) => {
        shape(ctx, line, null, width + 3);
        shape(ctx, line, null, width, color);
    };
    const joint = ([x, y], size) => {
        shape(ctx, circle(x, y, size), steel, 1.5);
        shape(ctx, circle(x, y, size * 0.36), ink, 0);
    };
    const build = (points, shade, tool) => {
        const [root, elbow, wrist] = points;
        limb(`M${root.join(' ')}L${elbow.join(' ')}`, dark(arm, shade), 5.4);
        limb(`M${elbow.join(' ')}L${wrist.join(' ')}`, dark(arm, shade + 0.1), 4.4);
        ctx.save();
        ctx.translate(...wrist);
        tool();
        ctx.restore();
        joint(root, 4.6);
        joint(elbow, 4.6);
        joint(wrist, 3.4);
    };
    build([[12, 34], [40, 14], [32, -16]], 0.2, () => {
        ctx.rotate(-0.2);
        shape(ctx, 'M-3 0V-9Q-9 -12 -8 -21L-3.4 -16.4H3.4L8 -21Q9 -12 3 -9V0Z', dark(steel, 0.14), 1.5);
    });
    build([[-14, 38], [-48, 22], [-41, -14]], 0, () => {
        ctx.rotate(0.12);
        shape(ctx, rounded(-6, -7, 12, 6, 1.6), '#59607a', 1.5);
        for (const side of [-1, 1]) shape(ctx, corners([[side * 1.4, -6], [side * 8.6, -10], [side * 9.4, -18], [side * 3, -24], [side * 5, -16], [side * 1.4, -11]]), steel, 1.5);
    });
}

module.exports = {
    feet: '#6d5140',
    hands: '#f0b896',
    torso: { ...coat(mustard), sidePaint: waistcoatSide, frontPaint: waistcoatFront },
    head: { ...coat(skin), sidePaint: whiskerSide, frontPaint: face },
    layers: [
        { slot: 'back', place: 'behind', paint: machineArms },
        { slot: 'near_eye', place: 'on_head', paint: eye(-9, -1) },
        { slot: 'far_eye', place: 'on_head', paint: eye(9.6, 1) },
        { slot: 'crown', place: 'on_head', paint: flatCap },
    ],
};
