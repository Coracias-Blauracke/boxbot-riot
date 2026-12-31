// The items of the runner build.
const { Path2D } = require('@napi-rs/canvas');
const { K, SLOPE, TORSO } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, brass, rod, off, tube, block, solid } = require('./parts.cjs');

// --- Roller Skates: the wheels turn while walking --------------------------------------------------

const SKATE_FRAMES = 6;

// The plate, the axles and the wheels. It hides the shoe down to its sole.
function wheels(ctx, frame, { at, radius, tyre, hub, spokes }) {
    const y = 9.8 - radius;
    // the far pair stands in the shade between them
    shape(ctx, 'M-9.4 3.6H10.4L9 7.6H-8Z', '#232840', 0.8);
    for (const x of at) shape(ctx, circle(x + 3.4, y - 0.5, radius - 0.4), dark(tyre, 0.62), 1.1);
    for (const x of at) {
        shape(ctx, corners([[x - 2.4, 3.6], [x + 2.4, 3.6], [x + 1.4, y], [x - 1.4, y]]), '#6b7796', 1);
        shape(ctx, circle(x, y, radius), tyre, 1.3);
        const turn = Math.PI * 2 / spokes * frame / SKATE_FRAMES;
        for (let i = 0; i < spokes; i++) {
            const angle = turn + i * 2 * Math.PI / spokes;
            shape(ctx, `M${x} ${y}L${x + Math.cos(angle) * (radius - 1.4)} ${y + Math.sin(angle) * (radius - 1.4)}`, null, 1.1);
        }
        shape(ctx, circle(x, y, 1.25), hub, 0.8);
    }
    shape(ctx, rounded(-10.6, 2.6, 22.6, 2.4, 0.9), gun, 1.1);
}

function highSkate(ctx, frame) {
    const [blue, cream] = ['#3fa0e8', '#fff0cf'];
    wheels(ctx, frame, { at: [-6, 5], radius: 3.4, tyre: yellow, hub: steel, spokes: 2 });
    // the stopper under the toe
    shape(ctx, 'M9.2 4.6H12.8L12.4 7.4Q11 8.4 9.6 7.4Z', red, 1.1);
    const boot = 'M-8 -9H3.4V-5.6Q4.4 -3.6 7.4 -3.2Q11.8 -2.4 11.8 1.4V3H-10.4V0Q-8.4 -3 -8 -9Z';
    solid(ctx, boot, blue, () => {
        shape(ctx, 'M-12 -10H-4.8Q-4.8 -2 -6.6 4H-12Z', dark(blue, 0.32), 0);
        shape(ctx, 'M13 -5H7.6Q5.8 -1 7 4H13Z', cream, 1.1);
    }, 1.5);
    for (const [x, y] of [[-0.6, -5.4], [0.8, -2]]) shape(ctx, `M${x} ${y}L${x + 4} ${y - 0.6}`, null, 1.5, cream);
    shape(ctx, rounded(-9, -11.2, 13.4, 3.8, 1.5), cream, 1.3);
}

// --- Sprint Spikes: a runner's blade strapped to each leg ---------------------------------------------

function runningBlade(ctx) {
    const carbon = '#e8443c';
    // it goes down behind the heel and out under the foot
    const spring = 'M-4.6 -13L-8.4 -9Q-14.4 -2 -12 4Q-10 8.4 -4 7.4L-3.4 4.4Q-7.6 5 -8.8 2.4Q-10 -1.4 -5 -6.6L-1.2 -10Z';
    shape(ctx, spring, carbon, 1.4);
    shape(ctx, 'M-8.6 -6.4Q-12 -1.4 -10.8 2.8', null, 1, light(carbon, 0.6));
    for (const [x, y] of [[-10.4, 6.4], [-6, 7.6]]) shape(ctx, corners([[x - 1.4, y - 0.4], [x + 1.4, y], [x - 0.4, y + 3.4]]), '#e6eef8', 1);
    const cuff = 'M-7 -16H4L4.6 -8Q-1 -6 -7.4 -7.4Z';
    shape(ctx, cuff, '#343b55', 1.4);
    shape(ctx, 'M-7 -12.8L4.4 -13.4V-10.8L-7.2 -10.2Z', yellow, 1);
}

