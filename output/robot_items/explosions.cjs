// The items of the explosions build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, point } = require('../robot_base/shell.cjs');
const { dark, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, brass, rod, off, tube, block } = require('./parts.cjs');

// --- Short Fuse: a lit fuse on the front corner ------------------------------------------------

const FUSE_FRAMES = 6;

function fuse(ctx, frame) {
    const [x, y] = point(20, HEAD[3], 11);
    ctx.save();
    ctx.translate(x, y);
    const cord = 'M0 -6C0 -14 9 -11 8 -18C7.4 -22 3 -22 1 -25';
    rod(ctx, cord, '#e8dcc0', 2.8, 1.4);
    ctx.setLineDash([1.4, 2.4]);
    ctx.lineCap = 'butt';
    shape(ctx, cord, null, 2.6, '#b0673c');
    ctx.setLineDash([]);
    ctx.lineCap = 'round';
    shape(ctx, 'M-5.4 .4V-6.6H5.4V.4Q0 2.6 -5.4 .4Z', red);
    shape(ctx, 'M-4.6 -.4V-5.8H-1.8V.6Z', dark(red, 0.3), 0);
    shape(ctx, rounded(-6, -8.6, 12, 3.6, 1.4), gun, 1.4);
    // the spark: long and short rays that change places
    const rays = reach => corners(Array.from({ length: 16 }, (_, i) => {
        const angle = i * Math.PI / 8 + frame * 0.26;
        const out = i % 2 ? 0.42 : 0.8 + 0.28 * Math.sin(i * 2.3 + frame * 2 * Math.PI / FUSE_FRAMES);
        return [1 + Math.cos(angle) * reach * out, -27 + Math.sin(angle) * reach * out];
    }));
    shape(ctx, rays(8.6), '#ff7a2e', 1.4);
    shape(ctx, rays(6.2), '#ffe56b', 0);
    shape(ctx, circle(1, -27, 2), '#ffffff', 0);
    ctx.restore();
}

// --- Direct Hit: an archery target on the forehead ------------------------------------------------

function target(ctx) {
    const [x, y] = [-8, -5.4];
    off(ctx, 'front', HEAD, 0.6, () => shape(ctx, rounded(x - 4, 0, 8, 6.6, 1.4), gun, 1.4));
    tube(ctx, 'front', HEAD, [x, y], 11.4, 1, 4, '#d9b06a');
    off(ctx, 'front', HEAD, 4, () => {
        shape(ctx, circle(x, y, 11.4), '#fff3de');
        for (const [radius, color] of [[9, '#2f8df2'], [6.4, red], [3.6, yellow]]) shape(ctx, circle(x, y, radius), color, 0.8);
    });
    // an arrow in the middle of it
    const [ax, ay] = point(x, HEAD[3] + y, HEAD[1] + 4);
    rod(ctx, `M${ax} ${ay}L${ax + 9} ${ay - 2.4}`, '#a8603a', 1.8, 1.2);
    shape(ctx, `M${ax + 6} ${ay - 1.6}L${ax + 9} ${ay - 6}L${ax + 14} ${ay - 7.4}L${ax + 11.4} ${ay - 3}L${ax + 14.6} ${ay + .6}L${ax + 9.4} ${ay + .2}Z`, '#ffffff', 1.3);
}

// --- Chain Detonator: a plunger box, its handle driven down ----------------------------------------

const PLUNGE_FRAMES = 8;

function plunger(ctx, frame) {
    // Down at once, back up slowly.
    const down = [0, 0.75, 1, 1, 0.7, 0.45, 0.25, 0.1][frame] * 8;
    const wood = '#4f8f4e';
    off(ctx, 'side', HEAD, 4, () => {
        rod(ctx, `M14 12V${-4 + down}`, steel, 2.6, 1.4);
        shape(ctx, rounded(4.6, -7 + down, 18.8, 4.6, 2), '#2f344c', 1.5);
        shape(ctx, `M7 ${-5.6 + down}H20`, null, 1, '#8c98b8');
    });
    block(ctx, 'side', HEAD, rounded(3.4, 9.6, 21.4, 17.6, 1.6), 0, 6.4, wood, dark(wood, 0.4));
    off(ctx, 'side', HEAD, 6.4, () => {
        shape(ctx, rounded(11, 8, 6, 3.6, 1), gun, 1.2);
        shape(ctx, 'M3.4 14.4H24.8M3.4 22.6H24.8', null, 1, dark(wood, 0.5));
        shape(ctx, corners([[14, 13.4], [19.4, 18.4], [14, 23.4], [8.6, 18.4]]), yellow, 1.2);
        shape(ctx, 'M14 15.6V19.2M14 21V21.2', null, 1.7);
        for (const [x, y] of [[5.8, 12], [22.4, 12], [5.8, 25], [22.4, 25]]) shape(ctx, circle(x, y, 0.9), brass, 0);
    });
}

