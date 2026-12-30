// The items of the poison build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, onPlane } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { yellow, steel, gun, brass, rod, off, tube, block, drip } = require('./parts.cjs');
const goo = '#a4f03a';

// --- Leaky Canister: a jerrycan hung on the side ---------------------------------------------------

function jerrycan(ctx) {
    const can = '#2f9350';
    const outline = 'M3.6 5.6L8 1.6H21.4Q23.4 1.6 23.4 3.6V21.4Q23.4 23.4 21.4 23.4H5.6Q3.6 23.4 3.6 21.4Z';
    // the hook it hangs on
    onPlane(ctx, 'side', TORSO, () => shape(ctx, rounded(10, -2.4, 7, 6, 1.4), gun, 1.3));
    off(ctx, 'side', TORSO, 4, () => rod(ctx, 'M9.6 2V-2.2H19.8V2', dark(can, 0.2), 2.2, 1.3));
    block(ctx, 'side', TORSO, outline, 1, 7.4, can, dark(can, 0.4));
    off(ctx, 'side', TORSO, 7.4, () => {
        shape(ctx, 'M8.4 8L18.8 19.4M18.8 8L8.4 19.4', null, 3, dark(can, 0.4));
        shape(ctx, 'M8.4 7.4L18.8 18.8M18.8 7.4L8.4 18.8', null, 1.5, light(can, 0.4));
        // it leaks along the seam under the cap
        shape(ctx, drip(3.4, 13, 2.5), goo, 1.2);
        shape(ctx, 'M1.6 6.4L6.4 1.8L8.4 4Q9 9 7 9.4Q5.4 9.4 5.2 7.4Q5 14.6 3.2 14.6Q1.4 14.6 1.6 6.4Z', goo, 1.3);
    });
    const [x, y] = [3.8, 2.4];
    off(ctx, 'side', TORSO, 4.4, () => {
        ctx.save();
        ctx.translate(x, y);
        ctx.rotate(-0.74);
        shape(ctx, rounded(-3.6, -4.8, 7.2, 5, 1.2), yellow, 1.4);
        shape(ctx, 'M-1.2 -4V-.6M1.4 -4V-.6', null, 0.9);
        ctx.restore();
    });
}

// --- Weak Knees: a hinged brace on each leg ------------------------------------------------------------

function kneeBrace(ctx) {
    const [sleeve, strap] = ['#3c4c86', '#ff8a3c'];
    const leg = 'M-7 -15.6H3.6L4 -8L5.6 -2.6Q-1 .8 -8.6 -.8L-7.4 -8Z';
    shape(ctx, leg, sleeve, 0);
    ctx.save();
    ctx.clip(new Path2D(leg));
    shape(ctx, 'M-10 -17H-4.4V2H-10Z', dark(sleeve, 0.35), 0);
    ctx.restore();
    shape(ctx, leg, null, 1.4);
    for (const [y, wide] of [[-14, 0], [-3.4, 1.4]]) shape(ctx, `M${-8 - wide} ${y}L${4.6 + wide} ${y - 0.8}V${y + 2.4}L${-8 - wide} ${y + 3.2}Z`, strap, 1.2);
    rod(ctx, 'M-1.6 -12.4V-2.4', steel, 2.4, 1.1);
    shape(ctx, circle(-1.6, -7.6, 3.5), steel, 1.3);
    shape(ctx, circle(-1.6, -7.6, 1.4), '#2c3145', 0);
}

// --- Plague Vector: a gas mask over the mouth, with a large round filter ---------------------------------

function gasMask(ctx) {
    const [rubber, can] = ['#3b4058', '#e9e0c4'];
    const at = [0.6, 22.4];
    off(ctx, 'side', HEAD, 0.6, () => shape(ctx, 'M-.6 19.4H29V24.4H-.6Z', dark(rubber, 0.1), 1.3));
    block(ctx, 'front', HEAD, 'M-24 20L-11 16.8Q0 14.4 12 16.8L22.4 20V24.4L13 27.4Q8 32 .6 32Q-7 32 -12 27.4L-24 24.4Z', 0, 3.4, rubber, dark(rubber, 0.3));
    tube(ctx, 'front', HEAD, at, 5.6, 3.4, 6, steel);
    tube(ctx, 'front', HEAD, at, 8.4, 6, 12.6, '#d2503c');
    off(ctx, 'front', HEAD, 12.6, () => {
        shape(ctx, circle(...at, 8.4), can);
        shape(ctx, circle(...at, 6), null, 0.9, dark(can, 0.4));
        for (let i = 0; i < 6; i++) shape(ctx, circle(at[0] + Math.cos(i * Math.PI / 3) * 4, at[1] + Math.sin(i * Math.PI / 3) * 4, 1.25), ink, 0);
        shape(ctx, circle(...at, 1.25), ink, 0);
    });
}

// --- Terminal Dose: a chemist's goggles, what is behind them drawn large --------------------------------------

