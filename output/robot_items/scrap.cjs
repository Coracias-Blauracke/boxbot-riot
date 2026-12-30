// The items of the scrap build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, steel, gun, brass, off, tube, block } = require('./parts.cjs');
const gold = '#ffc93c';

// --- Coin Slot: a vending machine's, with a coin half in it -------------------------------------

function coinSlot(ctx) {
    const [x, panel] = [-1, '#e0483e'];
    block(ctx, 'front', HEAD, rounded(x - 10.4, -13, 20.8, 18.4, 2.6), 0, 4, panel, dark(panel, 0.4));
    off(ctx, 'front', HEAD, 4, () => {
        shape(ctx, rounded(x - 8, -10.6, 16, 9.4, 1.6), steel, 1.2);
        shape(ctx, rounded(x - 1.7, -9.4, 3.4, 7, 1), ink, 0);
        // the return, under a flap
        shape(ctx, rounded(x - 4.6, .4, 9.2, 3.4, 1), '#2c3145', 1);
        for (const side of [-1, 1]) shape(ctx, circle(x + side * 6, -9, 0.8), gun, 0);
    });
    // The coin stands in the slot, seen from its side.
    const [cx, cy] = point(x, HEAD[3] - 6, HEAD[1] + 4);
    const coin = `M${cx} ${cy - 6.4}A6 6.4 0 0 1 ${cx} ${cy + 6.4}Z`;
    shape(ctx, coin, gold, 1.5);
    shape(ctx, `M${cx + 1.6} ${cy - 3.4}Q${cx + 4} ${cy} ${cx + 1.6} ${cy + 3.4}`, null, 1.2, dark(gold, 0.35));
}

// --- Bounty Board: cork in a frame, with a notice pinned to it --------------------------------------

function bountyBoard(ctx) {
    const [wood, cork, paper] = ['#8a5230', '#d99a5b', '#fff0cf'];
    block(ctx, 'side', HEAD, rounded(1.4, 1.6, 25.2, 25.6, 1.4), 0, 4, wood, dark(wood, 0.35));
    off(ctx, 'side', HEAD, 4, () => {
        shape(ctx, rounded(4.2, 4.4, 19.6, 20, 0.6), cork, 1.2);
        for (const [x, y] of [[6, 8], [21.6, 12], [6.4, 20], [21, 22]]) shape(ctx, circle(x, y, 0.8), dark(cork, 0.35), 0);
        // the notice: one bug, dead or alive
        shape(ctx, 'M7.4 5.6L21 6.4L20.4 23L16.6 22.4L7 23.4Z', paper, 1.2);
        shape(ctx, 'M9.4 9.4H18.6', null, 2, red);
        for (const y of [13, 15.4, 17.8]) shape(ctx, `M9.6 ${y}L18.2 ${y + 0.4}`, null, 1);
        const body = new Path2D();
        body.ellipse(14, 15.4, 3, 3.9, 0, 0, 2 * Math.PI);
        shape(ctx, body, ink, 0);
        shape(ctx, 'M9.8 21.2H18', null, 1.4, dark(paper, 0.5));
    });
    off(ctx, 'side', HEAD, 5.4, () => shape(ctx, circle(14, 5.8, 1.7), red, 1.1));
}

// --- Investor's Ledger: a leather book with a clasp ----------------------------------------------------

function ledger(ctx) {
    const leather = '#2f7a56';
    const [x, y, wide, tall] = [-16.6, 3.4, 18, 19];
    block(ctx, 'front', TORSO, rounded(x, y, wide, tall, 1.2), 0, 1.4, leather, dark(leather, 0.45));
    block(ctx, 'front', TORSO, rounded(x + 1, y + 1, wide - 1.6, tall - 2, 0.6), 1.6, 5, '#fff3d4', '#d8c69c');
    block(ctx, 'front', TORSO, rounded(x, y, wide, tall, 1.2), 5, 6.6, leather, dark(leather, 0.45));
    off(ctx, 'front', TORSO, 6.6, () => {
        shape(ctx, `M${x + 3.6} ${y + .4}V${y + tall - .4}`, null, 1.1, dark(leather, 0.5));
        for (const at of [y, y + tall]) {
            const into = at === y ? 1 : -1;
            shape(ctx, `M${x + wide - 5} ${at}H${x + wide}V${at + into * 5}Z`, brass, 1);
        }
        const [cx, cy] = [x + 10, y + tall / 2];
        shape(ctx, circle(cx, cy, 4.2), gold, 1.2);
        shape(ctx, `M${cx} ${cy - 2.4}V${cy + 2.4}`, null, 1.6, dark(gold, 0.55));
        shape(ctx, rounded(x + wide - 4, cy - 2.4, 6, 4.8, 1.2), brass, 1.3);
    });
}

