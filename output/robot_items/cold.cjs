// The items of the cold build.
const { Path2D } = require('@napi-rs/canvas');
const { K, SLOPE, HEAD, TORSO, shell } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { steel, gun, rod, off, block } = require('./parts.cjs');
const ice = '#a6e4fb', water = '#4ab4ff';

const icicle = (x, y, wide, long) => `M${x - wide} ${y}H${x + wide}L${x + wide * 0.2} ${y + long}Q${x} ${y + long + 0.8} ${x - wide * 0.2} ${y + long}Z`;

// --- Damp Rag: a wet towel round the neck ------------------------------------------------------

function towel(ctx) {
    const cloth = '#ff9c8a';
    const drop = (x, y) => shape(ctx, `M${x} ${y}Q${x + 3.2} ${y + 4} ${x + 2.4} ${y + 6}A2.5 2.5 0 0 1 ${x - 2.4} ${y + 6}Q${x - 3.2} ${y + 4} ${x} ${y}Z`, water, 1.1);
    off(ctx, 'side', TORSO, 1.6, () => {
        shape(ctx, 'M-1 -2.4H27V5.4Q13 8 -1 5.4Z', dark(cloth, 0.3), 1.4);
        shape(ctx, 'M-.4 2.4Q13 5 26.4 2.4', null, 1.4, dark('#fff3e4', 0.25));
        drop(11, 6.4);
    });
    off(ctx, 'front', TORSO, 1.6, () => {
        const end = (x, long) => {
            drop(x + 2.6, long - 0.6);
            drop(x + 7.4, long - 0.6);
            shape(ctx, `M${x} 0H${x + 10}V${long}H${x}Z`, cloth, 1.4);
            for (const y of [long - 6.4, long - 3]) shape(ctx, `M${x + 0.8} ${y}H${x + 9.2}`, null, 1.5, '#fff3e4');
        };
        end(5.6, 12.6);
        end(-9, 16);
        shape(ctx, 'M-19 -2.4H19V3.6Q0 8.4 -19 5.4Z', cloth, 1.4);
        shape(ctx, 'M-18.4 2.4Q0 5 18.4 .8', null, 1.4, '#fff3e4');
    });
}

// --- Frost Vent: a car's air vent, its slats swing ------------------------------------------------

const VENT_FRAMES = 10;

function airVent(ctx, frame) {
    const [x, y, shut] = [14, 17.4, 0.5 + 0.5 * Math.cos(2 * Math.PI * frame / VENT_FRAMES)];
    block(ctx, 'side', HEAD, rounded(x - 11.6, y - 9, 23.2, 18, 4), 0, 4, '#59668a', dark(gun, 0.3));
    off(ctx, 'side', HEAD, 4, () => {
        const opening = rounded(x - 8.8, y - 6.4, 17.6, 12.8, 2.2);
        shape(ctx, opening, '#1d3f78', 0);
        ctx.save();
        ctx.clip(opening);
        for (let i = 0; i < 4; i++) {
            const top = y - 6 + i * 3.4;
            const tall = 1.3 + 1.6 * shut;
            shape(ctx, `M${x - 9.6} ${top}H${x + 9.6}V${top + tall}H${x - 9.6}Z`, ice, 0.9);
            shape(ctx, `M${x - 9} ${top + 0.7}H${x + 9}`, null, 0.8, '#ffffff');
        }
        // the lever the slats hang on
        const lever = y - 1.6 + 2.6 * shut;
        shape(ctx, rounded(x - 1.7, lever - 2.6, 3.4, 5.2, 1.2), '#ff8a3c', 1.1);
        ctx.restore();
        shape(ctx, opening, null, 1.5);
        for (const side of [-1, 1]) shape(ctx, circle(x + side * 10.2, y, 0.8), steel, 0);
    });
}

// --- Black Ice: mirrored ski goggles ---------------------------------------------------------------

