// The items of the lightning build.
const { HEAD, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, brass, rod, off, block } = require('./parts.cjs');
const copper = '#e8804a', bolt = '#ffe45c', blue = '#5cc8ff';

// A bolt from one point to another: every other corner lies off the straight line.
function spark(ctx, [x1, y1], [x2, y2], bend, width = 2) {
    const [dx, dy] = [x2 - x1, y2 - y1];
    const path = [0, 0.3, 0.48, 0.74, 1].map((t, i) => {
        const side = (i % 2 ? 1 : i === 2 ? -1 : 0) * bend;
        return `${(x1 + dx * t - dy * side).toFixed(2)} ${(y1 + dy * t + dx * side).toFixed(2)}`;
    });
    ctx.save();
    ctx.lineJoin = 'miter';
    rod(ctx, 'M' + path.join('L'), bolt, width, 1.2);
    ctx.restore();
}

// --- Soldering Iron: in the spring of its stand, on the front corner ---------------------------

function solderingIron(ctx) {
    const [x, y] = point(19, HEAD[3], 9);
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, rounded(-8, -4.4, 16, 5.6, 1.6), gun);
    ctx.rotate(0.42);
    ctx.lineCap = 'butt';
    rod(ctx, 'M0 -5V-13', steel, 2.4, 1.3);
    for (let i = 4; i >= 0; i--) {
        const [at, wide] = [-5 - i * 3, 3 + i * 0.75];
        rod(ctx, `M${-wide} ${at + 0.8}L${wide} ${at - 0.8}`, i % 2 ? steel : light(steel, 0.4), 1.7, 1.1);
    }
    const handle = 'M-3.6 -20H3.6L4.8 -24V-33Q4.8 -36 2 -36H-2Q-4.8 -36 -4.8 -33V-24Z';
    shape(ctx, handle, '#2f7df0', 0);
    shape(ctx, 'M-3.6 -20H-1.4L-2 -24V-36Q-4.8 -36 -4.8 -33V-24Z', dark('#2f7df0', 0.3), 0);
    shape(ctx, 'M-4.6 -28H4.6V-25H-4.6Z', yellow, 1);
    shape(ctx, handle);
    ctx.lineCap = 'round';
    rod(ctx, 'M0 -36.4V-39Q0 -42 -4 -41', '#2f344c', 1.8, 1.1);
    ctx.restore();
}

// --- Static Soles: rubber boots with a spark ---------------------------------------------------------

function rubberBoot(ctx) {
    const rubber = '#ffcf33';
    const boot = 'M-7.6 -13.6H2.8V-5.4Q3.6 -3.4 7 -3Q11.6 -2 11.6 3V6H-9.6V1Q-7.6 -3 -7.6 -13.6Z';
    shape(ctx, boot, rubber, 0);
    shape(ctx, 'M-7.6 -13.6H-4.4Q-4.6 -2 -6.4 1V6H-9.6V1Q-7.6 -3 -7.6 -13.6Z', dark(rubber, 0.28), 0);
    shape(ctx, 'M4.6 -.8Q8.4 -.4 9 2', null, 1.4, light(rubber, 0.7));
    shape(ctx, boot, null, 1.55);
    shape(ctx, rounded(-10.4, 4.6, 22.6, 4.6, 1.4), '#2f344c', 1.4);
    shape(ctx, rounded(-8.8, -15, 12.8, 4, 1.4), '#2f344c', 1.3);
    shape(ctx, 'M1 -9.4L-4.6 -2.6H-1.4L-3.4 3.4L3.4 -4H-.2Z', blue, 1.2);
}

// --- Grounding Rod: a lightning rod with a copper ball, on the rear corner ------------------------------

function lightningRod(ctx) {
    const [x, y] = point(-20, HEAD[3], -7);
    // the wire that leads it off, down the side
    off(ctx, 'side', HEAD, 0.6, () => {
        rod(ctx, 'M8 0V8Q8 12 5 14V24', copper, 1.8, 1.1);
        for (const [at, down] of [[8, 5], [5, 19]]) shape(ctx, rounded(at - 2.6, down - 1.3, 5.2, 2.6, 0.8), gun, 1);
    });
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, 'M-5.6 -.2L-3.4 -5H3.4L5.6 -.2Q0 1.6 -5.6 -.2Z', '#6b7796', 1.4);
    rod(ctx, 'M0 -4V-27', steel, 2.4, 1.4);
    shape(ctx, corners([[-1.9, -25], [0, -39], [1.9, -25]]), light(steel, 0.4), 1.4);
    shape(ctx, circle(0, -19, 5.4), copper, 0);
    shape(ctx, 'M-3.8 -22.8A5.4 5.4 0 0 0 1.6 -13.8Q-3 -16 -3.8 -22.8Z', dark(copper, 0.35), 0);
    shape(ctx, circle(1.6, -21, 1.5), '#ffe0c8', 0);
    shape(ctx, circle(0, -19, 5.4));
    for (const at of [-10, -27]) shape(ctx, rounded(-3, at - 1.2, 6, 2.4, 0.9), brass, 1.1);
    ctx.restore();
}

