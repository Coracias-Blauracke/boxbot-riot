// The items of the piercing build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, SLOPE, HEAD, TORSO, point, onPlane, bodyOutline } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, brass, rod, off } = require('./parts.cjs');

// --- Waxed Rounds: a candle melted onto the front corner -----------------------------------

const wax = '#f3b64c';

function candle(ctx, frame) {
    const [x, y] = point(19.5, HEAD[3], 11);
    ctx.save();
    ctx.translate(x, y);
    const body = 'M-5 -12V-.5Q-7 .6 -7.4 2Q-7 3.6 -5.6 3.2V7.4A1.7 1.7 0 0 0 -2.2 7.4V3.4H.2V10.6A1.8 1.8 0 0 0 3.8 10.6'
        + 'V2.6Q5.6 2.4 5.6 1.2Q5.6 0 5 -.8V-12Z';
    shape(ctx, body, wax, 0);
    shape(ctx, 'M-5 -12H-1.8V3H-5.6V7.4H-6L-7.4 2Z', dark(wax, 0.24), 0);
    shape(ctx, body);
    const top = new Path2D();
    top.ellipse(0, -12, 5, 1.5, 0, 0, 2 * Math.PI);
    shape(ctx, top, light(wax, 0.55), 1.3);
    shape(ctx, 'M0 -12V-15', null, 1.4);
    // A flame leans on its wick; the tip goes farthest.
    const turn = 2 * Math.PI * frame / CANDLE_FRAMES;
    const [lean, reach] = [Math.sin(turn) * 1.9, 10.5 + Math.sin(turn * 2 + 1) * 1.5];
    const flame = (wide, tall) => `M0 -13.4C${-wide * 1.5} -13.6 ${-wide + lean * 0.3} ${-13.4 - tall * 0.55} `
        + `${lean} ${-13.4 - tall}C${wide + lean * 0.5} ${-13.4 - tall * 0.5} ${wide * 1.5} -13.6 0 -13.4Z`;
    shape(ctx, flame(4.6, reach), '#ff7a2e', 1.4);
    shape(ctx, flame(2.5, reach * 0.6), '#ffe56b', 0);
    ctx.restore();
}
const CANDLE_FRAMES = 8;

// --- Railgun Coil: copper wire wound round the waist --------------------------------------

const copper = '#ec7a42';

function coil(ctx) {
    const [wide, deep] = [TORSO[0] + 2, TORSO[1] + 2];
    // Every turn climbs a little on its way round and bends over the corner.
    const [turns, pitch, climb] = [5, 3.4, 1.2];
    const spot = (y, x, z) => point(x, y - climb * (x + wide + z + deep) / (wide + deep) / 2, z).join(' ');
    for (let i = turns - 1; i >= 0; i--) {
        const y = TORSO[3] + 10.4 + i * pitch;
        const near = `${spot(y, -wide, deep - 5)}Q${spot(y, -wide, deep)}`;
        rod(ctx, `M${spot(y, -wide, -deep)}L${near} ${spot(y, -wide + 4, deep)}L${spot(y, wide, deep)}`, copper, 2.5, 1.1);
        shape(ctx, `M${spot(y, -wide, -deep)}L${spot(y, -wide, deep - 5)}`, null, 2.5, '#b04a35');
        for (const [from, to] of [[-13, -2], [2, 4]]) {
            shape(ctx, `M${spot(y - 0.5, from, deep)}L${spot(y - 0.5, to, deep)}`, null, 1, '#ffe0b8');
        }
    }
    // the ends of the wire, each under a cap on a post
    for (const [x, end, color] of [[-7, 9.4, red], [9.5, 9.4, '#3b8ff0']]) {
        const face = (out, paint) => off(ctx, 'front', TORSO, out, paint);
        face(2, () => rod(ctx, `M${x} 4.6V${end}`, copper, 3, 1.25));
        for (let out = 0; out < 5; out += 0.4) face(out, () => shape(ctx, circle(x, 4.6, 4.3 + bodyOutline / 2), ink, 0));
        for (let out = 0.6; out < 5; out += 0.4) face(out, () => shape(ctx, circle(x, 4.6, 4.3 - bodyOutline / 2), dark(color, 0.4), 0));
        face(5, () => {
            shape(ctx, circle(x, 4.6, 4.3), color);
            shape(ctx, circle(x, 4.6, 1.7), '#ffe08a', 1);
        });
    }
}

// --- Clean Exit: a cleaning rod clipped to the back edge of the head ------------------------