// --- Compound Interest: a gold monocle on a chain ---------------------------------------------------------

function monocle(ctx) {
    const at = [-9, 12.4];
    tube(ctx, 'front', HEAD, at, 9, 0, 2.4, dark(gold, 0.35));
    // its chain runs over the cheek to the back of the jaw
    const [a, b] = [point(at[0] - 8.6, HEAD[3] + at[1] + 3, HEAD[1] + 2.4), point(-HEAD[0] - 1, HEAD[3] + 25, HEAD[1] - 4)];
    const chain = `M${a.join(' ')}Q${a[0] - 3} ${b[1] + 5} ${b.join(' ')}`;
    shape(ctx, chain, null, 3.4);
    ctx.save();
    ctx.setLineDash([1.7, 1.9]);
    shape(ctx, chain, null, 1.7, gold);
    ctx.restore();
    shape(ctx, circle(...b, 1.8), gold, 1.1);
    off(ctx, 'front', HEAD, 2.4, () => {
        shape(ctx, circle(...at, 9), gold);
        shape(ctx, circle(...at, 6.6), '#d5f3ff', 1.2);
        shape(ctx, circle(at[0] + 0.8, at[1] + 0.6, 3.4), ink, 0);
        shape(ctx, circle(at[0] + 2, at[1] - 0.8, 1.2), '#ffffff', 0);
        shape(ctx, `M${at[0] - 4.8} ${at[1] - 0.4}Q${at[0] - 4.4} ${at[1] - 4} ${at[0] - 1.2} ${at[1] - 4.8}`, null, 1.5, '#ffffff');
        shape(ctx, `M${at[0] - 6.4} ${at[1] - 5}Q${at[0] - 5} ${at[1] - 7.4} ${at[0] - 2} ${at[1] - 7.8}`, null, 1.1, light(gold, 0.7));
    });
}

// --- Golden Heart: large, on the upper chest --------------------------------------------------------------------

function goldenHeart(ctx) {
    const [x, y] = [8.8, 0.6];
    const heart = size => `M${x} ${y + 17 * size}Q${x - 11 * size} ${y + 9 * size} ${x - 10.4 * size} ${y + 4 * size}Q${x - 9 * size} ${y - 1.6 * size} ${x - 4.6 * size} ${y - 1 * size}`
        + `Q${x - 1 * size} ${y - 0.6 * size} ${x} ${y + 3 * size}Q${x + 1 * size} ${y - 0.6 * size} ${x + 4.6 * size} ${y - 1 * size}Q${x + 9 * size} ${y - 1.6 * size} ${x + 10.4 * size} ${y + 4 * size}`
        + `Q${x + 11 * size} ${y + 9 * size} ${x} ${y + 17 * size}Z`;
    const outline = heart(0.86);
    block(ctx, 'front', TORSO, outline, 0, 7, gold, dark(gold, 0.38));
    off(ctx, 'front', TORSO, 7, () => {
        ctx.save();
        ctx.clip(new Path2D(outline));
        shape(ctx, `M${x + 12} ${y + 2}Q${x + 4} ${y + 12} ${x - 9} ${y + 10}V${y + 20}H${x + 12}Z`, '#f09a24', 0);
        ctx.restore();
        shape(ctx, `M${x - 7.4} ${y + 6}Q${x - 8} ${y + 1.6} ${x - 4.4} ${y + 1.4}`, null, 2, '#fff6cf');
        shape(ctx, outline);
    });
}

module.exports = {
    coin_slot: [{ slot: 'forehead', place: 'on_head', paint: coinSlot }],
    bounty_board: [{ slot: 'side_panel_head', place: 'on_head', paint: bountyBoard }],
    investors_ledger: [{ slot: 'core', place: 'on_torso', paint: ledger }],
    compound_interest: [{ slot: 'near_eye', place: 'on_head', paint: monocle }],
    golden_heart: [{ slot: 'chest_plate', place: 'on_torso', paint: goldenHeart }],
};
