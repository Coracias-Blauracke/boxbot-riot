// The items that belong to two builds.
const { ink, HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, leather, brass, rod, off, block, seated, solid } = require('./parts.cjs');

// --- Duct Tape: a roll of silver tape round each wrist, a strip round each shoe ---------------

const tape = '#aeb9cc';

function wristRoll(ctx) {
    // the wrist goes through the cardboard core
    shape(ctx, 'M-6.2 2.6Q0 .4 5 2V8.6Q-.4 10.4 -6.2 9Z', tape, 0);
    shape(ctx, 'M-6.2 2.6L-2.6 2V9.4L-6.2 9Z', dark(tape, 0.32), 0);
    shape(ctx, 'M1.6 3.4V8.6', null, 1.2, light(tape, 0.7));
    shape(ctx, 'M-6.2 2.6Q0 .4 5 2V8.6Q-.4 10.4 -6.2 9Z', null, 1.3);
    shape(ctx, 'M-6.2 2.6Q0 .4 5 2Q0 4.4 -6.2 2.6Z', '#c98a4a', 1);
    // its loose end
    shape(ctx, 'M4.6 4.6L8.6 5.6L7.8 7.2L8.8 8.8L4.6 8.6Z', light(tape, 0.3), 1.1);
}

function shoeStrip(ctx) {
    const strip = 'M-4.6 -6.6L1 -7.4L4.6 6.4L-1.6 7.2Z';
    solid(ctx, strip, tape, () => shape(ctx, 'M-6 -8H-2.6L.4 8H-4Z', dark(tape, 0.28), 0), 1.2);
    shape(ctx, 'M.4 -4.4L2.6 4.4', null, 1, light(tape, 0.7));
}

// --- Iron Gauntlet: a knight's, clenched, standing on its cuff --------------------------------

function gauntlet(ctx) {
    const iron = '#a9b6cb';
    seated(ctx, point(18.6, HEAD[3], 6), 0.1, () => {
        const cuff = 'M-9.4 .4L-5.8 -10H5.8L9.4 .4Q0 3.4 -9.4 .4Z';
        solid(ctx, cuff, iron, () => {
            shape(ctx, 'M-10 3V-11H-3L-5 3Z', dark(iron, 0.36), 0);
            shape(ctx, 'M2.6 -9L4.4 -2', null, 1.6, light(iron, 0.7));
        });
        rod(ctx, 'M-9 .3Q0 3.2 9 .3', brass, 1.8, 1.2);
        const back = rounded(-7.4, -21, 14.8, 12.4, 3);
        solid(ctx, back, iron, () => {
            shape(ctx, 'M-9 -23H-3.6V-6H-9Z', dark(iron, 0.36), 0);
            shape(ctx, 'M-9 -14Q0 -10.8 9 -14', null, 1.3);
        });
        for (let i = 3; i >= 0; i--) {
            const x = -8 + i * 4;
            shape(ctx, rounded(x, -27.4 + (i === 0 || i === 3 ? 1 : 0), 4, 10, 1.8), i ? light(iron, 0.3) : dark(iron, 0.2), 1.3);
            shape(ctx, circle(x + 2, -20.4, 0.8), brass, 0);
        }
        shape(ctx, 'M-6 -10.4H6', null, 2.2, brass);
    });
}

// --- Battering Ram: the iron head of a siege ram ----------------------------------------------

