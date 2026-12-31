// The items of the regeneration build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, brass, rod, off, tube, block, drip } = require('./parts.cjs');
const serum = '#5fd8c8', paste = '#ff8fb0';

// --- Drip Feed: an infusion bottle on a stand, on the rear corner -------------------------------

function infusion(ctx) {
    const [x, y] = point(-20, HEAD[3], -7);
    ctx.save();
    ctx.translate(x, y);
    // the hose goes from the bottle into the head
    rod(ctx, 'M-11 -14V-8Q-11 4 -3 6.4', serum, 1.7, 1.1);
    shape(ctx, 'M-5.4 -.2L-3 -4.6H3L5.4 -.2Q0 1.6 -5.4 -.2Z', '#6b7796', 1.4);
    rod(ctx, 'M0 -4V-41Q0 -45 -4 -45H-11V-42', steel, 2.2, 1.4);
    const bottle = 'M-17.6 -37Q-17.6 -40.4 -14.6 -40.4H-7.4Q-4.4 -40.4 -4.4 -37V-24Q-4.4 -21 -8 -20V-16.6H-14V-20Q-17.6 -21 -17.6 -24Z';
    shape(ctx, bottle, '#e4f8f8', 0);
    ctx.save();
    ctx.clip(new Path2D(bottle));
    shape(ctx, 'M-19 -33.4Q-15 -35 -11 -33.4Q-7 -32 -3 -33.4V-14H-19Z', serum, 0);
    shape(ctx, 'M-19 -33.4H-15V-14H-19Z', dark(serum, 0.3), 0);
    ctx.restore();
    shape(ctx, rounded(-14.6, -31.4, 8.4, 7.2, 1), '#ffffff', 1);
    shape(ctx, drip(-10.4, -30.4, 1.7), serum, 0);
    shape(ctx, bottle);
    shape(ctx, rounded(-14.6, -17.6, 7.2, 4, 1), gun, 1.3);
    ctx.restore();
}

// --- Healing Ointment: a tube in a clip on the back edge of the head --------------------------------------

function pasteTube(ctx) {
    const metal = '#3fb8d8';
    off(ctx, 'side', HEAD, 0.4, () => shape(ctx, rounded(-4, 6.6, 9, 6.4, 1.6), gun, 1.4));
    const [x, y] = point(-24, HEAD[3] + 7, -14);
    ctx.save();
    ctx.translate(x - 8.4, y);
    ctx.rotate(0.12);
    // squeezed flat and rolled at the end, a cap at the other
    const body = 'M-8.4 -16H8.4L6.4 10Q6 13 3.4 13.6H-3.4Q-6 13 -6.4 10Z';
    shape(ctx, drip(0, 19, 2.4), paste, 1.3);
    shape(ctx, 'M-3.4 13.4H3.4V19.6Q0 21 -3.4 19.6Z', '#ffffff', 1.4);
    shape(ctx, body, metal, 0);
    ctx.save();
    ctx.clip(new Path2D(body));
    shape(ctx, 'M-10 -18H-4L-3 15H-10Z', dark(metal, 0.32), 0);
    shape(ctx, 'M-10 -6H10V4H-10Z', '#fff3e4', 1.1);
    shape(ctx, 'M5.6 -15L4.4 -8', null, 1.5, light(metal, 0.6));
    ctx.restore();
    shape(ctx, 'M0 -4.4V2.4M-3.4 -1H3.4', null, 2.4, paste);
    shape(ctx, body);
    shape(ctx, rounded(-9.6, -19.4, 19.2, 5, 1.6), light(metal, 0.3), 1.4);
    ctx.restore();
    // the clip closes over it
    ctx.save();
    ctx.translate(x - 8.4, y + 2.6);
    shape(ctx, rounded(-9.4, 2.4, 21, 4.4, 1.6), '#6b7796', 1.4);
    ctx.restore();
}

// --- Overflow Valve: a red tap wheel on the side of the head, it turns --------------------------------

const VALVE_FRAMES = 6;

function tapWheel(ctx, frame) {
    const [x, y] = [17.4, 15];
    off(ctx, 'side', HEAD, 0.6, () => rod(ctx, `M${x} -1V29`, '#8290b0', 6, 1.4));
    tube(ctx, 'side', HEAD, [x, y], 5, 0, 4, '#6b7796');
    tube(ctx, 'side', HEAD, [x, y], 2, 4, 8, brass);
    const turn = Math.PI / 2 * frame / VALVE_FRAMES;
    const rim = circle(x, y, 8.8);
    for (let out = 7; out <= 9; out += 0.4) off(ctx, 'side', HEAD, out, () => shape(ctx, rim, null, 6.4));
    for (let out = 7.6; out < 9; out += 0.4) off(ctx, 'side', HEAD, out, () => shape(ctx, rim, null, 3.6, dark(red, 0.4)));
    off(ctx, 'side', HEAD, 9, () => {
        for (let i = 0; i < 4; i++) {
            const angle = turn + 0.3 + i * Math.PI / 2;
            rod(ctx, `M${x} ${y}L${x + Math.cos(angle) * 8} ${y + Math.sin(angle) * 8}`, red, 2.6, 1.3);
        }
        shape(ctx, rim, null, 6.4);
        shape(ctx, rim, null, 3.6, red);
        for (let i = 0; i < 4; i++) {
            const angle = turn + 0.3 + i * Math.PI / 2;
            shape(ctx, circle(x + Math.cos(angle) * 8.8, y + Math.sin(angle) * 8.8, 1.2), light(red, 0.6), 0);
        }
        shape(ctx, circle(x, y, 3.4), brass, 1.4);
    });
}

