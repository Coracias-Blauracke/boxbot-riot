// The items of the fire build.
const { Path2D } = require('@napi-rs/canvas');
const { HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, steel, gun, brass, rod, off, tube, block } = require('./parts.cjs');
const orange = '#ff7a2e', pale = '#ffe56b';

// A flame standing at (x, y): its tip leans, its foot stays.
const tongue = (x, y, wide, tall, lean) => `M${x} ${y}C${x - wide * 1.5} ${y} ${x - wide + lean * 0.3} ${y - tall * 0.55} `
    + `${x + lean} ${y - tall}C${x + wide + lean * 0.5} ${y - tall * 0.5} ${x + wide * 1.5} ${y} ${x} ${y}Z`;

// --- Hot Coil: a red-hot stove ring over the whole lid --------------------------------------

function stoveRing(ctx) {
    const bend = value => Math.sign(value) * Math.abs(value) ** 0.6;
    const [turns, steps] = [4, 32];
    // one wire, climbing and closing in as it goes round
    const spot = i => {
        const [angle, gone] = [2 * Math.PI * (i / steps) + Math.PI * 1.25, i / steps / turns];
        const reach = 1 - 0.8 * gone;
        return point(bend(Math.cos(angle)) * 26 * reach, HEAD[3] + 1 - gone * 15, bend(Math.sin(angle)) * 16 * reach);
    };
    const wire = (from, to) => 'M' + Array.from({ length: to - from + 1 }, (_, i) => spot(from + i).map(v => v.toFixed(2)).join(' ')).join('L');
    shape(ctx, corners([point(-24, HEAD[3], -14), point(24, HEAD[3], -14), point(24, HEAD[3], 14), point(-24, HEAD[3], 14)]), dark(gun, 0.4));
    shape(ctx, 'M-8 0L-4 -12H4L8 0Z', dark(gun, 0.4), 0);
    for (let half = 0; half < turns * 2; half++) {
        const line = wire(half * steps / 2, (half + 1) * steps / 2);
        const color = half % 2 ? '#ff4a26' : '#b01f2a';
        rod(ctx, line, color, 2.7, 1.3);
        if (half % 2) shape(ctx, line, null, 0.9, '#ffb884');
    }
}

// --- Dry Grass: a straw hat ------------------------------------------------------------------

function strawHat(ctx) {
    const straw = '#efc75e';
    const [x, y] = point(0, HEAD[3] - 4.4, 0);
    ctx.save();
    ctx.translate(x, y);
    const crown = 'M-14 -3L-12.4 -14Q-11 -20.6 -4 -21H4Q11 -20.6 12.4 -14L14 -3Z';
    shape(ctx, crown, straw, 0);
    ctx.save();
    ctx.clip(new Path2D(crown));
    shape(ctx, 'M-16 -24H-5L-7 0H-16Z', dark(straw, 0.26), 0);
    for (const row of [-17.6, -13.8]) shape(ctx, `M-15 ${row}Q0 ${row + 3} 15 ${row}`, null, 1, dark(straw, 0.45));
    shape(ctx, 'M-16 -10.6Q0 -7 16 -10.6V-3H-16Z', red, 1.2);
    ctx.restore();
    shape(ctx, crown);
    // the brim ends in loose straws
    const edge = [];
    for (let i = 0; i <= 26; i++) {
        const at = Math.PI * i / 26;
        const reach = i % 2 ? 1 : 0.9;
        edge.push([-Math.cos(at) * 31 * reach, Math.sin(at) * 6.6 * reach - 1.4 + (i % 2 ? 0.8 : 0)]);
    }
    const brim = `M-31 -1.4Q-22 -5.4 0 -5.6Q22 -5.4 31 -1.4L${edge.reverse().map(at => at.map(v => v.toFixed(2)).join(' ')).join('L')}Z`;
    shape(ctx, brim, light(straw, 0.18), 0);
    ctx.save();
    ctx.clip(new Path2D(brim));
    shape(ctx, 'M-34 0Q0 4.6 34 0V9H-34Z', dark(straw, 0.22), 0);
    for (let i = -5; i <= 5; i++) shape(ctx, `M${i * 3.4} -2L${i * 5.6} 5`, null, 0.9, dark(straw, 0.45));
    ctx.restore();
    shape(ctx, brim, null, 1.5);
    ctx.restore();
}

