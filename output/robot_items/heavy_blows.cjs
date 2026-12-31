// The items of the heavy blows build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, leather, brass, rod, off, tube, block, seated, solid } = require('./parts.cjs');

// --- Whetstone: a grindstone with a crank, on the side of the torso ----------------------------

function grindstone(ctx) {
    const [at, stone] = [[15, 14.4], '#c9a77c'];
    tube(ctx, 'side', TORSO, at, 2.6, 0, 3, gun);
    tube(ctx, 'side', TORSO, at, 8.8, 2, 7, dark(stone, 0.35));
    off(ctx, 'side', TORSO, 7, () => {
        shape(ctx, circle(...at, 8.8), stone);
        shape(ctx, circle(...at, 6), null, 1, dark(stone, 0.3));
        shape(ctx, circle(...at, 3), gun, 1.2);
    });
    off(ctx, 'side', TORSO, 8.4, () => rod(ctx, `M${at.join(' ')}L6 7`, steel, 2.2, 1.2));
    tube(ctx, 'side', TORSO, [6, 7], 1.7, 8.4, 14, red);
    off(ctx, 'side', TORSO, 14, () => shape(ctx, circle(6, 7, 1.7), light(red, 0.25), 1.2));
}

// --- Dumbbell: strapped to a pad on the shoulder, a blow rocks it ------------------------------

const ROCK_FRAMES = 10;

function dumbbell(ctx, frame) {
    const [x, y] = point(-TORSO[0] - 6, TORSO[3], -TORSO[1] + 6);
    block(ctx, 'side', TORSO, 'M-2 -1.4H15V4Q15 7.4 12 7.4H1Q-2 7.4 -2 4Z', 0, 9, leather, dark(leather, 0.3));
    const rock = Math.sin(2 * Math.PI * frame / ROCK_FRAMES);
    seated(ctx, [x - 4, y - 5], -0.24 - 0.2 * rock, () => {
        rod(ctx, 'M-19.6 0H19.6', steel, 4, 1.5);
        shape(ctx, 'M-8 -1H8', null, 1.3, '#ffffff');
        const disc = (at, wide, tall, color) => {
            const plate = rounded(at - wide / 2, -tall, wide, tall * 2, 1.8);
            solid(ctx, plate, color, () => {
                shape(ctx, `M${at - wide} ${-tall - 1}H${at + wide}V${-tall * 0.5}H${at - wide}Z`, light(color, 0.4), 0);
                shape(ctx, `M${at - wide} ${tall * 0.45}H${at + wide}V${tall + 1}H${at - wide}Z`, dark(color, 0.34), 0);
            });
        };
        for (const side of [-1, 1]) {
            disc(side * 15.4, 4.4, 7, yellow);
            disc(side * 10.6, 5.4, 10.6, red);
        }
    });
    // over the handle and down to the pad
    seated(ctx, [x - 4, y - 5], -0.12, () => {
        const strap = 'M-3.4 -3.6Q0 -5.4 3.4 -3.6V9H-3.4Z';
        solid(ctx, strap, '#e8842c', () => shape(ctx, 'M-5 -6H-1.4V10H-5Z', dark('#e8842c', 0.3), 0), 1.4);
        shape(ctx, rounded(-2.4, 3, 4.8, 4, 0.8), brass, 1.1);
    });
}

// --- Domino: a tile hung on the head like an ear ---------------------------------------------------

function domino(ctx) {
    const [tile, pip] = ['#30364e', '#fff4d6'];
    const x = 14.5;
    tube(ctx, 'side', HEAD, [x, 3], 2.6, 0, 6.5, steel);
    block(ctx, 'side', HEAD, rounded(x - 8.6, 3, 17.2, 27, 2.6), 1, 5.5, tile, light(tile, 0.3));
    off(ctx, 'side', HEAD, 5.5, () => {
        shape(ctx, `M${x - 6.4} 16.5H${x + 6.4}`, null, 1.5, pip);
        for (const [dx, y] of [[-4.4, 6.8], [0, 10.2], [4.4, 13.6], [4.2, 20.4], [-4.2, 26]]) {
            shape(ctx, circle(x + dx, y, 2.3), pip, 0);
        }
    });
    off(ctx, 'side', HEAD, 6.5, () => shape(ctx, circle(x, 3, 2.6), steel, 1.2));
}