function ramHead(ctx) {
    const [iron, horn] = ['#66718f', '#e0a85c'];
    for (const side of [-1, 1]) {
        // out of the brow, round and forward again to a point
        const at = (angle, reach) => [side * (10.4 + Math.cos(angle) * reach), -4 + Math.sin(angle) * reach];
        const steps = Array.from({ length: 21 }, (_, i) => i / 20);
        const [from, to] = [-2.6, 2.5];
        const curl = corners([...steps.map(t => at(from + (to - from) * t, 9.4 - t * 1.6)), ...steps.reverse().map(t => at(from + (to - from) * t, 3 + t * 4))]);
        block(ctx, 'front', HEAD, curl, 1, 5, horn, dark(horn, 0.45));
        off(ctx, 'front', HEAD, 5, () => {
            for (const t of [0.24, 0.42, 0.6, 0.76]) {
                const angle = from + (to - from) * t;
                shape(ctx, `M${at(angle, 4.4 + t * 3).join(' ')}L${at(angle, 8.4 - t * 1.6).join(' ')}`, null, 1.1, dark(horn, 0.5));
            }
        });
    }
    const face = 'M-6.8 -11.4Q0 -15 6.8 -11.4L6 -2L4 5Q0 8.6 -4 5L-6 -2Z';
    block(ctx, 'front', HEAD, face, 1, 7, iron, dark(iron, 0.45));
    off(ctx, 'front', HEAD, 7, () => {
        shape(ctx, 'M-3.6 -11.4Q0 -12.8 3.6 -11.4L1.8 1H-1.8Z', light(iron, 0.35), 0);
        for (const side of [-1, 1]) {
            shape(ctx, `M${side * 5.4} -6.4L${side * 2.2} -4.4L${side * 5} -3Z`, yellow, 0.9);
            shape(ctx, `M${side * 2.6} 2.4L${side * 1} 4`, null, 1.3);
        }
    });
}

// --- Ice Pack: a rubber ice bag with a screw cap, on a strap ----------------------------------

function iceBag(ctx) {
    const [x, y, rubber] = [15, 12, '#4fa4f0'];
    off(ctx, 'side', HEAD, 0.6, () => shape(ctx, `M${x - 3} -1H${x + 3}V29H${x - 3}Z`, '#e0483e', 1.3));
    // gathered under its cap, heavy with ice at the bottom
    const bag = `M${x - 4} ${y - 5}Q${x - 5} ${y - 1} ${x - 9} ${y + 1}Q${x - 13.4} ${y + 6} ${x - 9.4} ${y + 11.4}Q${x - 5} ${y + 15} ${x} ${y + 13.4}`
        + `Q${x + 6} ${y + 15} ${x + 9.8} ${y + 11}Q${x + 13} ${y + 5} ${x + 9} ${y + 1}Q${x + 5} ${y - 1} ${x + 4} ${y - 5}Z`;
    block(ctx, 'side', HEAD, bag, 1, 5, rubber, dark(rubber, 0.4));
    off(ctx, 'side', HEAD, 5, () => {
        solid(ctx, bag, rubber, () => shape(ctx, `M${x - 14} ${y - 6}H${x - 5}Q${x - 8} ${y + 8} ${x - 3} ${y + 16}H${x - 14}Z`, dark(rubber, 0.28), 0));
        for (const [cx, cy, turn] of [[x - 3.4, y + 8.4, 0.3], [x + 4.6, y + 5.6, -0.4]]) {
            seated(ctx, [cx, cy], turn, () => shape(ctx, rounded(-3.2, -3.2, 6.4, 6.4, 1.2), '#e4f6ff', 1));
        }
        shape(ctx, `M${x - 1.6} ${y - 4}L${x - 2.6} ${y}M${x + 1.6} ${y - 4}L${x + 2.6} ${y - .6}`, null, 1);
    });
    block(ctx, 'side', HEAD, rounded(x - 5.4, y - 9.6, 10.8, 5.6, 1.4), 1, 7, '#eef4fc', '#93a2c0');
    off(ctx, 'side', HEAD, 7, () => {
        for (const at of [-2.4, 0, 2.4]) shape(ctx, `M${x + at} ${y - 8.4}V${y - 5.2}`, null, 1, '#7c8bab');
    });
}

// --- Butcher's Apron: leather, with a pocket and stains ---------------------------------------