// --- Flash Point: a gas burner in the mouth, its flame blue --------------------------------------

const BURNER_FRAMES = 6;

function burner(ctx, frame) {
    const at = [0, 22.4];
    tube(ctx, 'front', HEAD, at, 5.4, 0, 1.6, gun);
    off(ctx, 'front', HEAD, 1.6, () => shape(ctx, circle(...at, 5.4), '#6b7796', 1.4));
    tube(ctx, 'front', HEAD, at, 2.7, 1.6, 8, brass);
    tube(ctx, 'front', HEAD, at, 4.8, 7, 14, steel);
    off(ctx, 'front', HEAD, 14, () => shape(ctx, circle(...at, 4.8), '#24304f', 1.4));
    // the flame goes the way the burner points
    const [x, y] = point(at[0], HEAD[3] + at[1], HEAD[1] + 14);
    const turn = 2 * Math.PI * frame / BURNER_FRAMES;
    const jet = (wide, long, lean) => `M${x} ${y - wide}Q${x + long * 0.45} ${y - wide * 1.35} ${x + long} ${y + lean}`
        + `Q${x + long * 0.45} ${y + wide * 1.35} ${x} ${y + wide}Q${x - 1.6} ${y} ${x} ${y - wide}Z`;
    const long = 15 + Math.sin(turn) * 2;
    const lean = 1 + Math.cos(turn) * 1.1;
    shape(ctx, jet(4.1, long, lean), '#2b7dff', 1.4);
    shape(ctx, jet(2.7, long * 0.68, lean * 0.7), '#6fd0ff', 0);
    shape(ctx, jet(1.4, long * 0.38, 0.4), '#f2fdff', 0);
}

// --- Pyrojoy: a stove door, the fire behind its glass ------------------------------------------------

const STOVE_FRAMES = 8;

function stoveDoor(ctx, frame) {
    const [iron, x] = ['#3d4560', 0.6];
    for (const y of [6, 16]) block(ctx, 'front', TORSO, rounded(x - 15.6, y - 2, 6, 4.6, 1), 0, 3, steel, dark(steel, 0.4));
    block(ctx, 'front', TORSO, rounded(x - 12.8, 1.4, 25.6, 21.4, 3), 0, 3.4, iron, light(iron, 0.22));
    off(ctx, 'front', TORSO, 3.4, () => {
        shape(ctx, rounded(x - 11.2, 2.8, 22.4, 18.6, 2), null, 1, light(iron, 0.3));
        const glass = new Path2D(`M${x - 8.4} 18.6V10Q${x - 8.4} 4.6 ${x} 4.6Q${x + 8.4} 4.6 ${x + 8.4} 10V18.6Z`);
        shape(ctx, glass, '#5c1420', 0);
        ctx.save();
        ctx.clip(glass);
        const turn = 2 * Math.PI * frame / STOVE_FRAMES;
        const fire = (list, color, size) => list.forEach(([at, wide, tall, phase]) => shape(ctx, tongue(x + at, 20, wide * size,
            tall * size + Math.sin(turn + phase) * 1.8, Math.sin(turn + phase + 1) * 1.8), color, 0));
        const flames = [[-5.6, 3.4, 10, 0], [5.4, 3.6, 11, 2.2], [0, 4.6, 14, 4.2]];
        fire(flames, orange, 1);
        fire(flames, pale, 0.52);
        ctx.restore();
        shape(ctx, glass, null, 1.6);
        shape(ctx, `M${x - 8} 18.7H${x + 8}`, null, 2.2);
    });
    off(ctx, 'front', TORSO, 4.4, () => rod(ctx, `M${x + 11.2} 9V15`, brass, 2, 1.2));
}