// --- Stim Pump: a glass cylinder with a piston ---------------------------------------------------------

const PUMP_FRAMES = 10;

function pump(ctx, frame) {
    const x = -1;
    const at = 9 + 4 * Math.cos(2 * Math.PI * frame / PUMP_FRAMES);
    block(ctx, 'front', TORSO, rounded(x - 12, 18, 24, 5.4, 1.4), 0, 6, gun, dark(gun, 0.3));
    off(ctx, 'front', TORSO, 1, () => {
        rod(ctx, `M${x + 9} 21H${x + 14}Q${x + 17} 21 ${x + 17} 17V8`, '#e35c8c', 2.2, 1.2);
    });
    off(ctx, 'front', TORSO, 4, () => {
        const glass = rounded(x - 9, 2, 18, 16.6, 2.4);
        shape(ctx, glass, '#d5eef6', 0);
        ctx.save();
        ctx.clip(glass);
        shape(ctx, `M${x - 10} ${at + 1}H${x + 10}V20H${x - 10}Z`, '#ff5f9a', 0);
        shape(ctx, `M${x - 10} ${at + 1}H${x - 5.6}V20H${x - 10}Z`, dark('#ff5f9a', 0.3), 0);
        rod(ctx, `M${x} -4V${at}`, steel, 2.4, 1.1);
        shape(ctx, rounded(x - 9.4, at - 2, 18.8, 4, 1), '#343b55', 1.2);
        shape(ctx, `M${x + 6} 4V16`, null, 1.5, '#ffffff');
        ctx.restore();
        shape(ctx, glass);
        rod(ctx, `M${x} ${at - 13}V.6`, steel, 2.4, 1.3);
        shape(ctx, rounded(x - 10, -1, 20, 4, 1.4), '#6b7796', 1.4);
        shape(ctx, rounded(x - 5, at - 15.4, 10, 3.6, 1.4), yellow, 1.3);
    });
}

// --- Living Battery: a car battery and its two cables -----------------------------------------------------

function battery(ctx) {
    const [shell, lid] = ['#2f3658', '#46b070'];
    // seen as the side of the torso is, standing behind its back
    off(ctx, 'side', TORSO, -8, () => rod(ctx, 'M8 22H-8', gun, 5, 1.5));
    block(ctx, 'side', TORSO, 'M-52 -8H-6V29H-52Z', -22, 0, shell, light(shell, 0.14));
    block(ctx, 'side', TORSO, 'M-54 -15H-4V-6H-54Z', -23, 1, lid, light(lid, 0.3));
    off(ctx, 'side', TORSO, 0, () => {
        shape(ctx, rounded(-46.6, 1, 35, 18, 2), '#ffcf33', 1.4);
        shape(ctx, 'M-24 2.6L-34.4 11.4H-28.6L-32.4 18L-20.6 8.8H-26.6Z', '#1b2040', 0);
        shape(ctx, 'M-43.6 10H-38M-40.8 7.2V12.8M-19.4 10H-14', null, 1.7, '#d8342f');
        for (const x of [-44, -29, -14]) shape(ctx, `M${x} 23V28.6`, null, 1.3, dark(shell, 0.5));
    });
    // the posts, with a clamp and a cable each
    for (const [x, color, over] of [[-46, '#e8342f', -18], [-27, '#4a5478', -13]]) {
        const [px, py] = point(-TORSO[0] + 9, TORSO[3] - 15, -TORSO[1] + x);
        shape(ctx, rounded(px - 3.6, py - 5.4, 7.2, 6.6, 1.4), steel, 1.4);
        const end = x < -40 ? [-12, 44] : [-13, 36];
        rod(ctx, `M${px} ${py - 6}Q${px + 1} ${py + over} ${px + 9} ${py + over}Q${px + (x < -40 ? 26 : 13)} ${py + over} ${end.join(' ')}`, color, 3.2, 1.5);
        shape(ctx, rounded(px - 5, py - 9, 10, 5.4, 1.6), color, 1.5);
    }
}

module.exports = {
    drip_feed: [{ slot: 'rear_corner', place: 'on_head', paint: infusion }],
    healing_ointment: [{ slot: 'back_of_head', place: 'on_head', paint: pasteTube }],
    overflow_valve: [{ slot: 'temple', place: 'on_head', paint: tapWheel, frames: VALVE_FRAMES, frames_per_second: 6 }],
    stim_pump: [{ slot: 'core', place: 'on_torso', paint: pump, frames: PUMP_FRAMES, frames_per_second: 10 }],
    living_battery: [{ slot: 'back', place: 'behind', paint: battery }],
};