function apron(ctx) {
    const [hide, stain] = ['#b56b3c', '#c01f2e'];
    off(ctx, 'side', TORSO, 0.8, () => rod(ctx, 'M0 12.6H25', dark(leather, 0.1), 1.8, 1.1));
    off(ctx, 'front', TORSO, 0.8, () => {
        rod(ctx, 'M-17 12.6H16.4', leather, 1.8, 1.1);
        rod(ctx, 'M-6.6 3L-9.4 -.4M7.8 3L10.6 -.4', leather, 1.8, 1.1);
    });
    const outline = 'M-7.6 2H8.8L10.4 9Q13.6 10 13.8 13.4V26.4Q.6 30.6 -12.6 26.4V13.4Q-12.4 10 -9.2 9Z';
    block(ctx, 'front', TORSO, outline, 0.8, 2.4, hide, dark(hide, 0.45));
    off(ctx, 'front', TORSO, 2.4, () => {
        solid(ctx, outline, hide, () => {
            shape(ctx, 'M4 1Q5.4 6 9 5.6Q8.4 9.4 11 10L14 8V0H4Z', stain, 0);
            shape(ctx, 'M-14 20Q-9 17.6 -7.4 21.4Q-3.6 22 -4.4 25.4Q-1 27 -1.6 32H-14Z', stain, 0);
            shape(ctx, 'M-5.4 3.6H6.6', null, 1, light(hide, 0.4));
        });
        // a knife's handle looks out of the pocket
        shape(ctx, rounded(3.6, 9.6, 3.6, 8, 1.4), '#2f3654', 1.2);
        shape(ctx, 'M-4.6 14.6H9.8V20.6Q9.8 22.6 7.8 22.6H-2.6Q-4.6 22.6 -4.6 20.6Z', dark(hide, 0.22), 1.3);
        shape(ctx, 'M-3 16.6H8.2', null, 0.9, light(hide, 0.3));
        for (const [x, y, size] of [[-6, 7.4, 1.3], [-8, 13, 1], [0.4, 9.6, 1.2]]) shape(ctx, circle(x, y, size), stain, 0);
    });
}

// --- Diverse Effect: a headband that holds four vials -----------------------------------------

function vialBand(ctx) {
    const [band, vials] = ['#4b3b66', ['#ff4a3c', '#3fa8ff', '#6fdc3a', '#ffd43a']];
    off(ctx, 'side', [HEAD[0], HEAD[1] + 0.8, ...HEAD.slice(2)], 0.8, () => shape(ctx, 'M0 -.4H29V4.6H0Z', dark(band, 0.35), 1.3));
    off(ctx, 'front', [HEAD[0] + 0.8, ...HEAD.slice(1)], 0.8, () => shape(ctx, 'M-24.8 -.4H24.8V4.6H-24.8Z', band, 1.3));
    off(ctx, 'front', HEAD, 2.6, () => vials.forEach((color, i) => {
        const x = -16.4 + i * 11;
        const glass = rounded(x - 3.4, -10, 6.8, 16.4, 3.2);
        solid(ctx, glass, '#e4f4f8', () => {
            shape(ctx, `M${x - 4} -5.4H${x + 4}V8H${x - 4}Z`, color, 0);
            shape(ctx, `M${x - 4} -5.4H${x - 1.6}V8H${x - 4}Z`, dark(color, 0.3), 0);
        });
        shape(ctx, `M${x + 1.5} -7V-1.4`, null, 1.3, '#ffffff');
        shape(ctx, rounded(x - 3, -12.4, 6, 4, 1), '#c98a4a', 1.2);
        // the loop it sits in
        shape(ctx, rounded(x - 4.4, 0.4, 8.8, 3.6, 0.8), light(band, 0.25), 1.2);
    }));
}

// --- Fresh Point: a brass pencil sharpener with a pencil in it --------------------------------

