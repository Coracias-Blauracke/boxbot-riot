// A scholar of the Renaissance: a wine red velvet cap with ear flaps, gold pince-nez, a forked white beard and a belt of flasks.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded, coat } = require('./paint.cjs');
const velvet = '#9c2350', skin = '#f0c6a4', beard = '#f4f1ea', gold = '#ffc53a';

function robeSide(ctx) {
    shape(ctx, 'M8 -1Q5 10 9 18H20Q23 8 18 -1Z', dark(velvet, 0.52), 1.2);
    shape(ctx, 'M8.4 15.4H20.6', null, 2.4, dark(gold, 0.2));
}

function robeFront(ctx) {
    shape(ctx, 'M-4.6 -1H6.6V26H-4.6Z', '#4a2a6a', 1.2);
    for (const x of [-4.6, 6.6]) {
        shape(ctx, `M${x} -1V26`, null, 3.6);
        shape(ctx, `M${x} -1V26`, null, 1.7, gold);
    }
}

const capSide = ctx => {
    // the flap comes down over the ear
    shape(ctx, 'M-1 -1H29V9H24V18Q24 24 17 24H10Q4 24 4 18V11H-1Z', dark(velvet, 0.36), 1.3);
    shape(ctx, 'M4.6 18.6Q14 21.6 23.6 18.6', null, 1.5, dark(gold, 0.15));
};

function face(ctx) {
    shape(ctx, 'M-25 -1H25V3.4H-25Z', velvet, 1.2);
    shape(ctx, 'M-25 3.4H25', null, 3.4);
    shape(ctx, 'M-25 3.4H25', null, 1.6, gold);
}

const pinceNez = x => ctx => onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 0.8, ...HEAD.slice(2)], () => {
    shape(ctx, `M${x - 5} ${x < 0 ? 6.6 : 5.8}Q${x} 4 ${x + 5} ${x < 0 ? 5.8 : 6.6}`, null, 2.8, beard);
    shape(ctx, circle(x, 12.6, 5.6), '#ffffff', 0);
    shape(ctx, circle(x + 0.8, 12.8, 2), ink, 0);
    shape(ctx, circle(x, 12.6, 5.6), null, 3.4);
    shape(ctx, circle(x, 12.6, 5.6), null, 1.6, gold);
    shape(ctx, `M${x + (x < 0 ? 5.6 : -5.6)} 11.4L.4 10.4`, null, 1.8);
});

function forkedBeard(ctx) {
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 1.4, ...HEAD.slice(2)], () => {
        const outline = 'M-22 17Q-13 20 -6 17Q-2 15.4 .6 18Q3 15.4 7 17Q14 20 22.6 17Q22 27 15 33Q12 39 8.6 45Q4 38 .6 32Q-3 38 -7.6 45Q-12 39 -14.4 33Q-21 27 -22 17Z';
        shape(ctx, outline, beard, 1.5);
        shape(ctx, 'M-5.4 22.4Q.6 25 7 22', null, 1.7);
        for (const line of ['M-14 23Q-12 32 -8 38', 'M15 23Q13 32 9 38', 'M-5 28Q-6 32 -7 34', 'M6.4 28Q7 32 8 34']) shape(ctx, line, null, 1.1, dark(beard, 0.3));
    });
}

function flaskBelt(ctx) {
    const wide = [TORSO[0] + 1.4, TORSO[1] + 1.4, TORSO[2], TORSO[3]];
    const flask = (x, color, shade) => {
        const glass = `M${x - 1.7} 15.6V19Q${x - 5} 20.6 ${x - 5} 24.4Q${x - 4.6} 28.6 ${x} 28.6Q${x + 4.6} 28.6 ${x + 5} 24.4Q${x + 5} 20.6 ${x + 1.7} 19V15.6Z`;
        shape(ctx, glass, dark(color, shade), 1.4);
        shape(ctx, circle(x + 2, 23, 1.2), '#ffffff', 0);
        shape(ctx, rounded(x - 2.4, 13.4, 4.8, 3.2, 0.8), '#c98a4a', 1.1);
    };
    onPlane(ctx, 'side', wide, () => {
        shape(ctx, 'M0 16.4H27V20.4H0Z', '#5a3526', 1.3);
        flask(8, '#ffd43a', 0.2);
        flask(19.4, '#6fdc3a', 0.2);
    });
    onPlane(ctx, 'front', wide, () => {
        shape(ctx, 'M-18.4 16.4H18.4V20.4H-18.4Z', '#7a4630', 1.3);
        flask(-10.6, '#ff4a3c', 0);
        flask(1, '#3fa8ff', 0);
        flask(12.4, '#6fdc3a', 0);
    });
}

function velvetCap(ctx) {
    ctx.save();
    ctx.translate(...point(0, HEAD[3], 0));
    // soft, and it leans to the back
    const crown = 'M-27 0Q-37 -7 -33 -14Q-26 -21 -9 -20Q8 -22 21 -17Q31 -13 27 -1Q10 -1 -7 3.4Z';
    shape(ctx, crown, velvet, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-38 4V-23H-19Q-26 -10 -8 5Z', dark(velvet, 0.36), 0);
    shape(ctx, 'M2 -16Q14 -16 20 -9', null, 3, light(velvet, 0.36));
    ctx.restore();
    shape(ctx, crown);
    shape(ctx, 'M-4 -20Q-14 -11 -10 -4M-4 -20Q6 -12 10 -5', null, 1.2);
    shape(ctx, rounded(-7.4, -23, 7, 5, 2), gold, 1.4);
    ctx.restore();
}

module.exports = {
    feet: '#7a3a5c',
    hands: '#f0c6a4',
    torso: { ...coat(velvet), sidePaint: robeSide, frontPaint: robeFront },
    head: { ...coat(skin), sidePaint: capSide, frontPaint: face },
    layers: [
        { slot: 'waist', place: 'on_torso', paint: flaskBelt },
        { slot: 'near_eye', place: 'on_head', paint: pinceNez(-8.4) },
        { slot: 'far_eye', place: 'on_head', paint: pinceNez(9.2) },
        { slot: 'lower_face', place: 'on_head', paint: forkedBeard },
        { slot: 'crown', place: 'on_head', paint: velvetCap },
    ],
};