// --- Follow-Through: a chainring and a crank at each ankle -------------------------------------------

const CRANK_FRAMES = 12;

function crank(ctx, frame) {
    const turn = 2 * Math.PI * frame / CRANK_FRAMES;
    ctx.save();
    ctx.translate(-1.5, -4.5);
    const teeth = 12;
    const ring = Array.from({ length: teeth * 4 }, (_, i) => {
        const reach = i % 4 < 2 ? 7.6 : 6.1;
        const angle = turn + (i + 0.5) * 2 * Math.PI / (teeth * 4);
        return [Math.cos(angle) * reach, Math.sin(angle) * reach];
    });
    shape(ctx, corners(ring), brass, 1.3);
    for (let i = 0; i < 4; i++) {
        const angle = turn + Math.PI / 4 + i * Math.PI / 2;
        shape(ctx, circle(Math.cos(angle) * 3.7, Math.sin(angle) * 3.7, 1.25), '#2c3145', 0);
    }
    const [x, y] = [Math.cos(turn) * 8.4, Math.sin(turn) * 8.4];
    rod(ctx, `M0 0L${x} ${y}`, steel, 2.2, 1.1);
    shape(ctx, circle(0, 0, 1.9), steel, 1.1);
    shape(ctx, rounded(x - 3, y - 1.5, 6, 3, 1), red, 1.1);
    ctx.restore();
}

// --- Dead Weight: an anvil in a harness ------------------------------------------------------------------

function anvil(ctx) {
    const iron = '#56617f';
    // seen as the side of the torso is, standing behind its back
    const outline = 'M4 -13V-2Q-6 0 -8 8Q-7 17 4 19V29H-33V20Q-23 17 -22 8Q-23 0 -32 -2Q-46 -3 -52 -13Z';
    block(ctx, 'side', TORSO, outline, -20, 0, iron, light(iron, 0.4));
    off(ctx, 'side', TORSO, 0, () => {
        ctx.save();
        ctx.clip(new Path2D(outline));
        shape(ctx, 'M-54 -14H5V-9.4H-54Z', light(iron, 0.5), 0);
        shape(ctx, 'M5 25H-34V30H5Z', dark(iron, 0.35), 0);
        shape(ctx, 'M-33 -2Q-23 0 -22 8Q-23 17 -33 20H-27Q-17 16 -17 8Q-17 1 -26 -3Z', dark(iron, 0.35), 0);
        // the harness goes round the waist of the anvil and on round the robot
        shape(ctx, 'M-30 5H5V12H-30Z', '#e8842c', 1.4);
        ctx.restore();
        shape(ctx, outline);
        shape(ctx, rounded(-19.4, 3.4, 9, 10.2, 1.6), brass, 1.3);
        shape(ctx, rounded(-17, 6, 4.2, 5, 0.8), '#e8842c', 1);
    });
}

module.exports = {
    whetstone: [{ slot: 'side_panel_torso', place: 'on_torso', paint: grindstone }],
    dumbbell: [{
        slot: 'shoulder_top', place: 'in_front', paint: dumbbell,
        // Actor.ATTACK_SHOWN is half a second.
        frames: ROCK_FRAMES, frames_per_second: ROCK_FRAMES * 2, plays: 'attacking',
    }],
    domino: [{ slot: 'temple', place: 'on_head', paint: domino }],
    follow_through: [{
        slot: 'leg_links', place: 'on_foot', paint: crank,
        frames: CRANK_FRAMES, frames_per_second: 16, plays: 'walking',
    }],
    dead_weight: [{ slot: 'back', place: 'behind', paint: anvil }],
};