// --- Flywheel: spokes and a heavy rim on the side of the torso, turns while walking -----------------------

const WHEEL_FRAMES = 6;

function flywheel(ctx, frame) {
    const [x, y, radius, spokes] = [12, 12.2, 12.6, 5];
    const [iron, paint] = ['#c3cede', '#2fae8f'];
    tube(ctx, 'side', TORSO, [x, y], 3.4, 0, 4, gun);
    off(ctx, 'side', TORSO, 4, () => shape(ctx, circle(x, y, radius - 1), '#262c44', 0));
    const ring = out => off(ctx, 'side', TORSO, out, () => shape(ctx, circle(x, y, radius - 1.8), null, 6.4));
    for (let out = 3; out <= 7; out += 0.4) ring(out);
    for (let out = 3.6; out < 7; out += 0.4) off(ctx, 'side', TORSO, out, () => shape(ctx, circle(x, y, radius - 1.8), null, 3.6, dark(paint, 0.4)));
    off(ctx, 'side', TORSO, 7, () => {
        const turn = 2 * Math.PI / spokes * frame / WHEEL_FRAMES;
        for (let i = 0; i < spokes; i++) {
            const angle = turn + i * 2 * Math.PI / spokes;
            rod(ctx, `M${x} ${y}L${x + Math.cos(angle) * (radius - 3)} ${y + Math.sin(angle) * (radius - 3)}`, iron, 2, 1.1);
        }
        shape(ctx, circle(x, y, radius - 1.8), null, 6.4);
        shape(ctx, circle(x, y, radius - 1.8), null, 3.6, paint);
        // a bolt on the rim over each spoke shows it turning
        for (let i = 0; i < spokes; i++) {
            const angle = turn + i * 2 * Math.PI / spokes;
            shape(ctx, circle(x + Math.cos(angle) * (radius - 1.8), y + Math.sin(angle) * (radius - 1.8), 1.3), '#fff3c4', 0);
        }
    });
    tube(ctx, 'side', TORSO, [x, y], 3, 7, 9.4, dark(brass, 0.3));
    off(ctx, 'side', TORSO, 9.4, () => shape(ctx, circle(x, y, 3), brass, 1.3));
}

// --- Chrome Breastplate: a breastplate of polished chrome ----------------------------------------------------------

function chromePlate(ctx) {
    const plate = 'M-14.6 1.4Q-9 3.6 -6.4 -.6H7.6Q10.4 3.6 16 1.4V11Q15.6 18.6 .6 22.4Q-14.2 18.6 -14.6 11Z';
    block(ctx, 'front', TORSO, plate, 0, 3.4, '#dff1ff', '#6b7ca0');
    off(ctx, 'front', TORSO, 3.4, () => {
        ctx.save();
        ctx.clip(new Path2D(plate));
        // sky over a dark ground, as in polished metal
        shape(ctx, 'M-16 10.4Q-8 7 .6 9.6Q9 12 17 8V24H-16Z', '#3f5688', 0);
        shape(ctx, 'M-16 14.6Q-6 11.6 .6 13.6Q9 15.6 17 12.4V24H-16Z', '#9cc4ea', 0);
        shape(ctx, 'M-9.6 24L2 -2H6L-5.6 24ZM-3.4 24L8.2 -2H9.8L-1.8 24Z', '#ffffff', 0);
        ctx.restore();
        shape(ctx, 'M.6 2.4V21', null, 1.1);
        shape(ctx, plate);
        for (const [x, y] of [[-12, 4.4], [13.4, 4.4]]) shape(ctx, circle(x, y, 1.4), brass, 1);
    });
}

// --- Slipstream: mechanical wings, they beat while walking -------------------------------------------------------
// Each wing is two arms, a joint at the back and one between them, and feathers of sheet metal
// fixed to the arms. Nothing bends: the arms turn, and the feathers turn with their arm.

const WING_FRAMES = 12;

