// The items of the bouncing build.
const { Path2D } = require('@napi-rs/canvas');
const { FIT, FRAME, HEAD, TORSO, point, onPlane } = require('../robot_base/shell.cjs');
const { dark, shape, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, leather, rod, off, tube } = require('./parts.cjs');

// --- Ricochet Kit: a belt of rubber balls ---------------------------------------

function belt(ctx) {
    const standing = out => [TORSO[0] + out, TORSO[1] + out, TORSO[2], TORSO[3]];
    for (const [plane, strap, balls] of [
        ['side', 'M0 15H26V20H0Z', [[6.5, '#7bd14a'], [20, '#ff6fae']]],
        ['front', 'M-18 15H18V20H-18Z', [[-11.5, yellow], [1, '#4ab4ff'], [13.5, '#ff5a45']]],
    ]) {
        onPlane(ctx, plane, standing(1), () => shape(ctx, strap, leather, 1.3));
        onPlane(ctx, plane, standing(2.5), () => balls.forEach(([x, color]) => {
            shape(ctx, circle(x, 17.5, 5.1), color, 1.5);
            shape(ctx, circle(x - 1.6, 15.8, 1.4), '#ffffff', 0);
        }));
    }
}

// --- Side Mirrors: a car's wing mirrors -------------------------------------------

function nearMirror(ctx) {
    onPlane(ctx, 'side', HEAD, () => rod(ctx, 'M4 15L-7 17', gun, 2.2, 1.3));
    const [x, y] = point(-24, 7, -14);
    ctx.save();
    ctx.translate(x - 9, y + 3);
    shape(ctx, rounded(-8.5, -8, 17, 17, 5), red);
    shape(ctx, rounded(-5.4, -5, 10.8, 11, 2.6), '#a8dcff', 1);
    shape(ctx, 'M-3.6 3.8L1.4 -3.6H4L-1 4.8Z', '#f4fcff', 0);
    ctx.restore();
}

function farMirror(ctx) {
    const [x, y] = point(24, 8, 6);
    ctx.save();
    ctx.translate(x + 9, y);
    rod(ctx, 'M-9 3L2 1', gun, 1.8, 1.3);
    shape(ctx, rounded(0, -9, 9, 15, 3.4), red);
    ctx.restore();
}

// --- Radar Dish: a radar dish on a corner of the head, a copy each ---------------

const dish = (at, facing) => ctx => {
    ctx.save();
    ctx.translate(...at);
    ctx.scale(facing, 1);
    rod(ctx, 'M0 1V-5', gun, 2, 1.2);
    ctx.translate(2, -9.5);
    ctx.rotate(-0.55);
    shape(ctx, 'M1 -8Q-7 -6 -7 0Q-7 6 1 8Z', '#8b9ab4');
    const bowl = new Path2D();
    bowl.ellipse(1, 0, 3.6, 8, 0, 0, 2 * Math.PI);
    shape(ctx, bowl, '#eef3fa');
    rod(ctx, 'M1 0H9', steel, 1.1, 0.95);
    shape(ctx, circle(9.6, 0, 2.3), '#7dff6a', 1.1);
    ctx.restore();
};

// --- Night Vision: a green eyepiece on a strap round the head --------------------------

function strapRound(ctx, y, color) {
    off(ctx, 'side', HEAD, 0.6, () => rod(ctx, `M.6 ${y}H28.6`, dark(color, 0.3), 2.6, 1));
    off(ctx, 'front', HEAD, 0.6, () => rod(ctx, `M-24.4 ${y}H22.8`, color, 2.6, 1));
}

function greenLens(ctx, x, y, radius) {
    shape(ctx, circle(x, y, radius), '#2f9e5a', 1.2);
    shape(ctx, circle(x + 0.6, y + 0.6, radius * 0.6), '#7dff6a', 0);
    shape(ctx, circle(x - radius * 0.4, y - radius * 0.45, radius * 0.23), '#ffffff', 0);
}

function eyepiece(ctx) {
    const [x, y, black, olive] = [9, 12.5, '#2c3048', '#8aa84f'];
    strapRound(ctx, 4.6, '#4a5470');
    tube(ctx, 'front', HEAD, [x, y], 7.4, 0, 2.4, black);
    tube(ctx, 'front', HEAD, [x, y], 6.6, 2, 7, gun);
    tube(ctx, 'front', HEAD, [x, y], 8, 6, 10, dark(olive, 0.3));
    off(ctx, 'front', HEAD, 10, () => {
        shape(ctx, circle(x, y, 8), olive);
        greenLens(ctx, x, y, 5.8);
    });
}

// --- Spare Spring: the head stands on it ------------------------------------------------

const HEAD_LIFT = 9;

function neckSpring(ctx) {
    const lift = HEAD_LIFT / (FIT * FRAME.world / FRAME.height);
    const [top, bottom, reach, turns] = [HEAD[3] + HEAD[2] - lift + 1, 32, 6.6, 3];
    const step = (bottom - top) / turns;
    for (let i = 0; i < turns; i++) {
        rod(ctx, `M${reach} ${top + step * (i + 0.5)}L${-reach} ${top + step * (i + 1)}`, dark(steel, 0.45), 2.6, 1.2);
    }
    for (let i = 0; i < turns; i++) {
        rod(ctx, `M${-reach} ${top + step * i}L${reach} ${top + step * (i + 0.5)}`, steel, 2.6, 1.2);
    }
    // the socket on the torso that its lower end sits in
    const socket = 'M-9.4 29.4Q0 31 9.4 29.4V33.2Q0 35 -9.4 33.2Z';
    shape(ctx, socket, '#6b7796', 0);
    shape(ctx, 'M3.4 30.2L9.4 29.4V33.2L3.4 34Z', gun, 0);
    shape(ctx, socket, null, 1.4);
}

module.exports = {
    ricochet_kit: [{ slot: 'waist', place: 'on_torso', paint: belt }],
    side_mirrors: [
        { slot: 'behind_head', place: 'behind_head', paint: farMirror },
        { slot: 'temple', place: 'on_head', paint: nearMirror },
    ],
    radar_dish: [
        { slot: 'rear_corner', place: 'on_head', paint: dish(point(-21, -1.5, -9), -1) },
        { slot: 'front_corner', place: 'on_head', paint: dish(point(23, -1.5, 11), 1), from_copy: 2 },
    ],
    night_vision: [{ slot: 'far_eye', place: 'on_head', paint: eyepiece }],
    spare_spring: [{ slot: 'neck', place: 'on_torso', paint: neckSpring, head_lift: HEAD_LIFT }],
};