function sharpener(ctx) {
    off(ctx, 'side', HEAD, 0.4, () => shape(ctx, rounded(-6, 8, 13, 8, 1.6), gun, 1.4));
    const [x, y] = point(-24, HEAD[3] + 12, -14);
    seated(ctx, [x - 9, y + 2], -0.2, () => {
        const pencil = 'M-4.2 -4V-33H4.2V-4Z';
        solid(ctx, pencil, yellow, () => {
            shape(ctx, 'M-5 0V-34H-1.6V0Z', dark(yellow, 0.3), 0);
            shape(ctx, 'M1.8 0V-34H5V0Z', light(yellow, 0.5), 0);
        });
        shape(ctx, 'M-4.2 -38V-41.6Q-4.2 -44.6 0 -44.6Q4.2 -44.6 4.2 -41.6V-38Z', '#ff7f9c', 1.5);
        shape(ctx, 'M-4.6 -32.4H4.6V-38H-4.6Z', '#c3cede', 1.4);
        shape(ctx, 'M-4 -35.2H4', null, 1);
        // a shaving comes out beside the blade
        shape(ctx, 'M-8 0Q-15 -3 -17 2.6Q-13.4 1.6 -14.6 6Q-11 3.4 -8 6.6Z', '#f0c890', 1.3);
        const wedge = 'M-10.4 -7H10.4L8 -1Q7 5 8.6 11.4H-8.6Q-7 5 -8 -1Z';
        solid(ctx, wedge, brass, () => {
            shape(ctx, 'M-12 -8H-5L-4 13H-12Z', dark(brass, 0.36), 0);
            shape(ctx, 'M-10 -5.6H10', null, 1.6, light(brass, 0.6));
        });
        shape(ctx, corners([[-3.6, -3], [6, -4], [6.6, 9.4], [-1.6, 9.4]]), '#dfe8f5', 1.3);
        shape(ctx, circle(2.2, 2.6, 2.1), gun, 1);
    });
}

// --- Straight Razor: a barber's belt pouch with an open razor ---------------------------------

function razor(ctx) {
    const [belt, pouch] = ['#7a4630', '#2f7f9c'];
    off(ctx, 'side', TORSO, 1.4, () => shape(ctx, 'M-.6 17.4H26V22H-.6Z', dark(belt, 0.35), 1.3));
    off(ctx, 'front', TORSO, 1.4, () => {
        shape(ctx, 'M-18.4 17.4H18.4V22H-18.4Z', belt, 1.3);
        shape(ctx, rounded(8.4, 16.2, 7, 7, 1.2), brass, 1.2);
        shape(ctx, rounded(10.4, 18.2, 3, 3, 0.4), belt, 0.9);
    });
    const x = -4.6;
    off(ctx, 'front', TORSO, 4, () => {
        // the blade one way, its handle the other
        seated(ctx, [x, 17], -0.98, () => {
            shape(ctx, 'M-2.4 2V-14Q-2.4 -17.4 0 -17.4Q2.4 -17.4 2.4 -14V2Z', '#fff0d2', 1.3);
            shape(ctx, circle(0, -13.4, 0.8), brass, 0);
        });
        seated(ctx, [x, 17], 0.62, () => {
            const blade = 'M-1.6 2V-4.4L-3.4 -6.4V-18.6H4.6V-7Q4.4 -5 1.8 -4.4V2Z';
            solid(ctx, blade, '#c6d2e4', () => shape(ctx, 'M1.6 -20H6V-5H1.6Z', '#ffffff', 0));
            shape(ctx, 'M1.4 -17.6V-7', null, 0.8, '#7c8bab');
        });
    });
    block(ctx, 'front', TORSO, `M${x - 7.4} 15.4H${x + 7.4}V25Q${x + 7.4} 28 ${x + 4.4} 28H${x - 4.4}Q${x - 7.4} 28 ${x - 7.4} 25Z`, 1.4, 6, pouch, dark(pouch, 0.4));
    off(ctx, 'front', TORSO, 6, () => {
        shape(ctx, `M${x - 7.4} 15.4H${x + 7.4}V19Q${x} 23.4 ${x - 7.4} 19Z`, light(pouch, 0.16), 1.2);
        shape(ctx, circle(x, 20.6, 1.5), brass, 1);
    });
}

// --- Spark Plug: screwed into the lid, sparks jump at its tip ---------------------------------

const PLUG_FRAMES = 6;

