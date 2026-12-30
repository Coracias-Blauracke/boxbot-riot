// The items of the bleed build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, steel, gun, brass, rod, off, tube, block, drip } = require('./parts.cjs');
const blood = '#d81e34';

// --- Sharp Blade: a circular saw blade on a hub, on the side of the head ------------------------

function sawBlade(ctx) {
    const [x, y, teeth] = [13.6, 13.8, 14];
    const blade = corners(Array.from({ length: teeth }, (_, i) => {
        const at = (radius, turn) => {
            const angle = (i + turn) * 2 * Math.PI / teeth;
            return [x + Math.cos(angle) * radius, y + Math.sin(angle) * radius];
        };
        return [at(12, 0), at(15.6, 0.12), at(12.6, 0.8)];
    }).flat());
    tube(ctx, 'side', HEAD, [x, y], 4.4, 0, 4, gun);
    block(ctx, 'side', HEAD, blade, 3.6, 5.4, '#dbe4f0', dark(steel, 0.3));
    off(ctx, 'side', HEAD, 5.4, () => {
        ctx.save();
        ctx.clip(circle(x, y, 12));
        shape(ctx, `M${x - 14} ${y + 2}L${x + 14} ${y - 6}V${y + 14}H${x - 14}Z`, '#b4c0d4', 0);
        ctx.restore();
        for (let i = 0; i < 4; i++) {
            const angle = i * Math.PI / 2 + 0.5;
            shape(ctx, circle(x + Math.cos(angle) * 8, y + Math.sin(angle) * 8, 1.4), '#56617f', 0);
        }
    });
    tube(ctx, 'side', HEAD, [x, y], 4.6, 5.4, 8, red);
    off(ctx, 'side', HEAD, 8, () => {
        shape(ctx, circle(x, y, 4.6), red, 1.4);
        shape(ctx, circle(x, y, 1.9), brass, 1);
    });
}

// --- Pacemaker: a heart monitor on the chest, its line runs ------------------------------------------

const PULSE_FRAMES = 10;

function heartMonitor(ctx, frame) {
    const [left, top, wide, tall] = [-6.4, 0.6, 23.4, 16.4];
    const casing = '#f0dfb4';
    block(ctx, 'front', TORSO, rounded(left, top, wide, tall, 2.4), 0, 5.4, casing, dark(casing, 0.4));
    off(ctx, 'front', TORSO, 5.4, () => {
        const screen = rounded(left + 2, top + 2, 15.4, 12.4, 1.4);
        shape(ctx, screen, '#12303a', 0);
        ctx.save();
        ctx.clip(screen);
        // one beat is as wide as the screen, so the line meets itself
        const beat = [[0, 0], [3.4, 0], [5, -2], [6.6, 0], [7.6, 1.6], [9.4, -5], [11.2, 4.6], [12.4, 0], [15.4, 0]];
        const from = left + 2 - 15.4 * frame / PULSE_FRAMES;
        const middle = top + 8.8;
        const line = 'M' + [0, 15.4].flatMap(more => beat.map(([x, y]) => `${(from + more + x).toFixed(2)} ${middle + y}`)).join('L');
        shape(ctx, line, null, 1.9, '#5dff7a');
        ctx.restore();
        shape(ctx, screen, null, 1.3);
        shape(ctx, circle(left + 20.4, top + 4.6, 1.7), red, 1);
        for (const y of [9, 12.6]) shape(ctx, `M${left + 19.2} ${top + y}H${left + 21.6}`, null, 1.5);
    });
}

// --- Arterial Spray: a red shower head on a bent pipe -----------------------------------------------------

function shower(ctx) {
    rod(ctx, 'M10 6V-20Q10 -31 21 -31H24Q31 -31 32 -25', steel, 3.6, 1.5);
    shape(ctx, 'M8.8 -6V-20Q9 -29 17 -31.4', null, 1.2, '#ffffff');
    shape(ctx, rounded(6.4, -9.4, 7.2, 5, 1.2), gun, 1.4);
    ctx.save();
    ctx.translate(32.4, -24);
    ctx.rotate(-0.3);
    for (const [x, y] of [[-6, 8.4], [0, 10], [6, 8.4]]) shape(ctx, drip(x, y, 2.1), blood, 1.2);
    const rose = 'M-3.4 -3H3.4L4.4 1L10.6 6.4V9.4H-10.6V6.4L-4.4 1Z';
    shape(ctx, rose, red, 0);
    shape(ctx, 'M-3.4 -3H-1L-2 1L-6 7.4V9.4H-10.6V6.4L-4.4 1Z', dark(red, 0.3), 0);
    shape(ctx, 'M3 1.6L7.4 6', null, 1.4, light(red, 0.6));
    shape(ctx, rose);
    shape(ctx, rounded(-11.4, 7, 22.8, 3.6, 1.6), light(steel, 0.3), 1.4);
    ctx.restore();
}

// --- Feeding Frenzy: a steel trap for a jaw, it snaps at every attack ------------------------------------------

const TRAP_FRAMES = 8;

