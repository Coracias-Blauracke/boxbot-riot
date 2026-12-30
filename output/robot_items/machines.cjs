// The items of the machines build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, leather, brass, rod, off, block, drip } = require('./parts.cjs');

const cog = (x, y, radius, teeth, turn) => corners(Array.from({ length: teeth * 4 }, (_, i) => {
    const reach = i % 4 < 2 ? radius : radius * 0.76;
    const angle = turn + (i + 0.5) * 2 * Math.PI / (teeth * 4);
    return [x + Math.cos(angle) * reach, y + Math.sin(angle) * reach];
}));

// --- Spare Parts: an open toolbox on the chest --------------------------------------------------

function toolbox(ctx) {
    const [x, box] = [-0.4, '#e0483e'];
    // tools stand in it, behind its front wall
    off(ctx, 'front', TORSO, 2, () => {
        rod(ctx, `M${x + 6} 12L${x + 9} -1`, steel, 2, 1.2);
        shape(ctx, rounded(x + 6.6, -6.4, 5.4, 7.4, 1.6), yellow, 1.3);
        shape(ctx, cog(x - 1, 4.4, 6, 8, 0.2), brass, 1.4);
        shape(ctx, circle(x - 1, 4.4, 2), gun, 1);
        shape(ctx, `M${x - 11} 12L${x - 11.4} 1Q${x - 15.4} -1 ${x - 13.6} -5.4L${x - 11.4} -2.6L${x - 8.6} -3.4L${x - 8.2} -6.4Q${x - 4.6} -3.6 ${x - 7.6} .8L${x - 7} 12Z`, '#c3cede', 1.4);
    });
    block(ctx, 'front', TORSO, `M${x - 14} 4H${x + 14}L${x + 12.8} 15H${x - 12.8}Z`, 0, 7, box, dark(box, 0.4));
    off(ctx, 'front', TORSO, 7, () => {
        shape(ctx, `M${x - 13.4} 7H${x + 13.4}`, null, 1.2, light(box, 0.4));
        shape(ctx, rounded(x - 3.4, 7.4, 6.8, 4.8, 1), steel, 1.2);
        for (const side of [-1, 1]) shape(ctx, circle(x + side * 10, 11.4, 1.1), brass, 0.8);
    });
}

// --- Oil Can: with a long spout, in a holder on the back of the head -------------------------------

function oilCan(ctx) {
    const can = '#2f9e6e';
    off(ctx, 'side', HEAD, 0.4, () => shape(ctx, rounded(-4, 6, 10, 7, 1.6), gun, 1.4));
    const [x, y] = point(-24, HEAD[3] + 9, -14);
    ctx.save();
    ctx.translate(x - 10, y);
    // the spout goes up past the head
    shape(ctx, 'M-2.6 -14L-7.4 -38L-5 -38.8L2.6 -14Z', '#c3cede', 1.5);
    shape(ctx, drip(-7, -38.4, 1.8), '#3a2c3c', 1.1);
    rod(ctx, 'M9 -7Q16 -8 15 1Q14 6 9 5', can, 2.4, 1.3);
    const body = 'M-10 6V-5Q-9 -10 -4 -13H4Q9 -10 10 -5V6Q0 9 -10 6Z';
    shape(ctx, body, can, 0);
    ctx.save();
    ctx.clip(new Path2D(body));
    shape(ctx, 'M-11 9V-14H-5Q-8 -4 -6 9Z', dark(can, 0.34), 0);
    shape(ctx, 'M-11 -3.6Q0 -.6 11 -3.6V2.4Q0 5.4 -11 2.4Z', '#fff0cf', 1.1);
    ctx.restore();
    shape(ctx, drip(0.4, -2.8, 1.8), '#3a2c3c', 0);
    shape(ctx, body);
    shape(ctx, rounded(-4.6, -16, 9.2, 4.4, 1.4), brass, 1.4);
    ctx.restore();
    // the holder is under it
    shape(ctx, rounded(x - 21.4, y + 5.4, 25, 4.6, 1.6), '#6b7796', 1.4);
}

// --- Tow Cable: a winch and its hook on a belt ----------------------------------------------------------