function sparkPlug(ctx, frame) {
    seated(ctx, point(0, HEAD[3], 0), 0, () => {
        ctx.scale(0.88, 0.88);
        const steelwork = (outline, line) => solid(ctx, outline, '#b4c0d4', () => {
            shape(ctx, line, dark(steel, 0.42), 0);
        });
        steelwork('M-6 .8V-7H6V.8Q0 2.6 -6 .8Z', 'M-7 3V-8H-2.4V3Z');
        for (const y of [-1.6, -4.4]) shape(ctx, `M-6 ${y - 0.4}Q0 ${y + 1.6} 6 ${y - 0.4}`, null, 1.1);
        // the nut
        steelwork('M-12.4 -7L-13.4 -8V-14.6L-12.4 -15.6H12.4L13.4 -14.6V-8L12.4 -7Q0 -4.6 -12.4 -7Z', 'M-14 -4V-17H-6V-4Z');
        shape(ctx, 'M-6 -6V-15.4M6 -6V-15.4', null, 1.2);
        shape(ctx, 'M-2.6 -13V-8.6', null, 1.8, '#ffffff');
        steelwork('M-8.4 -15.6V-20H8.4V-15.6Z', 'M-9 -15V-21H-3.6V-15Z');
        const china = 'M-7 -20L-5.6 -24.4H-7.4V-27.4H-5.2V-29.4H-7V-32.4H-4.8V-34.4H-6.4V-37.4H-4V-43H4V-37.4H6.4V-34.4H4.8V-32.4H7V-29.4H5.2V-27.4H7.4V-24.4H5.6L7 -20Z';
        solid(ctx, china, '#fff6e6', () => {
            shape(ctx, 'M-9 -18V-45H-2.4V-18Z', '#bdbfce', 0);
            shape(ctx, 'M-9 -20.4H9V-23.4H-9Z', '#3f86e8', 0);
        });
        shape(ctx, 'M-2.6 -43V-48H2.6V-43Z', '#b4c0d4', 1.4);
        shape(ctx, rounded(-4.4, -53, 8.8, 5.6, 1.8), brass, 1.5);
        // two sparks a frame, never where they were
        const lots = [[-2.5, 0.2], [-1.2, 2.8], [-1.9, -0.4], [-2.9, -0.9], [-1.5, 0.5], [-2.2, -0.1]];
        for (const [i, angle] of lots[frame].entries()) {
            const at = (along, across) => `${Math.cos(angle) * along - Math.sin(angle) * across} ${-50.4 + Math.sin(angle) * along + Math.cos(angle) * across}`;
            const long = i ? 13 : 17;
            rod(ctx, `M${at(5.6, 0)}L${at(long * 0.62, 3)}L${at(long * 0.72, -2.2)}L${at(long, 0.6)}`, '#ffe95c', 1.7, 1.1);
        }
    });
}

// --- Road Flares: a lit one in a bracket ------------------------------------------------------

const FLARE_FRAMES = 6;

