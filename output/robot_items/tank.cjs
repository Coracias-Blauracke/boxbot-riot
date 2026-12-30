// The items of the tank build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle } = require('../robot_looks/paint.cjs');
const { steel, gun, rod, off, block } = require('./parts.cjs');
const rust = '#c4683a', concrete = '#b4b2ab';

// --- Tin Bucket: upside down on the head -------------------------------------------------------

function bucket(ctx) {
    const tin = '#a9b8cc';
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(-0.05);
    const wall = 'M-29 .6L-20.6 -26Q0 -29.6 20.6 -26L29 .6Q0 7.4 -29 .6Z';
    shape(ctx, wall, tin, 0);
    ctx.save();
    ctx.clip(new Path2D(wall));
    shape(ctx, 'M-32 6L-22 -30H-12L-17 8Z', dark(tin, 0.34), 0);
    shape(ctx, 'M9 6L6 -30H11L16 6Z', light(tin, 0.6), 0);
    for (const at of [-20, -8]) shape(ctx, `M-32 ${at}Q0 ${at + 6} 32 ${at}`, null, 1.3, dark(tin, 0.45));
    ctx.restore();
    shape(ctx, wall);
    // its bottom, which is its top now
    shape(ctx, 'M-20.6 -26Q0 -29.6 20.6 -26Q20.4 -23 0 -22.4Q-20.4 -23 -20.6 -26Z', light(tin, 0.35), 1.4);
    rod(ctx, 'M-29 .6Q0 7.4 29 .6', light(tin, 0.3), 3, 1.4);
    // the handle hangs over the back edge and round to the other ear
    for (const [ex, ey] of [[-26, -7], [26, -7]]) shape(ctx, circle(ex, ey, 2.6), gun, 1.3);
    rod(ctx, 'M-26 -7Q-37 -3 -36 5Q-35.4 11 -30 12', steel, 1.7, 1.2);
    rod(ctx, 'M-31.4 11.8L-26.4 12.6', '#c0713c', 3.2, 1.2);
    ctx.restore();
}

// --- Scrap Shrapnel: shin guards of bolted sheet metal -------------------------------------------

function shinGuard(ctx) {
    const plate = 'M-8.6 -14.6L2.6 -15.8L5.4 -9L4.4 -1.6L-8.8 -.4L-10 -8Z';
    shape(ctx, plate, rust, 0);
    ctx.save();
    ctx.clip(new Path2D(plate));
    shape(ctx, 'M-12 -17H-5.4L-6.6 2H-12Z', dark(rust, 0.32), 0);
    shape(ctx, 'M-3.4 -17L8 -18V-6.4L-2 -5.6Z', '#8d9ab4', 1.2);
    ctx.restore();
    shape(ctx, plate, null, 1.5);
    for (const [x, y] of [[-6.6, -12], [-6.8, -3.2], [2.2, -3.6], [-0.4, -13], [2.8, -8.6]]) shape(ctx, circle(x, y, 1), '#e6eef8', 0.8);
}

// --- Thorn Matrix: a plate with long steel spikes ------------------------------------------------------

function thorns(ctx) {
    const plate = '#b8433c';
    block(ctx, 'front', TORSO, 'M-13.6 .8H13.6L15.6 3V15L12.6 18.4H-12.6L-15.6 15V3Z', 0, 3.4, plate, dark(plate, 0.4));
    off(ctx, 'front', TORSO, 3.4, () => {
        shape(ctx, 'M-13 3.2H13', null, 1.1, light(plate, 0.4));
        for (const [x, y] of [[-13, 15.4], [13, 15.4]]) shape(ctx, circle(x, y, 1.1), steel, 0);
    });
    const spike = (x, y, long) => {
        const wide = 4.2;
        const foot = (dx, dy) => point(x + dx, TORSO[3] + y + dy, TORSO[1] + 3.4);
        const tip = point(x, TORSO[3] + y, TORSO[1] + 3.4 + long);
        off(ctx, 'front', TORSO, 3.4, () => shape(ctx, circle(x, y, wide + 0.9), gun, 1.3));
        const [top, bottom, back] = [foot(0, -wide), foot(0, wide), foot(-wide, 0)];
        const body = `M${top.join(' ')}L${tip.join(' ')}L${bottom.join(' ')}Q${back[0] - 0.6} ${back[1]} ${top.join(' ')}Z`;
        shape(ctx, body, '#e3ebf6', 0);
        shape(ctx, `M${back.join(' ')}L${tip.join(' ')}L${bottom.join(' ')}Z`, '#8e9cb8', 0);
        shape(ctx, body, null, 1.5);
    };
    // the nearest one last
    for (const [x, y, long] of [[10, 5, 11], [2.6, 13.4, 15], [-1.4, 5, 15], [-10, 11.4, 17]]) spike(x, y, long);
}