function trapJaw(ctx, frame) {
    // Shut in the middle of the round, and back open slowly.
    const open = [1, 0.7, 0, 0, 0.25, 0.5, 0.75, 0.92][frame];
    const [y, wide] = [22.4, 17];
    const jaw = (reach, way) => {
        const spot = (t, inner) => {
            const angle = Math.PI * t;
            return [-Math.cos(angle) * (wide - inner), y + way * Math.sin(angle) * (reach - inner * 0.8)];
        };
        const count = 5;
        const back = [];
        for (let i = 0; i < count; i++) {
            const [from, to] = [0.12 + 0.76 * i / count, 0.12 + 0.76 * (i + 1) / count];
            const [x, base] = spot((from + to) / 2, 4);
            back.push(spot(from, 4), [x, base - way * 6.4], spot(to, 4));
        }
        const front = Array.from({ length: 13 }, (_, i) => spot(i / 12, 0));
        return corners([...front, ...back.reverse()].map(at => at.map(v => +v.toFixed(2))));
    };
    const lower = jaw(7.6 + 4.6 * open, 1);
    const upper = jaw(7.6 + 1.4 * open, -1);
    off(ctx, 'front', HEAD, 0.4, () => {
        const mouth = new Path2D();
        mouth.ellipse(0, y + open * 1.4, wide - 2, 5 + 4 * open, 0, 0, 2 * Math.PI);
        shape(ctx, mouth, '#8a1230', 1.2);
    });
    block(ctx, 'front', HEAD, upper, 0.8, 3.2, '#b9c5d9', dark(steel, 0.45));
    block(ctx, 'front', HEAD, lower, 1.8, 4.4, '#dbe4f0', dark(steel, 0.45));
    for (const x of [-wide, wide]) {
        tube(ctx, 'front', HEAD, [x, y], 3.8, 0, 5.6, gun);
        off(ctx, 'front', HEAD, 5.6, () => {
            shape(ctx, circle(x, y, 3.8), '#6b7796', 1.4);
            shape(ctx, circle(x, y, 1.4), brass, 0.9);
        });
    }
}

// --- Open Veins: two bags of blood on a frame ----------------------------------------------------------------------

function bloodBags(ctx) {
    // the frame is clamped to the back
    for (const y of [40, 50]) rod(ctx, `M-14 ${y}H-36`, gun, 3.6, 1.5);
    const bags = [[-49, -23], [-29, -26]];
    // a tube from each bag goes into the back
    rod(ctx, 'M-49 6V20Q-49 33 -36 33H-14', blood, 2, 1.2);
    rod(ctx, 'M-29 2V16Q-29 26 -20 26H-14', blood, 2, 1.2);
    rod(ctx, 'M-38 54V-33', steel, 3.4, 1.5);
    shape(ctx, 'M-39 52V-32', null, 1.1, '#ffffff');
    rod(ctx, 'M-52 -31Q-38 -35.4 -24 -35.4', steel, 3, 1.5);
    shape(ctx, circle(-38, -34, 3), brass, 1.4);
    for (const y of [40, 50]) shape(ctx, rounded(-42, y - 3.4, 8, 6.8, 1.8), gun, 1.4);
    for (const [i, [x, y]] of bags.entries()) {
        rod(ctx, `M${x} ${y + 2}V${y - 9 + i * 1}`, steel, 1.6, 1.1);
        const bag = `M${x - 8.4} ${y + 3}Q${x - 8.4} ${y} ${x - 5.4} ${y}H${x + 5.4}Q${x + 8.4} ${y} ${x + 8.4} ${y + 3}V${y + 21}Q${x + 8.4} ${y + 25} ${x + 3} ${y + 26.4}`
            + `L${x + 1.8} ${y + 29.6}H${x - 1.8}L${x - 3} ${y + 26.4}Q${x - 8.4} ${y + 25} ${x - 8.4} ${y + 21}Z`;
        shape(ctx, bag, '#ffd9d2', 0);
        ctx.save();
        ctx.clip(new Path2D(bag));
        shape(ctx, `M${x - 10} ${y + 6}Q${x - 4} ${y + 4} ${x} ${y + 6}Q${x + 4} ${y + 8} ${x + 10} ${y + 6}V${y + 32}H${x - 10}Z`, blood, 0);
        shape(ctx, `M${x - 10} ${y + 6}H${x - 5}V${y + 32}H${x - 10}Z`, dark(blood, 0.32), 0);
        ctx.restore();
        shape(ctx, rounded(x - 4.6, y + 9.4, 9.8, 10.6, 1.2), '#fff3e4', 1);
        shape(ctx, drip(x + 0.3, y + 11, 2.4), blood, 0);
        shape(ctx, `M${x + 6.4} ${y + 9}V${y + 18}`, null, 1.3, light(blood, 0.6));
        shape(ctx, bag);
        shape(ctx, circle(x, y + 2.8, 1.1), ink, 0);
    }
}

module.exports = {
    sharp_blade: [{ slot: 'temple', place: 'on_head', paint: sawBlade }],
    pacemaker: [{ slot: 'chest_plate', place: 'on_torso', paint: heartMonitor, frames: PULSE_FRAMES, frames_per_second: 12 }],
    arterial_spray: [{ slot: 'behind_head', place: 'behind_head', paint: shower }],
    feeding_frenzy: [{
        slot: 'lower_face', place: 'on_head', paint: trapJaw,
        // Actor.ATTACK_SHOWN is half a second.
        frames: TRAP_FRAMES, frames_per_second: TRAP_FRAMES * 2, plays: 'attacking',
    }],
    open_veins: [{ slot: 'back', place: 'behind', paint: bloodBags }],
};