function flare(ctx, frame) {
    seated(ctx, point(-19.4, HEAD[3], -6), 0, () => {
        shape(ctx, 'M-6.4 0L-4.4 -5.4H4.4L6.4 0Q0 2 -6.4 0Z', '#6b7796', 1.4);
    });
    const [x, y] = point(-19.4, HEAD[3] - 3, -6);
    seated(ctx, [x, y], -0.32, () => {
        const flame = (wide, tall, lean, color) => shape(ctx, `M${-wide} -25Q${-wide * 1.5} ${-25 - tall * 0.4} ${lean} ${-25 - tall}Q${wide * 1.5} ${-25 - tall * 0.4} ${wide} -25Q0 -22 ${-wide} -25Z`, color, color === '#ff4f7a' ? 1.5 : 0);
        const tall = [18, 21, 17, 20, 16, 19][frame];
        const lean = [-2, 1, 3, 0, -3, 2][frame];
        for (const [i, turn] of [-1, 0.9].entries()) {
            const angle = -Math.PI / 2 + turn + 0.24 * Math.sin((frame + i * 2) * Math.PI / 3);
            const reach = 9 + (frame + i * 3) % 6 * 1.4;
            shape(ctx, circle(Math.cos(angle) * reach, -28 + Math.sin(angle) * reach, 1.7), '#ffd76a', 1.1);
        }
        flame(6, tall, lean, '#ff4f7a');
        flame(4, tall * 0.68, lean * 0.7, '#ffc06a');
        flame(2.4, tall * 0.4, lean * 0.4, '#ffffff');
        const stick = 'M-4 2V-25H4V2Q0 4 -4 2Z';
        solid(ctx, stick, red, () => {
            shape(ctx, 'M-5 5V-27H-1.4V5Z', dark(red, 0.36), 0);
            shape(ctx, 'M-5 -9H5V-15H-5Z', '#fff3da', 1);
            shape(ctx, 'M-5 -21.4H5V-27H-5Z', '#4a4256', 1);
        });
        shape(ctx, rounded(-5.4, -5, 10.8, 4.4, 1.2), '#8290b0', 1.4);
    });
}

// --- Overflowing Toxins: a round flask that boils over ----------------------------------------

function boilingFlask(ctx) {
    const [toxin, foam] = ['#58c832', '#b6f56a'];
    block(ctx, 'side', TORSO, 'M-1 -1H12V4Q12 7 9 7H2Q-1 7 -1 4Z', 0, 3.4, gun, dark(gun, 0.3));
    const [x, y] = point(-TORSO[0] - 5, TORSO[3] + 3, -TORSO[1] + 4);
    seated(ctx, [x, y], -0.24, () => {
        const glass = 'M-3.8 -30V-20.4A11.4 11.4 0 1 0 3.8 -20.4V-30Z';
        solid(ctx, glass, '#d9f3f2', () => {
            shape(ctx, 'M-13 -14.4Q-6 -17 0 -14.4Q6 -12 13 -14.4V4H-13Z', toxin, 0);
            shape(ctx, 'M-13 -14.4L-7 -16Q-9 -6 -4 4H-13Z', dark(toxin, 0.32), 0);
            shape(ctx, 'M-3 -32H3V-20H-3Z', foam, 0);
            for (const [cx, cy, size] of [[2, -7, 1.8], [6, -10, 1.3], [-2, -3.6, 1.2]]) shape(ctx, circle(cx, cy, size), foam, 0);
        });
        shape(ctx, 'M5.4 -17Q8.4 -15 8.6 -11.4', null, 1.8, '#ffffff');
        // foam over the lip and down the outside
        const froth = 'M-6.4 -28Q-10.6 -31.6 -6.4 -35Q-6 -40.4 -.6 -38.6Q4 -42 6.4 -36.6Q10.6 -34 7 -29.4Q6 -27 3 -28Q-1 -26.6 -3 -28Q-3.4 -22 -6 -18.4Q-6.6 -14 -9.4 -15.4Q-11.6 -17.6 -8.8 -21Q-7 -24 -6.4 -28Z';
        solid(ctx, froth, foam, () => shape(ctx, 'M-14 -42H-5Q-7 -34 -3 -31Q-6 -24 -8 -12H-14Z', dark(foam, 0.24), 0));
        for (const [cx, cy, size] of [[1, -34.6, 1.7], [4, -32, 1.2], [-3, -32, 1.1]]) shape(ctx, circle(cx, cy, size), null, 1, dark(foam, 0.5));
        rod(ctx, 'M-8 -1.4Q0 2 8 -1.4', '#8290b0', 2.4, 1.3);
    });
}

// --- Pressure Cooker: its lid on the head, with a whistling valve -----------------------------