function labGoggles(ctx) {
    const [frame, glass] = ['#b45cf0', '#d7f7e4'];
    off(ctx, 'side', HEAD, 0.8, () => shape(ctx, 'M-.6 5.6H29V10.8H-.6Z', dark(frame, 0.5), 1.3));
    const outline = 'M-22 5Q-22 .4 -17 .4H17Q22 .4 22 5V11.4Q22 17 16.4 17H7Q4.6 17 3 14.4Q0 11.6 -3 14.4Q-4.6 17 -7 17H-16.4Q-22 17 -22 11.4Z';
    const lens = 'M-19.4 5.4Q-19.4 3 -16.6 3H16.6Q19.4 3 19.4 5.4V11Q19.4 14.4 16 14.4H7.6Q6 14.4 4.6 12.2Q0 7.6 -4.6 12.2Q-6 14.4 -7.6 14.4H-16Q-19.4 14.4 -19.4 11Z';
    block(ctx, 'front', HEAD, outline, 0, 6.4, frame, dark(frame, 0.35));
    off(ctx, 'front', HEAD, 6.4, () => {
        shape(ctx, lens, glass, 0);
        ctx.save();
        ctx.clip(new Path2D(lens));
        for (const x of [-10.6, 10.6]) {
            shape(ctx, circle(x, 8.6, 5.4), '#ffffff', 1.1);
            shape(ctx, circle(x + 1.4, 8.8, 2.7), ink, 0);
            shape(ctx, circle(x + 0.5, 7.6, 1), '#ffffff', 0);
        }
        ctx.restore();
        shape(ctx, lens, null, 1.3);
    });
}

// --- Concentrate: a dented drum with a tap -----------------------------------------------------------------------

function drum(ctx) {
    const color = '#2f6fd0';
    const [x, top, bottom, wide] = [-38, 0, 53, 16];
    for (const y of [12, 44]) rod(ctx, `M-14 ${y}H${x}`, gun, 4, 1.5);
    // a dent on its left side breaks the outline
    const body = `M${x - wide} ${top}V${top + 21}L${x - wide + 3.4} ${top + 26}L${x - wide} ${top + 31}V${bottom}Q${x} ${bottom + 5} ${x + wide} ${bottom}V${top}Z`;
    shape(ctx, body, color, 0);
    ctx.save();
    ctx.clip(new Path2D(body));
    shape(ctx, `M${x - wide - 1} -2H${x - wide + 7}V60H${x - wide - 1}Z`, dark(color, 0.36), 0);
    shape(ctx, `M${x + 4} -2H${x + 8}V60H${x + 4}Z`, light(color, 0.28), 0);
    shape(ctx, `M${x - wide} ${top + 22}L${x - wide + 10} ${top + 25.6}L${x - wide} ${top + 30}Z`, dark(color, 0.6), 0);
    ctx.restore();
    shape(ctx, body);
    for (const y of [17, 36]) {
        const rib = `M${x - wide - 1} ${y}Q${x} ${y + 5} ${x + wide + 1} ${y}`;
        rod(ctx, rib, light(color, 0.18), 1.8, 1.2);
    }
    // the sign, wrapped round it
    shape(ctx, corners([[x + 1, 16], [x + 11, 26.6], [x + 1, 37], [x - 9, 26.6]]), yellow, 1.5);
    shape(ctx, drip(x + 1, 20.6, 3.5), ink, 0);
    const lid = new Path2D();
    lid.ellipse(x, top, wide, 4.2, 0, 0, 2 * Math.PI);
    shape(ctx, lid, light(color, 0.25));
    // it has been filled over the edge
    shape(ctx, `M${x - 11} ${top - 1}Q${x} ${top - 4.4} ${x + 11} ${top - 1}Q${x + 13} ${top + 2} ${x + 11.6} ${top + 7}Q${x + 9.4} ${top + 9.4} ${x + 8} ${top + 6}`
        + `Q${x + 7} ${top + 4} ${x + 5.6} ${top + 7}V${top + 11}Q${x + 3.4} ${top + 14.4} ${x + 1.2} ${top + 11}V${top + 6.4}Q${x - 1} ${top + 4} ${x - 3} ${top + 7}`
        + `Q${x - 5.4} ${top + 9.6} ${x - 7} ${top + 6}Q${x - 8.6} ${top + 3} ${x - 11} ${top - 1}Z`, goo, 1.5);
    shape(ctx, `M${x - 6} ${top}Q${x} ${top - 1.6} ${x + 6} ${top}`, null, 1.4, '#ecffc4');
    // the tap
    const [tx, ty] = [x - wide, 45];
    shape(ctx, drip(tx - 8, ty + 4.4, 2.7), goo, 1.3);
    rod(ctx, `M${tx + 1} ${ty}H${tx - 8}V${ty + 4}`, brass, 3.4, 1.4);
    rod(ctx, `M${tx - 4.4} ${ty - 2}V${ty - 5}`, brass, 2, 1.2);
    rod(ctx, `M${tx - 8} ${ty - 6}H${tx - 0.8}`, '#e8443c', 2.4, 1.2);
}

module.exports = {
    leaky_canister: [{ slot: 'side_panel_torso', place: 'on_torso', paint: jerrycan }],
    weak_knees: [{ slot: 'leg_links', place: 'on_foot', paint: kneeBrace }],
    plague_vector: [{ slot: 'lower_face', place: 'on_head', paint: gasMask }],
    terminal_dose: [{ slot: 'visor', place: 'on_head', paint: labGoggles }],
    concentrate: [{ slot: 'back', place: 'behind', paint: drum }],
};