function skiGoggles(ctx) {
    const [frame, strap] = ['#343a58', '#ff8a3c'];
    off(ctx, 'side', HEAD, 0.8, () => {
        shape(ctx, 'M-.6 .6H29V6.6H-.6Z', dark(strap, 0.25), 1.3);
        shape(ctx, 'M0 3.6H28.6', null, 1.4, dark('#fff3e4', 0.2));
    });
    const outline = 'M-21.6 9Q-21.6 3 -15 3H15Q21.6 3 21.6 9V14.4Q21.6 20.6 15.4 20.6H8.4Q5.4 20.6 3.6 17.8Q0 14.4 -3.6 17.8Q-5.4 20.6 -8.4 20.6H-15.4Q-21.6 20.6 -21.6 14.4Z';
    const lens = 'M-18.8 9.2Q-18.8 5.8 -15 5.8H15Q18.8 5.8 18.8 9.2V14Q18.8 17.8 15 17.8H9.4Q7 17.8 5.6 15.4Q0 9.8 -5.6 15.4Q-7 17.8 -9.4 17.8H-15Q-18.8 17.8 -18.8 14Z';
    block(ctx, 'front', HEAD, outline, 0, 5.4, frame, dark(frame, 0.3));
    off(ctx, 'front', HEAD, 5.4, () => {
        shape(ctx, lens, '#3a49c8', 0);
        ctx.save();
        ctx.clip(new Path2D(lens));
        // snow and sky in the mirror
        shape(ctx, 'M-20 4H20V9.6L12 7.4L4 11L-6 7.6L-14 11.6L-20 9Z', '#7fd6ff', 0);
        shape(ctx, 'M-20 15.6L-10 13.4L8 16L20 12.6V20H-20Z', '#7a35b8', 0);
        shape(ctx, 'M-13.6 19L-6.4 4H-2.4L-9.6 19ZM-7.6 19L-.4 4H1L-6.2 19Z', '#ecfbff', 0);
        ctx.restore();
        shape(ctx, lens, null, 1.3);
    });
}

// --- Frost Core: a block of ice over the whole lid ----------------------------------------------------

function iceBlock(ctx) {
    const [front, side] = [ice, '#62b6ea'];
    for (const [plane, color, long] of [
        ['side', side, [[4, 2.6, 5], [11, 3, 8], [19.6, 2.8, 5]]],
        ['front', front, [[-19, 2.6, 6.4], [-7, 2.2, 4], [15, 2.4, 4.6], [21, 2.8, 9]]],
    ]) {
        off(ctx, plane, HEAD, 1.4, () => long.forEach(([x, wide, tall]) => shape(ctx, icicle(x, -1, wide, tall), light(color, 0.2), 1.3)));
    }
    const box = [25.4, 15.4, 17.4, HEAD[3] - 16];
    ctx.lineJoin = 'round';
    shell(ctx, ...box, {
        top: '#f1fdff', side, front,
        sidePaint: () => {
            shape(ctx, 'M3 -2L12 -2L0 11V5Z', light(side, 0.45), 0);
            shape(ctx, 'M31 5L24 10L26 14L21 18', null, 1, light(side, 0.6));
        },
        frontPaint: () => {
            shape(ctx, 'M-22 -2H-13L-27 14V5ZM-10.6 -2H-7.6L-24 18H-27Z', '#e9fbff', 0);
            // the core frozen into it
            shape(ctx, corners([[7, 2.6], [12.4, 6.6], [12.4, 11.4], [7, 15.2], [1.6, 11.4], [1.6, 6.6]]), '#2f7df0', 1.2);
            shape(ctx, corners([[7, 4.6], [7, 9], [3.2, 7.4]]), '#a9d8ff', 0);
            shape(ctx, 'M18 18L20 13L17.6 10L23 5', null, 1, '#ffffff');
        },
    });
}

// --- Absolute Zero: a fan as large as the robot, three blades turning behind a frozen cage ------------------

const FAN_FRAMES = 8;