function cookerLid(ctx) {
    const [metal, knob] = ['#bcc8da', '#33395a'];
    seated(ctx, point(0, HEAD[3], 0), 0, () => {
        // the long handle it is locked by
        shape(ctx, 'M-22 -6L-42 -7.6Q-45.4 -7.4 -45.4 -4.4Q-45.4 -1.6 -42 -1.4L-22 1Z', knob, 1.5);
        shape(ctx, 'M-41 -5.2L-28 -4.2', null, 1.3, light(knob, 0.4));
        // steam
        shape(ctx, 'M11 -27Q6.4 -29 9 -33Q8.6 -38 13.6 -37.4Q17 -42 21 -38Q27 -39 26.4 -34Q29.6 -30 24.6 -28.4Q21 -25.6 18 -27.4Q14 -25 11 -27Z', '#f4f8ff', 1.5);
        shape(ctx, 'M13 -31.4Q14 -34 17 -33.4M20.4 -30.6Q23 -30 23.6 -32.4', null, 1.2, '#a9b8d2');
        shape(ctx, 'M15.4 -22V-27.6H20.4V-22Z', '#f4f8ff', 1.3);
        const lid = 'M-28.4 -.6Q-27 -9 -14 -12.4Q0 -15 14 -12.4Q27 -9 28.4 -.6Q0 7.6 -28.4 -.6Z';
        solid(ctx, lid, metal, () => {
            shape(ctx, 'M-30 4V-15H-13Q-20 -8 -17 6Z', dark(metal, 0.36), 0);
            shape(ctx, 'M6 -10.4Q17 -8.6 20.6 -4.4', null, 2.4, '#ffffff');
        });
        rod(ctx, 'M-28.4 -.6Q0 7.6 28.4 -.6', light(metal, 0.25), 3, 1.4);
        shape(ctx, rounded(-6, -15.4, 9, 4, 1.2), dark(metal, 0.3), 1.3);
        shape(ctx, rounded(-9.6, -21.6, 16.2, 7, 3), red, 1.5);
        shape(ctx, 'M-6 -19.4H2', null, 1.5, light(red, 0.55));
        shape(ctx, 'M15.6 -11V-17H20.4V-10Z', dark(metal, 0.2), 1.3);
        shape(ctx, rounded(12.8, -23, 10.4, 7, 1.8), brass, 1.5);
        shape(ctx, 'M14 -19.6H22', null, 1.1);
    });
}

// --- Parking Meter: its post stands in the lid ------------------------------------------------

function parkingMeter(ctx) {
    const [paint, dial] = ['#2f8f9a', '#fff3d6'];
    seated(ctx, point(0, HEAD[3], 0), 0, () => {
        shape(ctx, 'M-8 .4L-5.4 -4.6H5.4L8 .4Q0 3 -8 .4Z', '#6b7796', 1.5);
        shape(ctx, 'M-2.8 -4V-20H2.8V-4Z', '#a9b6cb', 1.5);
        shape(ctx, 'M-1.4 -5V-19', null, 1.4, dark(steel, 0.42));
        const body = 'M-11 -24V-41Q-11 -54 0 -54Q11 -54 11 -41V-24L8 -19.6H-8Z';
        solid(ctx, body, paint, () => {
            shape(ctx, 'M-12 -18V-56H-4Q-7.4 -50 -7 -40V-18Z', dark(paint, 0.36), 0);
            shape(ctx, 'M8.4 -45Q8 -49.6 4.4 -51', null, 1.7, light(paint, 0.6));
        });
        // the dial shows the time that is left
        solid(ctx, 'M-7.4 -38.4V-41Q-7.4 -49.6 .4 -49.6Q8 -49.6 8 -41V-38.4Z', dial, () => {
            shape(ctx, 'M.4 -38.4L-8 -47V-37H.4Z', red, 0);
        }, 1.3);
        shape(ctx, 'M.4 -38.8L4.4 -45.4', null, 1.5);
        shape(ctx, rounded(-5.4, -35.4, 11.6, 5, 1.2), brass, 1.2);
        shape(ctx, 'M.4 -34.4V-31.4', null, 1.8);
        shape(ctx, circle(0.4, -25.2, 3), steel, 1.2);
        shape(ctx, 'M.4 -27.6V-22.8', null, 1.4);
    });
}