function wings(ctx, frame) {
    const beat = 2 * Math.PI * frame / WING_FRAMES;
    // Up and out of the back; the outer arm comes a little after the inner one.
    const lift = 0.62 + 0.34 * Math.cos(beat);
    const fold = 0.1 + 0.42 * Math.cos(beat - 0.9);
    const across = (out, paint) => {
        ctx.save();
        ctx.transform(K, -SLOPE * K, 0, 1, out * K, 12 + out * K * SLOPE);
        paint();
        ctx.restore();
    };
    const wing = (side, out, shade) => {
        const [inner, outer] = [25, 27];
        const turned = (angle, [x, y], [ox, oy]) => [ox + side * (Math.cos(angle) * x + Math.sin(angle) * y), oy - Math.sin(angle) * x + Math.cos(angle) * y];
        const root = [side * 9, 6];
        const elbow = turned(lift, [inner, 0], root);
        const [near, far] = [at => turned(lift, at, root), at => turned(lift + fold - 0.32, at, elbow)];
        const plate = (map, x, lean, long, wide, color) => {
            const at = (along, across_) => map([x + Math.sin(lean) * along + Math.cos(lean) * across_, Math.cos(lean) * along - Math.sin(lean) * across_]);
            const feather = corners([at(-1, -wide), at(-1, wide), at(long * 0.72, wide), at(long, wide * 0.1), at(long * 0.82, -wide)]);
            shape(ctx, feather, dark(color, shade), 1.4);
            shape(ctx, corners([at(1, -wide * 0.2), at(1, -wide), at(long * 0.8, -wide), at(long * 0.9, -wide * 0.2)]), dark(color, shade + 0.24), 0);
        };
        const [metal, blue, gold] = ['#dfeaf7', '#35b3e8', '#ffb52e'];
        across(out, () => {
            // long ones under, from the tip inwards
            for (let i = 5; i >= 0; i--) plate(far, 2 + i * 5, 0.12 + i * 0.17, 25 + i * 1.8, 3.5, i % 2 ? metal : light(metal, 0.4));
            for (let i = 4; i >= 0; i--) plate(near, 2 + i * 5.4, -0.06 + i * 0.05, 19 + i * 1.6, 3.6, i % 2 ? metal : light(metal, 0.4));
            // short ones over them
            for (let i = 4; i >= 0; i--) plate(far, 3 + i * 5.4, 0.14 + i * 0.17, 12.4, 3.4, blue);
            for (let i = 4; i >= 0; i--) plate(near, 2 + i * 5.4, 0, 10.4, 3.5, blue);
            const tip = far([outer, 0]);
            rod(ctx, `M${elbow.join(' ')}L${tip.join(' ')}`, dark(gold, shade), 3.4, 1.5);
            rod(ctx, `M${root.join(' ')}L${elbow.join(' ')}`, dark(gold, shade), 4.4, 1.5);
            // a ram drives the outer arm
            const [from, to] = [near([9, -3.6]), far([7, -3])];
            rod(ctx, `M${from.join(' ')}L${to.join(' ')}`, dark(steel, shade), 1.8, 1.2);
            shape(ctx, circle(...tip, 2.4), dark(red, shade), 1.3);
            shape(ctx, circle(...elbow, 4.4), dark(steel, shade), 1.5);
            shape(ctx, circle(...elbow, 1.7), dark(red, shade), 1);
            shape(ctx, circle(...root, 4.6), dark(steel, shade), 1.5);
        });
    };
    wing(1, -20, 0.16);
    // the frame on the back that both turn in
    across(-18, () => {
        shape(ctx, rounded(-13, -2, 26, 44, 4), gun);
        shape(ctx, 'M-9 8H9M-9 34H9', null, 2, '#8c98b8');
    });
    wing(-1, -20, 0);
}

module.exports = {
    roller_skates: [{
        slot: 'feet', place: 'on_foot', paint: highSkate, frames: SKATE_FRAMES, frames_per_second: 18, plays: 'walking',
    }],
    sprint_spikes: [{ slot: 'leg_links', place: 'on_foot', paint: runningBlade }],
    flywheel: [{
        slot: 'side_panel_torso', place: 'on_torso', paint: flywheel, frames: WHEEL_FRAMES, frames_per_second: 20, plays: 'walking',
    }],
    chrome_breastplate: [{ slot: 'chest_plate', place: 'on_torso', paint: chromePlate }],
    slipstream: [{
        slot: 'back', place: 'behind', paint: wings, frames: WING_FRAMES, frames_per_second: 18, plays: 'walking',
    }],
};