function winch(ctx) {
    off(ctx, 'side', TORSO, 1.4, () => shape(ctx, 'M-.6 17.6H26V22.6H-.6Z', dark(leather, 0.2), 1.3));
    off(ctx, 'front', TORSO, 1.4, () => shape(ctx, 'M-18.4 17.6H18.4V22.6H-18.4Z', leather, 1.3));
    const [x, y] = [-0.6, 20.4];
    // the hook hangs on the cable, over the drum's edge
    off(ctx, 'front', TORSO, 7, () => {
        rod(ctx, `M${x + 3} ${y}V28`, '#ffb52e', 1.8, 1.2);
        const hook = `M${x + 3} 27V31Q${x + 3} 35.4 ${x - 1} 35.4Q${x - 4.8} 35.4 ${x - 4.8} 31.6`;
        shape(ctx, hook, null, 5.4);
        shape(ctx, hook, null, 2.6, '#dfe8f5');
        shape(ctx, rounded(x + .4, 25, 5.2, 3.6, 1), red, 1.2);
    });
    block(ctx, 'front', TORSO, rounded(x - 8.4, y - 4, 16.8, 8, 1), 1, 7.4, '#ffb52e', dark('#ffb52e', 0.4));
    off(ctx, 'front', TORSO, 7.4, () => {
        for (let i = 0; i < 6; i++) shape(ctx, `M${x - 7 + i * 2.8} ${y - 3.4}V${y + 3.4}`, null, 1.1, dark('#ffb52e', 0.5));
    });
    for (const side of [-1, 1]) {
        block(ctx, 'front', TORSO, rounded(x + side * 10.4 - 2.2, y - 5.6, 4.4, 11.2, 1.8), 1, 9, '#5b6a92', dark('#5b6a92', 0.35));
        off(ctx, 'front', TORSO, 9, () => shape(ctx, circle(x + side * 10.4, y, 1.4), steel, 0.9));
    }
}

// --- Blueprint: rolled plans in a drawing tube on the shoulder ----------------------------------------------

function plans(ctx) {
    const [paper, casing] = ['#3f86e8', '#b5683a'];
    block(ctx, 'side', TORSO, 'M-1 -1H10V6Q10 9 7 9H2Q-1 9 -1 6Z', 0, 3.4, gun, dark(gun, 0.3));
    const [x, y] = point(-TORSO[0] - 6, TORSO[3] + 6, -TORSO[1] + 5);
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(-0.94);
    const roll = (at, top, wide, color) => {
        shape(ctx, `M${at - wide} -20V${top}H${at + wide}V-20Z`, color, 0);
        shape(ctx, `M${at - wide} -20V${top}H${at - wide * 0.3}V-20Z`, dark(color, 0.3), 0);
        shape(ctx, `M${at - wide} -20V${top}H${at + wide}V-20Z`, null, 1.5);
        const mouth = new Path2D();
        mouth.ellipse(at, top, wide, 1.7, 0, 0, 2 * Math.PI);
        shape(ctx, mouth, light(color, 0.55), 1.3);
        shape(ctx, `M${at - wide * 0.4} ${top}Q${at} ${top - 0.9} ${at + wide * 0.4} ${top}`, null, 0.9);
    };
    roll(-3, -34, 3.2, '#fff0cf');
    roll(3, -39, 3.6, paper);
    shape(ctx, 'M4 -33V-26M2 -30H6', null, 1, '#cfe4ff');
    shape(ctx, 'M-7.4 9V-22H7.4V9Q0 12.4 -7.4 9Z', casing, 0);
    shape(ctx, 'M-7.4 9V-22H-3V11Z', dark(casing, 0.32), 0);
    shape(ctx, 'M4.2 -18V6', null, 1.4, light(casing, 0.4));
    shape(ctx, 'M-7.4 9V-22H7.4V9Q0 12.4 -7.4 9Z');
    for (const at of [-24, 5]) shape(ctx, rounded(-8.6, at, 17.2, 4.8, 1.4), brass, 1.4);
    shape(ctx, rounded(-8.4, -9, 16.8, 5, 1.2), gun, 1.4);
    ctx.restore();
}