// --- Universal Doubler: a jeweller's double loupe ---------------------------------------------

function doubleLoupe(ctx) {
    const [x, y] = [9.6, 11.2];
    // hinged on the edge of the lid, clear of the forehead
    block(ctx, 'front', HEAD, rounded(x + 5.4, -2.4, 7.4, 6, 1.4), 0, 2.4, gun, dark(gun, 0.3));
    const lens = (out, radius, tint) => {
        const ring = circle(x, y, radius);
        for (let at = out; at <= out + 2.2; at += 0.35) off(ctx, 'front', HEAD, at, () => shape(ctx, ring, null, 4.8));
        for (let at = out + 0.5; at < out + 2.2; at += 0.35) off(ctx, 'front', HEAD, at, () => shape(ctx, ring, null, 2.2, dark(brass, 0.4)));
        off(ctx, 'front', HEAD, out + 2.2, () => {
            shape(ctx, circle(x, y, radius), tint, 0);
            shape(ctx, ring, null, 4.8);
            shape(ctx, ring, null, 2.2, brass);
        });
    };
    const arm = out => {
        const [a, b] = [point(x + 9, HEAD[3] + 0.6, HEAD[1] + out), point(x + 5.4, HEAD[3] + y - 5.4, HEAD[1] + out)];
        rod(ctx, `M${a.join(' ')}L${b.join(' ')}`, brass, 1.8, 1.2);
    };
    arm(2.4);
    lens(2, 7, '#a9dcf4');
    off(ctx, 'front', HEAD, 4.2, () => {
        shape(ctx, circle(x + 0.4, y + 0.2, 4), ink, 0);
        shape(ctx, circle(x + 1.8, y - 1.4, 1.5), '#ffffff', 0);
    });
    const [a, b] = [point(x + 9, HEAD[3] + 0.6, HEAD[1] + 2.4), point(x + 9, HEAD[3] + 0.6, HEAD[1] + 11)];
    rod(ctx, `M${a.join(' ')}L${b.join(' ')}`, brass, 1.8, 1.2);
    arm(11);
    lens(9.6, 5.6, 'rgba(150, 225, 255, 0.55)');
    off(ctx, 'front', HEAD, 11.8, () => shape(ctx, `M${x - 3.4} ${y}Q${x - 3} ${y - 3} ${x - 0.4} ${y - 3.6}`, null, 1.5, '#ffffff'));
}

module.exports = {
    duct_tape: [
        { slot: 'hands', place: 'on_hand', paint: wristRoll },
        { slot: 'feet', place: 'on_foot', paint: shoeStrip },
    ],
    iron_gauntlet: [{ slot: 'front_corner', place: 'on_head', paint: gauntlet }],
    battering_ram: [{ slot: 'forehead', place: 'on_head', paint: ramHead }],
    ice_pack: [{ slot: 'temple', place: 'on_head', paint: iceBag }],
    butchers_apron: [{ slot: 'core', place: 'on_torso', paint: apron }],
    diverse_effect: [{ slot: 'forehead', place: 'on_head', paint: vialBand }],
    fresh_point: [{ slot: 'back_of_head', place: 'on_head', paint: sharpener }],
    straight_razor: [{ slot: 'waist', place: 'on_torso', paint: razor }],
    spark_plug: [{ slot: 'above_head', place: 'on_head', paint: sparkPlug, frames: PLUG_FRAMES, frames_per_second: 10 }],
    road_flares: [{ slot: 'rear_corner', place: 'on_head', paint: flare, frames: FLARE_FRAMES, frames_per_second: 12 }],
    overflowing_toxins: [{ slot: 'shoulder_top', place: 'in_front', paint: boilingFlask }],
    pressure_cooker: [{ slot: 'top_cover', place: 'on_head', paint: cookerLid }],
    parking_meter: [{ slot: 'above_head', place: 'on_head', paint: parkingMeter }],
    universal_doubler: [{ slot: 'far_eye', place: 'on_head', paint: doubleLoupe }],
};
