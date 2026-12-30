// What bought items look like on the robot. Run from the project root:
// node output/robot_items/draw.cjs
// Writes art/robots/items/ and content/item_looks/, which the items name in `worn`.
const { Path2D } = require('@napi-rs/canvas');
const fs = require('node:fs');
const { ink, FIT, FRAME, HEAD, TORSO, point, onPlane, bodyOutline } = require('../robot_base/shell.cjs');
const { PLACES, layer } = require('../robot_base/layer.cjs');
const { dark, shape, circle, rounded } = require('../robot_looks/paint.cjs');
const red = '#e8443c', yellow = '#ffc83a', steel = '#c3cede', gun = '#4a5470', leather = '#5a3c2c';

// Dark first and a colour over it: a line with an outline of its own.
function rod(ctx, line, color, width, outline) {
    shape(ctx, line, null, width + outline * 2);
    shape(ctx, line, null, width, color);
}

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

// --- Mirror Hull: a car's wing mirrors -------------------------------------------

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

// --- Tracking Chip: a radar dish on a corner of the head, a copy each ---------------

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

// --- Homing Core: a sight screwed into the far eye ------------------------------------

function sight(ctx) {
    const [x, y] = [9, 12.5];
    const tube = (radius, from, to, color) => {
        const ring = (out, size, fill) => onPlane(ctx, 'front', [HEAD[0], HEAD[1] + out, HEAD[2], HEAD[3]],
            () => shape(ctx, circle(x, y, size), fill, 0));
        for (let out = from; out <= to; out += 0.35) ring(out, radius + bodyOutline / 2, ink);
        for (let out = from + 0.6; out < to; out += 0.35) ring(out, radius - bodyOutline / 2, color);
    };
    tube(6.6, 0, 5, gun);
    tube(8, 5, 10, '#6b7796');
    onPlane(ctx, 'front', [HEAD[0], HEAD[1] + 10, HEAD[2], HEAD[3]], () => {
        shape(ctx, circle(x, y, 8), yellow);
        shape(ctx, circle(x, y, 5.9), '#a3121f', 1.1);
        shape(ctx, circle(x, y, 3.4), '#ff4a3d', 0);
        shape(ctx, circle(x, y, 1.5), '#ffe0c8', 0);
        shape(ctx, circle(x - 2.6, y - 2.7, 1.2), '#ffffff', 0);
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

const ITEMS = {
    ricochet_kit: [{ slot: 'waist', place: 'on_torso', paint: belt }],
    mirror_hull: [
        { slot: 'behind_head', place: 'behind_head', paint: farMirror },
        { slot: 'temple', place: 'on_head', paint: nearMirror },
    ],
    tracking_chip: [
        { slot: 'rear_corner', place: 'on_head', paint: dish(point(-21, -1.5, -9), -1) },
        { slot: 'front_corner', place: 'on_head', paint: dish(point(23, -1.5, 11), 1), from_copy: 2 },
    ],
    homing_core: [{ slot: 'far_eye', place: 'on_head', paint: sight }],
    spare_spring: [{ slot: 'neck', place: 'on_torso', paint: neckSpring, head_lift: HEAD_LIFT }],
};

fs.mkdirSync('content/item_looks', { recursive: true });
for (const [item, layers] of Object.entries(ITEMS)) {
    for (const { slot, place, paint, from_copy, head_lift } of layers) {
        const name = `${item}_${slot}`;
        const picture = `art/robots/items/${name}.png`;
        const { offset, height } = layer(picture, paint);
        fs.writeFileSync(`content/item_looks/${name}.tres`, [
            '[gd_resource type="Resource" script_class="AppearanceLayer" format=3]',
            '',
            '[ext_resource type="Script" path="res://core/data/appearance_layer.gd" id="1_layer"]',
            `[ext_resource type="Texture2D" path="res://${picture}" id="2_picture"]`,
            '',
            '[resource]',
            'script = ExtResource("1_layer")',
            'picture = ExtResource("2_picture")',
            `slot = &"${slot}"`,
            `place = ${PLACES.indexOf(place)}`,
            `offset = Vector2(${offset.join(', ')})`,
            `height = ${height.toFixed(1)}`,
            ...(head_lift ? [`head_lift = ${head_lift.toFixed(1)}`] : []),
            ...(from_copy ? [`from_copy = ${from_copy}`] : []),
            '',
        ].join('\n'));
        console.log(name, offset.join(' '), height);
    }
}