// --- Conductor: a fuse box with a knife switch -----------------------------------------------------------

function fuseBox(ctx) {
    const box = '#7d8aa8';
    block(ctx, 'side', HEAD, rounded(2.6, 2.4, 23, 24.6, 2), 0, 4, box, dark(box, 0.35));
    off(ctx, 'side', HEAD, 4, () => {
        shape(ctx, rounded(5, 4.8, 18.2, 19.8, 1.2), '#2c3350', 1.1);
        for (const x of [9.4, 18.8]) for (const y of [8.6, 21]) shape(ctx, rounded(x - 2.4, y - 2, 4.8, 4, 0.8), copper, 1);
    });
    // the blades stand out of the box, joined by the handle
    off(ctx, 'side', HEAD, 6.4, () => {
        for (const x of [9.4, 18.8]) rod(ctx, `M${x} 21V6`, light(copper, 0.4), 2.4, 1.1);
        shape(ctx, rounded(5.8, 2, 16.6, 5.4, 1.8), red, 1.4);
    });
    off(ctx, 'side', HEAD, 9.6, () => rod(ctx, 'M14 4.4V-3', red, 3.4, 1.4));
}

// --- Storm Crown: a Tesla coil on the lid, sparks jump off it ------------------------------------------------

const STORM_FRAMES = 6;

function teslaCoil(ctx, frame) {
    const [x, y] = point(0, HEAD[3], 0);
    ctx.save();
    ctx.translate(x, y);
    const oval = (cy, rx, ry, fill, width) => {
        const path = `M${-rx} ${cy}A${rx} ${ry} 0 0 1 ${rx} ${cy}A${rx} ${ry} 0 0 1 ${-rx} ${cy}Z`;
        shape(ctx, path, fill, width);
    };
    oval(0, 17.6, 3.6, gun);
    shape(ctx, 'M-17.6 -4V0A17.6 3.6 0 0 0 17.6 0V-4Z', gun);
    oval(-4, 17.6, 3.6, '#6b7796');
    // a thick winding under a thin tall one
    for (let i = 0; i < 2; i++) rod(ctx, `M-13 ${-5.4 - i * 3.6}A13 3 0 0 0 13 ${-5.4 - i * 3.6}`, light(copper, 0.15), 2.2, 1.2);
    shape(ctx, 'M-6.4 -6V-32H6.4V-6Q0 -4 -6.4 -6Z', copper, 0);
    shape(ctx, 'M-6.4 -6V-32H-2.6V-5Z', dark(copper, 0.32), 0);
    shape(ctx, 'M3 -8V-30', null, 1.4, light(copper, 0.55));
    for (let i = 0; i < 6; i++) shape(ctx, `M-6.4 ${-28 + i * 4}Q0 ${-26 + i * 4} 6.4 ${-28 + i * 4}`, null, 1, dark(copper, 0.6));
    shape(ctx, 'M-6.4 -6V-32H6.4V-6Q0 -4 -6.4 -6Z');
    const [top, lots] = [-37, [
        [[-16, -39], [-30, -46], 0.2, [16, -36], [27, -25], -0.2],
        [[-9, -42], [-17, -56], -0.2, [15, -34], [24, -20], 0.2],
        [[8, -42], [15, -57], 0.2, [-16, -35], [-29, -26], 0.2],
        [[16, -39], [31, -45], -0.2, [-15, -34], [-25, -20], -0.2],
        [[-13, -41], [-26, -53], 0.2, [12, -41], [25, -53], 0.2],
        [[2, -43], [-2, -58], 0.2, [16, -36], [31, -31], -0.2],
    ]];
    const [a, b, bend, c, d, turn] = lots[frame];
    spark(ctx, a, b, bend);
    spark(ctx, c, d, turn);
    // the ring on top
    const torus = rounded(-17, top - 6, 34, 12, 6);
    shape(ctx, torus, '#c3cede', 0);
    ctx.save();
    ctx.clip(torus);
    shape(ctx, `M-18 ${top + 1.6}Q0 ${top + 4.6} 18 ${top + 1.6}V${top + 8}H-18Z`, '#8290b0', 0);
    shape(ctx, `M-10 ${top - 2.8}H7`, null, 2, '#ffffff');
    ctx.restore();
    shape(ctx, torus);
    ctx.restore();
}

module.exports = {
    soldering_iron: [{ slot: 'front_corner', place: 'on_head', paint: solderingIron }],
    static_soles: [{ slot: 'feet', place: 'on_foot', paint: rubberBoot }],
    grounding_rod: [{ slot: 'rear_corner', place: 'on_head', paint: lightningRod }],
    conductor: [{ slot: 'side_panel_head', place: 'on_head', paint: fuseBox }],
    storm_crown: [{ slot: 'crown', place: 'on_head', paint: teslaCoil, frames: STORM_FRAMES, frames_per_second: 10 }],
};