// --- Aftershock: a siren lamp on a mast --------------------------------------------------------------

const SIREN_FRAMES = 8;

function siren(ctx, frame) {
    const [x, y] = point(-5, HEAD[3], -3);
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, 'M-5.4 -.2L-2.4 -5H2.4L5.4 -.2Q0 1.4 -5.4 -.2Z', '#6b7796', 1.4);
    rod(ctx, 'M0 -4V-24', steel, 2.6, 1.4);
    shape(ctx, rounded(-10, -28, 20, 6, 2), gun);
    const dome = 'M-8.4 -28V-36Q-8.4 -45 0 -45Q8.4 -45 8.4 -36V-28Z';
    shape(ctx, dome, '#e02a2e', 0);
    ctx.save();
    ctx.clip(new Path2D(dome));
    // the reflector goes round: across the front, then behind the lamp
    const turn = 2 * Math.PI * frame / SIREN_FRAMES;
    const [at, near] = [Math.sin(turn) * 7.4, Math.cos(turn)];
    if (near > -0.1) {
        const wide = 2.4 + 3.6 * near;
        shape(ctx, `M${at - wide} -27V-46H${at + wide}V-27Z`, '#ff8f5c', 0);
        shape(ctx, `M${at - wide * 0.5} -27V-46H${at + wide * 0.5}V-27Z`, '#fff1b8', 0);
    } else {
        shape(ctx, 'M-3 -28V-37H3V-28Z', dark(red, 0.45), 0);
    }
    shape(ctx, 'M-9 -46H-6V-27H-9Z', dark(red, 0.35), 0);
    ctx.restore();
    shape(ctx, dome);
    ctx.restore();
}

// --- Singularity Core: a black steel ball in turning rings ----------------------------------------------

const GYRO_FRAMES = 12;

function gyroscope(ctx, frame) {
    const [x, y] = [-39, -9];
    // the arm that holds it to the back of the head
    rod(ctx, 'M-20 16H-30Q-39 16 -39 10', gun, 4.4, 1.5);
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, rounded(-5, 17.4, 10, 5, 1.6), '#6b7796', 1.4);
    // Half a turn brings a ring back to where it was.
    const turn = Math.PI * frame / GYRO_FRAMES;
    const ring = (radius, lean, angle) => Array.from({ length: 49 }, (_, i) => {
        const at = 2 * Math.PI * i / 48;
        const [across, up, deep] = [Math.cos(at) * radius * Math.cos(angle), Math.sin(at) * radius, Math.cos(at) * radius * Math.sin(angle)];
        return [across * Math.cos(lean) - up * Math.sin(lean), across * Math.sin(lean) + up * Math.cos(lean), deep];
    });
    const half = (points, front, color, width) => {
        for (const outline of [true, false]) {
            for (let i = 0; i < points.length - 1; i++) {
                const [a, b] = [points[i], points[i + 1]];
                if ((a[2] + b[2] > 0) !== front) continue;
                const line = `M${a[0]} ${a[1]}L${b[0]} ${b[1]}`;
                shape(ctx, line, null, outline ? width + 2.8 : width, outline ? '#151722' : color);
            }
        }
    };
    const rings = [[ring(17.6, 0, turn + 0.5), brass, 2.8], [ring(13.4, 1.1, -turn + 0.9), '#ff6a3c', 2.4]];
    for (const [points, color, width] of rings) half(points, false, dark(color, 0.35), width);
    shape(ctx, circle(0, 0, 8.6), '#2a2f48', 0);
    ctx.save();
    ctx.clip(circle(0, 0, 8.6));
    shape(ctx, circle(4, 4.4, 9.6), '#1a1d30', 0);
    shape(ctx, circle(-3, -3.6, 2.6), '#aab6d6', 0);
    ctx.restore();
    shape(ctx, circle(0, 0, 8.6));
    for (const [points, color, width] of rings.reverse()) half(points, true, color, width);
    for (const side of [-1, 1]) shape(ctx, circle(0, side * 17.6, 2.4), steel, 1.3);
    ctx.restore();
}

module.exports = {
    short_fuse: [{ slot: 'front_corner', place: 'on_head', paint: fuse, frames: FUSE_FRAMES, frames_per_second: 14 }],
    direct_hit: [{ slot: 'forehead', place: 'on_head', paint: target }],
    chain_detonator: [{
        slot: 'side_panel_head', place: 'on_head', paint: plunger,
        // Actor.ATTACK_SHOWN is half a second.
        frames: PLUNGE_FRAMES, frames_per_second: PLUNGE_FRAMES * 2, plays: 'attacking',
    }],
    aftershock: [{ slot: 'above_head', place: 'on_head', paint: siren, frames: SIREN_FRAMES, frames_per_second: 10 }],
    singularity_core: [{ slot: 'behind_head', place: 'behind_head', paint: gyroscope, frames: GYRO_FRAMES, frames_per_second: 12 }],
};