// --- Juggernaut Frame: a roll cage that stands on the back --------------------------------------------------

function rollCage(ctx) {
    const [tube, pad] = ['#ff9a2e', '#2f344c'];
    // A hoop across the back; the second stands farther behind and lower.
    const spot = (x, y, z) => point(x, y, z);
    const hoop = (z, wide, top, color) => {
        const [a, b, c, d] = [spot(-8, 50, z), spot(-wide, 30, z), spot(-wide, top, z), spot(-wide + 9, top - 9, z)];
        const [e, f, g, h] = [spot(wide - 9, top - 9, z), spot(wide, top, z), spot(wide, 30, z), spot(8, 50, z)];
        const [p, q] = [spot(-wide, top - 9, z), spot(wide, top - 9, z)];
        rod(ctx, `M${a.join(' ')}L${b.join(' ')}L${c.join(' ')}Q${p.join(' ')} ${d.join(' ')}L${e.join(' ')}Q${q.join(' ')} ${f.join(' ')}L${g.join(' ')}L${h.join(' ')}`,
            color, 4, 1.5);
    };
    const [near, far] = [-15, -34];
    hoop(far, 35, -7, dark(tube, 0.32));
    for (const [x, y] of [[-35, 2], [-35, 30], [-22, -18], [22, -18]]) {
        const lower = y < 0 ? 8 : 0;
        rod(ctx, `M${spot(x, y + lower * 0.3, far).join(' ')}L${spot(x, y - (y < 0 ? 7 : 6), near).join(' ')}`, dark(tube, 0.16), 3.2, 1.4);
    }
    hoop(near, 36, -16, tube);
    // foam where the head would strike it
    const [l, r] = [spot(-19, -25, near), spot(19, -25, near)];
    rod(ctx, `M${l.join(' ')}L${r.join(' ')}`, pad, 6.4, 1.4);
    for (const x of [-12, 0, 12]) shape(ctx, `M${spot(x, -28.4, near).join(' ')}V${spot(x, -21.6, near)[1]}`, null, 1.6, '#ffcf33');
}

// --- Immovable: blocks of concrete instead of shoes --------------------------------------------------------------

function concreteBlock(ctx) {
    const [left, corner, right, top, tall, tilt] = [-11, -2.6, 11, -6, 14.4, 1.4];
    const lid = corners([[left, top], [right - 8.2, top - tilt - 1.6], [right, top - 0.8], [corner, top + tilt]]);
    const side = corners([[left, top], [corner, top + tilt], [corner, top + tilt + tall], [left, top + tall - 1]]);
    // a chip is gone from the front corner
    const front = corners([[corner, top + tilt], [right, top - 0.8], [right, top + tall - 4.6], [right - 3, top + tall - 2.6], [right - 3.6, top + tall - 0.2], [corner, top + tilt + tall]]);
    shape(ctx, side, dark(concrete, 0.34), 1.5);
    shape(ctx, front, concrete, 1.5);
    shape(ctx, lid, light(concrete, 0.45), 1.5);
    // the leg was cast into it
    shape(ctx, 'M-4.4 -5.4V-10H4V-6Q0 -3.6 -4.4 -5.4Z', gun, 1.4);
    for (const [x, y, size] of [[1.6, 0.6, 1], [7.6, -1.6, 0.8], [5, 5.4, 1.1], [-9, 1.6, 0.9], [-6.6, 6, 0.8]]) shape(ctx, circle(x, y, size), dark(concrete, 0.5), 0);
    shape(ctx, 'M8 -5.4L6.4 -1.6L8.4 1.2', null, 1);
}

module.exports = {
    tin_bucket: [{ slot: 'crown', place: 'on_head', paint: bucket }],
    scrap_shrapnel: [{ slot: 'leg_links', place: 'on_foot', paint: shinGuard }],
    thorn_matrix: [{ slot: 'chest_plate', place: 'on_torso', paint: thorns }],
    juggernaut_frame: [{ slot: 'behind_head', place: 'behind', paint: rollCage }],
    immovable: [{ slot: 'feet', place: 'on_foot', paint: concreteBlock }],
};