function cleaningRod(ctx) {
    const wood = '#a8603a';
    onPlane(ctx, 'side', HEAD, () => {
        for (const y of [4, 15]) shape(ctx, rounded(-6.4, y - 2, 11, 4, 1.4), gun, 1.3);
    });
    ctx.save();
    ctx.translate(point(-24, 0, -14)[0] - 2.6, 0);
    rod(ctx, 'M0 19V-10', steel, 2.2, 1.4);
    shape(ctx, 'M-2.2 18H2.2L3.8 22V27Q3.8 30 0 30Q-3.8 30 -3.8 27V22Z', wood);
    shape(ctx, 'M-1.6 22V27', null, 1.3, light(wood, 0.35));
    // Bristles in a spiral round a twisted wire: every other turn sticks out less.
    rod(ctx, 'M0 -9V-31.5', light(brass, 0.5), 1.8, 1.2);
    shape(ctx, 'M-2.4 -11.5H2.4V-7H-2.4Z', gun, 1.3);
    const teeth = Array.from({ length: 8 }, (_, i) => [i < 7 ? 6.6 : 4.6, -12 - i * 2.4]);
    const edge = side => teeth.flatMap(([reach, y]) =>
        [[side * (reach - 2), y], [side * reach, y - 0.6 - side * 0.6], [side * (reach - 2), y - 2]]);
    const brush = corners([...edge(-1), ...edge(1).reverse()]);
    shape(ctx, brush, brass, 1.4);
    for (const [reach, y] of teeth) shape(ctx, `M${1.6 - reach} ${y}L${reach - 1.6} ${y - 1.8}`, null, 0.9, dark(brass, 0.45));
    ctx.restore();
    onPlane(ctx, 'side', HEAD, () => {
        for (const y of [4, 15]) shape(ctx, rounded(-6.4, y - 2, 6, 4, 1.4), '#6b7796', 1.3);
    });
}

// --- Dead End: the road sign, bolted to the forehead ------------------------------------------

function deadEnd(ctx) {
    const x = -2;
    off(ctx, 'front', HEAD, 1, () => {
        rod(ctx, `M${x} 5V-6`, steel, 2.6, 1.4);
        shape(ctx, rounded(x - 4.6, 2, 9.2, 5.6, 1.6), gun, 1.4);
        for (const side of [-2.6, 2.6]) shape(ctx, circle(x + side, 4.8, 0.9), steel, 0);
        shape(ctx, rounded(x - 12.5, -26, 25, 21.5, 2.8), '#ffffff');
        shape(ctx, rounded(x - 10.4, -23.9, 20.8, 17.3, 1.5), '#2466d8', 0);
        shape(ctx, `M${x - 2.9} -6.6V-18H${x + 2.9}V-6.6Z`, '#ffffff', 0);
        shape(ctx, rounded(x - 8.4, -22.3, 16.8, 6.6, 0.6), '#ffffff', 0);
        shape(ctx, rounded(x - 7.2, -21.2, 14.4, 4.4, 0.3), red, 0);
    });
}

// --- Return Stroke: a weathervane, half a turn to a shot ------------------------------------------

const VANE_FRAMES = 16;

function weathervane(ctx, frame) {
    const [x, y] = point(-3, HEAD[3], 1);
    const angle = 2 * Math.PI * frame / VANE_FRAMES;
    const [along, away] = [Math.cos(angle), Math.sin(angle)];
    ctx.save();
    ctx.translate(x, y);
    shape(ctx, 'M-5.4 -.2L-2.2 -5H2.2L5.4 -.2Q0 1.4 -5.4 -.2Z', '#6b7796', 1.4);
    rod(ctx, 'M0 -4V-34', steel, 2.4, 1.4);
    shape(ctx, circle(0, -15, 3.2), yellow, 1.4);
    // The arrow is a standing plate turned round the mast: `u` along it, `w` through it.
    const at = (u, v, w) => [u * along - w * away, -32 + v + (u * away + w * along) * SLOPE];
    const plate = (points, color, thick = 1) => {
        const layers = [-1, -0.5, 0, 0.5, 1].map(w => w * thick * (away > 0 ? -1 : 1) * (along < 0 ? -1 : 1));
        for (const w of layers) shape(ctx, corners(points.map(([u, v]) => at(u, v, w))), ink, bodyOutline * 1.9);
        for (const w of layers) shape(ctx, corners(points.map(([u, v]) => at(u, v, w))), dark(color, 0.4), 0.3, dark(color, 0.4));
        shape(ctx, corners(points.map(([u, v]) => at(u, v, layers[4]))), color, 0);
    };
    const parts = [
        [21, () => plate([[10, -7.5], [25, 0], [10, 7.5], [13, 0]], yellow)],
        [0, () => plate([[-19, -1.2], [13, -1.2], [13, 1.2], [-19, 1.2]], steel)],
        [-21, () => plate([[-24, -7.5], [-13, -7.5], [-9, 0], [-13, 7.5], [-24, 7.5], [-19.5, 0]], red)],
    ];
    parts.sort((a, b) => a[0] * away - b[0] * away).forEach(([, paint]) => paint());
    shape(ctx, circle(0, -32, 3), steel, 1.4);
    shape(ctx, 'M-1.8 -35L0 -41L1.8 -35Z', yellow, 1.4);
    ctx.restore();
}

module.exports = {
    waxed_rounds: [{
        slot: 'front_corner', place: 'on_head', paint: candle, frames: CANDLE_FRAMES, frames_per_second: 10,
    }],
    railgun_coil: [{ slot: 'waist', place: 'on_torso', paint: coil }],
    clean_exit: [{ slot: 'rear_corner', place: 'on_head', paint: cleaningRod }],
    dead_end: [{ slot: 'forehead', place: 'on_head', paint: deadEnd }],
    return_stroke: [{
        slot: 'above_head', place: 'on_head', paint: weathervane,
        // Actor.ATTACK_SHOWN is half a second.
        frames: VANE_FRAMES, frames_per_second: VANE_FRAMES, plays: 'attacking',
    }],
};