// --- Assembly Line: a conveyor over the lid, gears ride on it ---------------------------------------------------

const BELT_FRAMES = 8;

function conveyor(ctx, frame) {
    const [wide, deep, belt, frameColor] = [28, 15.6, '#39415f', '#ffb52e'];
    const run = frame / BELT_FRAMES;
    const plane = [HEAD[0], deep, HEAD[2], HEAD[3]];
    // the short end first, then the top of the belt and what stands on it
    const top = -11.4;
    const spot = (x, z, y = top) => point(x, HEAD[3] + y, z).map(v => +v.toFixed(2));
    shape(ctx, corners([spot(-wide + 2, -deep), spot(wide - 2, -deep), spot(wide - 2, deep), spot(-wide + 2, deep)]), light(belt, 0.2), 1.5);
    off(ctx, 'side', [wide, deep, HEAD[2], HEAD[3]], -3, () => shape(ctx, `M0 ${top + 1}H${deep * 2}V.4H0Z`, dark(belt, 0.35), 1.5));
    off(ctx, 'front', plane, 0, () => {
        const loop = rounded(-wide, top, wide * 2, 11.8, 5.9);
        shape(ctx, loop, belt);
        // lugs along the outside: to the right on top, back underneath
        for (let i = -1; i < 8; i++) {
            const x = -wide + 4 + (i + run) * 7;
            if (x > -wide + 4 && x < wide - 4) shape(ctx, `M${x} ${top - 1}V${top + 1.6}`, null, 2.6, '#8c98b8');
        }
        shape(ctx, rounded(-wide + 2.4, top + 2.6, wide * 2 - 4.8, 6.6, 3.3), frameColor, 1.3);
        for (const x of [-20, -10, 0, 10, 20]) {
            shape(ctx, circle(x, top + 5.9, 2.5), steel, 1.1);
            const angle = run * Math.PI / 2;
            shape(ctx, `M${x - Math.cos(angle) * 1.6} ${top + 5.9 - Math.sin(angle) * 1.6}L${x + Math.cos(angle) * 1.6} ${top + 5.9 + Math.sin(angle) * 1.6}`
                + `M${x + Math.sin(angle) * 1.6} ${top + 5.9 - Math.cos(angle) * 1.6}L${x - Math.sin(angle) * 1.6} ${top + 5.9 + Math.cos(angle) * 1.6}`, null, 0.8);
        }
    });
    // Gears alike, one place on by the time the row begins again: out of one gate and into the other.
    const middle = [HEAD[0], 0, HEAD[2], HEAD[3]];
    const gate = (x, lamp) => {
        block(ctx, 'front', middle, rounded(x - 3.4, top - 16.4, 6.8, 17.6, 2), -5, 5, '#5b6a92', dark('#5b6a92', 0.35));
        off(ctx, 'front', middle, 5, () => shape(ctx, circle(x, top - 11.6, 1.8), lamp, 1.1));
    };
    gate(23, '#7dff6a');
    ctx.save();
    ctx.clip(new Path2D(corners([[-22, -50], [22, -50], [22, 10], [-22, 10]].map(([x, y]) => point(x, y, 0)))));
    for (let i = 0; i < 4; i++) {
        const x = -33 + (i + run) * 17;
        block(ctx, 'front', middle, cog(x, top - 7.4, 7.2, 8, Math.PI / 8), -1.4, 1.4, '#ff8a3c', dark('#ff8a3c', 0.45));
        off(ctx, 'front', middle, 1.4, () => shape(ctx, circle(x, top - 7.4, 2.4), '#2c3145', 1.1));
    }
    ctx.restore();
    gate(-23, red);
}

module.exports = {
    spare_parts: [{ slot: 'core', place: 'on_torso', paint: toolbox }],
    oil_can: [{ slot: 'back_of_head', place: 'on_head', paint: oilCan }],
    tow_cable: [{ slot: 'waist', place: 'on_torso', paint: winch }],
    blueprint: [{ slot: 'shoulder_top', place: 'in_front', paint: plans }],
    assembly_line: [{ slot: 'top_cover', place: 'on_head', paint: conveyor, frames: BELT_FRAMES, frames_per_second: 10 }],
};