// --- Firestorm: two propane bottles and the burner they feed ----------------------------------------------

function propane(ctx) {
    const bottle = (x, y, shade) => {
        const color = dark(red, shade);
        const body = `M${x - 9} ${y + 8}Q${x - 9} ${y} ${x} ${y}Q${x + 9} ${y} ${x + 9} ${y + 8}V${y + 38}Q${x + 9} ${y + 43} ${x} ${y + 43}Q${x - 9} ${y + 43} ${x - 9} ${y + 38}Z`;
        shape(ctx, rounded(x - 6.6, y + 39, 13.2, 6.4, 1.4), gun, 1.5);
        shape(ctx, body, color, 0);
        ctx.save();
        ctx.clip(new Path2D(body));
        shape(ctx, `M${x - 10} ${y - 1}H${x - 4.4}V${y + 45}H${x - 10}Z`, dark(color, 0.32), 0);
        shape(ctx, `M${x - 10} ${y + 13}Q${x} ${y + 15.6} ${x + 10} ${y + 13}V${y + 28}Q${x} ${y + 30.6} ${x - 10} ${y + 28}Z`, '#fff1d8', 1.2);
        shape(ctx, `M${x + 5} ${y + 5}V${y + 10}`, null, 1.8, light(color, 0.6));
        ctx.restore();
        shape(ctx, body);
        shape(ctx, tongue(x + 0.4, y + 27.4, 3.4, 10.4, 0.6), orange, 1.1);
        shape(ctx, rounded(x - 3, y - 5, 6, 5.6, 1), brass, 1.4);
    };
    const [far, near] = [[-46, 10], [-28.4, 13]];
    // pipes from both valves meet under the burner
    rod(ctx, `M${far[0]} ${far[1] - 4}V-4Q${far[0]} -8 -42 -8H-32Q${near[0]} -8 ${near[0]} -4V${near[1] - 4}`, steel, 2.8, 1.4);
    rod(ctx, 'M-37.4 -8V-14', steel, 3.4, 1.4);
    shape(ctx, tongue(-37.4, -17, 8.6, 25, -3), '#f0342c');
    shape(ctx, tongue(-37, -17, 6, 17.6, -1.6), orange, 0);
    shape(ctx, tongue(-37, -17, 3.4, 10, -0.6), pale, 0);
    shape(ctx, 'M-46.6 -20H-28.2L-31.6 -12.4H-43.2Z', gun);
    shape(ctx, 'M-43.8 -16.6H-31', null, 1.3, '#8c98b8');
    shape(ctx, 'M-56 40H-14V46H-56Z', gun, 1.4);
    bottle(...far, 0.14);
    bottle(...near, 0);
    // the strap that holds them to the back
    shape(ctx, 'M-55 31.6Q-46 34.4 -37.4 31.6V36.4Q-46 39.2 -55 36.4ZM-37.6 34.6Q-28 37.4 -18 34.6V39.4Q-28 42.2 -37.6 39.4Z', '#46506e', 1.3);
}

module.exports = {
    hot_coil: [{ slot: 'top_cover', place: 'on_head', paint: stoveRing }],
    dry_grass: [{ slot: 'crown', place: 'on_head', paint: strawHat }],
    flash_point: [{ slot: 'lower_face', place: 'on_head', paint: burner, frames: BURNER_FRAMES, frames_per_second: 14 }],
    pyrojoy: [{ slot: 'core', place: 'on_torso', paint: stoveDoor, frames: STOVE_FRAMES, frames_per_second: 10 }],
    firestorm: [{ slot: 'back', place: 'behind', paint: propane }],
};