function fan(ctx, frame) {
    const [middle, size, blue] = [[-34, -5], 31, '#8fe0ff'];
    // The fan stands across the back, so it is seen as the front is. `out` is towards the viewer.
    const across = (out, paint) => {
        ctx.save();
        ctx.transform(K, -SLOPE * K, 0, 1, middle[0] + out * K, middle[1] + out * K * SLOPE);
        paint();
        ctx.restore();
    };
    // the mast comes out of a clamp on the back and holds the motor
    rod(ctx, 'M-16 40H-34', gun, 5, 1.5);
    rod(ctx, `M-38 50V${middle[1]}`, '#8b98b6', 5, 1.5);
    shape(ctx, `M-39.4 49V${middle[1]}`, null, 1.3, light(steel, 0.5));
    shape(ctx, rounded(-43, 35.4, 10, 9.2, 2), gun);
    shape(ctx, circle(-38, 40, 1.7), steel, 1);
    shape(ctx, rounded(-42.4, 48, 8.8, 5, 1.6), gun);
    for (let out = -9; out <= 0; out += 0.4) across(out, () => shape(ctx, circle(0, 0, size), null, 5.4));
    for (let out = -8.4; out < 0; out += 0.4) across(out, () => shape(ctx, circle(0, 0, size), null, 2.6, '#6f7d9e'));
    across(-7, () => shape(ctx, circle(0, 0, size - 1), '#1b2747', 0));
    // A blade is pitched: its leading edge stands nearer than the trailing one.
    const turn = 2 * Math.PI / 3 * frame / FAN_FRAMES;
    const spot = (angle, radius, out) => [(Math.cos(angle) * radius + out) * K, Math.sin(angle) * radius + (out - Math.cos(angle) * radius) * K * SLOPE];
    ctx.save();
    ctx.translate(...middle);
    for (let i = 0; i < 3; i++) {
        const at = turn - Math.PI / 2 + i * 2 * Math.PI / 3;
        const edge = (list, out) => list.map(([radius, angle]) => spot(at + angle, radius, out));
        const lead = edge([[6, 0.6], [12, 0.66], [19, 0.72], [25, 0.68], [28.4, 0.46]], -1.5);
        const mid = edge([[6, -0.1], [12, -0.06], [19, 0.02], [25, 0.06], [29, 0.08]], -3);
        const trail = edge([[6, -0.8], [12, -0.62], [19, -0.52], [25, -0.44], [28.6, -0.26]], -5);
        shape(ctx, corners([...lead, mid[4], ...trail.slice().reverse()]), blue);
        shape(ctx, corners([...mid, ...trail.slice().reverse()]), '#3d9fea', 0);
        shape(ctx, corners([...lead.slice(1, 4), ...lead.slice(1, 4).reverse().map(([x, y], j) => {
            const [mx, my] = mid[3 - j];
            return [x + (mx - x) * 0.35, y + (my - y) * 0.35];
        })]), '#e6faff', 0);
        shape(ctx, corners([...lead, mid[4], ...trail.slice().reverse()]), null, 1.4);
    }
    ctx.restore();
    for (let out = -6; out <= 0; out += 0.4) across(out, () => shape(ctx, circle(0, 0, 6.4), out < -5.8 ? null : dark(steel, 0.4), out < -5.8 ? 2.6 : 0));
    // the cage
    across(0, () => {
        for (let i = 0; i < 6; i++) {
            const [x, y] = [Math.cos(i * Math.PI / 3 + 0.3), Math.sin(i * Math.PI / 3 + 0.3)];
            shape(ctx, `M${x * 6} ${y * 6}L${x * size} ${y * size}`, null, 1, '#c3cede');
        }
        shape(ctx, circle(0, 0, size * 0.62), null, 1, '#c3cede');
        shape(ctx, circle(0, 0, size), null, 5.4);
        shape(ctx, circle(0, 0, size), null, 2.6, '#dfe8f5');
        shape(ctx, circle(0, 0, 6.4), steel, 1.5);
        shape(ctx, circle(0, 0, 3), '#ff5a45', 1.2);
    });
    // frost: a cap on the rim, a lump on its side and icicles under it
    across(1, () => {
        for (const [x, long] of [[-19, 8], [-12.4, 12], [-5, 9], [2.4, 14], [9.6, 8], [16.4, 10]]) {
            shape(ctx, icicle(x, Math.sqrt(size * size - x * x) - 1, 2.8, long), ice, 1.4);
            shape(ctx, `M${x - 0.8} ${Math.sqrt(size * size - x * x) + 1.4}V${Math.sqrt(size * size - x * x) + long * 0.55}`, null, 1.1, '#ffffff');
        }
        const rim = (from, to, inner, outer, bumps) => {
            const arc = (radius, a, b, wave) => Array.from({ length: 25 }, (_, i) => {
                const angle = a + (b - a) * i / 24;
                const reach = radius + wave * Math.abs(Math.sin(Math.PI * bumps * i / 24)) * Math.sin(Math.PI * i / 24) ** 0.5;
                return [Math.cos(angle) * reach, Math.sin(angle) * reach].map(v => v.toFixed(2));
            });
            return corners([...arc(size + outer, from, to, 3), ...arc(size - inner, to, from, -3)]);
        };
        const snow = rim(-2.5, -0.9, 2, 2.6, 4);
        shape(ctx, snow, '#eefaff', 1.5);
        shape(ctx, rim(2.7, 3.5, 2, 2.2, 3), '#eefaff', 1.5);
        shape(ctx, rim(-2.36, -1.06, 1.6, -0.4, 4), ice, 0);
    });
}

module.exports = {
    damp_rag: [{ slot: 'neck', place: 'on_torso', paint: towel }],
    frost_vent: [{ slot: 'side_panel_head', place: 'on_head', paint: airVent, frames: VENT_FRAMES, frames_per_second: 8 }],
    black_ice: [{ slot: 'visor', place: 'on_head', paint: skiGoggles }],
    frost_core: [{ slot: 'top_cover', place: 'on_head', paint: iceBlock }],
    absolute_zero: [{ slot: 'back', place: 'behind', paint: fan, frames: FAN_FRAMES, frames_per_second: 20 }],
};
