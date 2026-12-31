// The items that suit every build.
const { ink, HEAD, TORSO, point } = require('../robot_base/shell.cjs');
const { dark, light, shape, corners, circle, rounded } = require('../robot_looks/paint.cjs');
const { red, yellow, steel, gun, leather, brass, rod, off, tube, block, seated, solid, oval } = require('./parts.cjs');

const lid = point(0, HEAD[3], 0);

// --- Dented Hubcap: a dented hubcap -----------------------------------------------------------

function hubcap(ctx) {
    const [x, y, metal] = [5.6, 9, '#b9c5d8'];
    // the rim is bent in at the top
    const rim = `M${x - 4} ${y - 9.6}L${x + 1.6} ${y - 6.6}L${x + 5.6} ${y - 8.8}A10.4 10.4 0 1 1 ${x - 4} ${y - 9.6}Z`;
    block(ctx, 'front', TORSO, rim, 0, 3, metal, dark(metal, 0.42));
    off(ctx, 'front', TORSO, 3, () => {
        solid(ctx, rim, metal, () => shape(ctx, `M${x + 12} ${y}Q${x + 2} ${y + 8} ${x - 12} ${y + 3}V${y + 12}H${x + 12}Z`, dark(metal, 0.26), 0));
        for (let i = 0; i < 5; i++) {
            const angle = Math.PI / 2 + i * 2 * Math.PI / 5;
            seated(ctx, [x + Math.cos(angle) * 6.6, y + Math.sin(angle) * 6.6], angle, () => shape(ctx, oval(0, 0, 1.3, 2.5), ink, 0));
        }
        shape(ctx, circle(x, y, 3.4), light(metal, 0.5), 1.2);
        shape(ctx, `M${x - 8} ${y - 1}Q${x - 7.6} ${y - 5} ${x - 4.6} ${y - 6.6}`, null, 1.4, '#ffffff');
    });
}

// --- Machined Sights: a ring with cross wires on a hinged arm ---------------------------------

function ringSight(ctx) {
    const [x, y] = [-8.6, 11];
    block(ctx, 'front', HEAD, rounded(x - 10.4, -2, 7, 5.6, 1.2), 0, 3, gun, dark(gun, 0.3));
    off(ctx, 'front', HEAD, 5, () => {
        rod(ctx, `M${x - 7} .8L${x - 5.6} ${y - 5.6}`, steel, 2, 1.2);
        shape(ctx, circle(x - 7, 0.8, 2), brass, 1.1);
        shape(ctx, circle(x, y, 7.6), null, 5);
        shape(ctx, circle(x, y, 7.6), null, 2.2, '#ff8a3c');
        shape(ctx, `M${x - 6.6} ${y}H${x + 6.6}M${x} ${y - 6.6}V${y + 6.6}`, null, 1.1);
        shape(ctx, circle(x, y, 1.6), red, 0.9);
    });
}

// --- Bent Antenna: a television's rabbit ears -------------------------------------------------

function rabbitEars(ctx) {
    seated(ctx, lid, 0, () => {
        rod(ctx, 'M-2 -5L-17 -30', '#dfe8f5', 1.7, 1.2);
        rod(ctx, 'M2 -5L11 -19L23 -17', '#dfe8f5', 1.7, 1.2);
        for (const at of [[-17.4, -30.6], [23.6, -16.8]]) shape(ctx, circle(...at, 2.2), red, 1.2);
        shape(ctx, circle(11, -19, 1.4), '#8290b0', 1);
        const foot = 'M-9 -.4Q-8 -8 0 -8Q8 -8 9 -.4Q0 2.6 -9 -.4Z';
        solid(ctx, foot, '#9a5a38', () => shape(ctx, 'M-10 2V-9H-3Q-6 -5 -5 2Z', dark('#9a5a38', 0.36), 0));
        shape(ctx, 'M1 -5.4H4.4', null, 1.3, brass);
    });
}

// --- Fridge Magnet: a horseshoe magnet on the toe of each shoe --------------------------------

function toeMagnet(ctx) {
    const bow = 'M12.6 -5.6H6.6A5.6 5.6 0 0 0 6.6 5.6H12.6';
    ctx.save();
    ctx.translate(-0.6, 0.6);
    ctx.lineCap = 'butt';
    shape(ctx, 'M13.8 -5.6H6.6A5.6 5.6 0 0 0 6.6 5.6H13.8', null, 6.4);
    shape(ctx, bow, null, 3.8, red);
    shape(ctx, 'M9.4 -5.6H12.6M9.4 5.6H12.6', null, 3.8, '#e6eef8');
    shape(ctx, 'M9 -7.8V-3.4M9 7.8V3.4', null, 1);
    ctx.restore();
}

// --- First Aid Kit: a green box with a white cross --------------------------------------------

function firstAid(ctx) {
    const box = '#2f9e5e';
    off(ctx, 'side', TORSO, 3.4, () => rod(ctx, 'M8 5V2.4Q8 .4 10 .4H16Q18 .4 18 2.4V5', '#dfe8f5', 1.8, 1.2));
    block(ctx, 'side', TORSO, rounded(2.4, 4.4, 21, 16, 2), 0, 6, box, dark(box, 0.4));
    off(ctx, 'side', TORSO, 6, () => {
        shape(ctx, 'M3.4 8H22.6', null, 1, dark(box, 0.45));
        shape(ctx, 'M11 6.6H15V10.6H19V14.6H15V18.6H11V14.6H7V10.6H11Z', '#ffffff', 1.1);
        for (const x of [5.4, 20.4]) shape(ctx, rounded(x - 1.2, 6.4, 2.4, 3.4, 0.5), brass, 0.8);
    });
}

// --- Lunch Money: a tin lunch box hung on a belt ----------------------------------------------

function lunchBox(ctx) {
    const [belt, tin] = ['#6b4a8a', '#3f8fd8'];
    off(ctx, 'side', TORSO, 1.4, () => shape(ctx, 'M-.6 16H26V19.6H-.6Z', dark(belt, 0.35), 1.3));
    off(ctx, 'front', TORSO, 1.4, () => {
        shape(ctx, 'M-18.4 16H18.4V19.6H-18.4Z', belt, 1.3);
        rod(ctx, 'M-4.6 20V16.4Q-4.6 14.6 -2.6 14.6H3.4Q5.4 14.6 5.4 16.4V20', '#dfe8f5', 1.6, 1.1);
    });
    const box = 'M-10.4 30V22.6Q-10.4 18.6 -6 18.6H6.8Q11.2 18.6 11.2 22.6V30Z';
    block(ctx, 'front', TORSO, box, 1.4, 6, tin, dark(tin, 0.4));
    off(ctx, 'front', TORSO, 6, () => {
        shape(ctx, 'M-10.4 24H11.2', null, 1.2);
        shape(ctx, 'M-7.6 21.6Q-7 20.6 -5.4 20.6', null, 1.2, light(tin, 0.6));
        shape(ctx, rounded(-1.4, 22.2, 3.6, 3.8, 0.7), brass, 1);
        for (const x of [-6, 7]) shape(ctx, circle(x, 27.2, 1.5), yellow, 0);
    });
}

// --- Coupon Book: a hat folded from a page of coupons -----------------------------------------

function paperHat(ctx) {
    const paper = '#fff1c4';
    seated(ctx, lid, 0, () => {
        const peak = 'M-22 0L-1 -24L23 -4Z';
        solid(ctx, peak, paper, () => {
            shape(ctx, 'M-24 2L-1 -25L-4 2Z', dark(paper, 0.24), 0);
            ctx.save();
            ctx.setLineDash([2, 1.8]);
            shape(ctx, 'M3 -26V2M13 -22V2', null, 1, dark(paper, 0.6));
            ctx.restore();
            shape(ctx, rounded(5.4, -13.4, 5.6, 5, 0.6), '#ff5f7a', 0);
            shape(ctx, rounded(-3.4, -15, 4.4, 5, 0.6), '#35b0a0', 0);
        });
        // the brim is folded up in front
        const brim = 'M-29 -4.4L-7 -4L29 -8.6L26.8 -.6L-7 4.8L-26.8 .8Z';
        solid(ctx, brim, light(paper, 0.35), () => {
            shape(ctx, 'M-30 -6L-7 -4V6L-30 2Z', dark(paper, 0.16), 0);
            for (const [x, y, color] of [[-1.4, -1.6, '#ff5f7a'], [8, -3, '#35b0a0'], [17.4, -4.4, '#ff9a3c']]) shape(ctx, corners([[x, y - 1], [x + 6, y - 1.9], [x + 6, y + 2.6], [x, y + 3.5]]), color, 0);
        });
        shape(ctx, 'M-7 -4V4.8', null, 1.1);
    });
}

// --- Computer Fan: a processor on its board under a cooler; the fan turns -------------------

const FAN_FRAMES = 6;

function cooler(ctx, frame) {
    const [board, fins] = ['#2f9e6e', '#c3cede'];
    const middle = [HEAD[0], 0, HEAD[2], HEAD[3]];
    // the board lies on the lid
    const spot = (x, z, y) => point(x, HEAD[3] + y, z);
    const slab = y => corners([spot(-19, -10, y), spot(19, -10, y), spot(19, 10, y), spot(-19, 10, y)]);
    shape(ctx, slab(-0.4), dark(board, 0.4));
    shape(ctx, slab(-2), board, 1.3);
    // fins one over another on two pipes, seen from the front
    const [wide, top] = [13, -23.4];
    off(ctx, 'side', [wide, 7, HEAD[2], HEAD[3]], 0, () => shape(ctx, `M0 ${top}H14V-3H0Z`, dark(fins, 0.42), 1.5));
    for (let i = 0; i < 6; i++) off(ctx, 'side', [wide, 7, HEAD[2], HEAD[3]], 0, () => shape(ctx, `M0 ${top + 3 + i * 3}H14`, null, 1));
    const lidOf = [[-wide, -7], [wide, -7], [wide, 7], [-wide, 7]].map(([x, z]) => spot(x, z, top));
    shape(ctx, corners(lidOf), light(fins, 0.5), 1.5);
    for (const x of [-7, 7]) shape(ctx, oval(...spot(x, 0, top), 2, 1.2), '#e08a4a', 1);
    off(ctx, 'front', middle, 7, () => {
        const face = rounded(-wide, top, wide * 2, -3 - top, 1.4);
        shape(ctx, face, '#343b55');
        const [cx, cy, radius] = [0, (top - 3) / 2, 8.8];
        shape(ctx, circle(cx, cy, radius), '#151a30', 1.1);
        for (let i = 0; i < 5; i++) {
            const at = (i + frame / FAN_FRAMES) * 2 * Math.PI / 5;
            const spoke = (angle, reach) => `${cx + Math.cos(at + angle) * reach} ${cy + Math.sin(at + angle) * reach}`;
            shape(ctx, `M${spoke(-0.4, 2)}Q${spoke(-0.2, 5.6)} ${spoke(-0.1, 8)}L${spoke(0.72, 8)}Q${spoke(0.8, 5)} ${spoke(0.6, 2)}Z`, '#ff8a3c', 0);
        }
        shape(ctx, circle(cx, cy, 2.8), '#fff0cf', 1.1);
        for (const [x, y] of [[-10.6, top + 2.4], [10.6, top + 2.4], [-10.6, -5.4], [10.6, -5.4]]) shape(ctx, circle(x, y, 0.9), steel, 0);
    });
}

// --- Long Barrel: slung behind the head -------------------------------------------------------

function slungBarrel(ctx) {
    const [blue, wood] = ['#4a5f8a', '#a8623a'];
    seated(ctx, [-6, -2], 0.72, () => {
        const barrel = 'M-4.6 40V-46H4.6V40Z';
        solid(ctx, barrel, blue, () => {
            shape(ctx, 'M-6 42V-48H-1.8V42Z', dark(blue, 0.42), 0);
            shape(ctx, 'M2.2 -34V40', null, 1.5, light(blue, 0.45));
        });
        // a brake at the muzzle and wood at the other end
        const brake = rounded(-6.8, -53, 13.6, 13.6, 2);
        solid(ctx, brake, '#6b7796', () => shape(ctx, 'M-8 -54H-2.4V-38H-8Z', dark(gun, 0.2), 0));
        for (const y of [-49, -44.4]) shape(ctx, `M-3 ${y}H4.4`, null, 2);
        const grip = rounded(-6.6, 24, 13.2, 20, 3);
        solid(ctx, grip, wood, () => shape(ctx, 'M-8 22H-2.4V46H-8Z', dark(wood, 0.36), 0));
        for (const y of [-27, 20]) shape(ctx, rounded(-6, y, 12, 4, 1), brass, 1.4);
    });
}

// --- Belt Feed: an ammunition box on the shoulder, its belt hangs out -------------------------

function beltFeed(ctx) {
    const [olive, round] = ['#7d8a45', '#ffbf3c'];
    const [x, y, wide, tall] = [-9, -13, 19, 15];
    block(ctx, 'side', TORSO, 'M-2 -.6H12V4Q12 7 9 7H1Q-2 7 -2 4Z', 0, 3.4, gun, dark(gun, 0.3));
    off(ctx, 'side', TORSO, 4, () => rod(ctx, `M${x + 6} ${y}V${y - 3}Q${x + 6} ${y - 4.4} ${x + 7.4} ${y - 4.4}H${x + 12}Q${x + 13.4} ${y - 4.4} ${x + 13.4} ${y - 3}V${y}`, steel, 1.8, 1.2));
    block(ctx, 'side', TORSO, rounded(x, y, wide, tall, 1.4), 0, 7, olive, dark(olive, 0.4));
    off(ctx, 'side', TORSO, 7, () => {
        shape(ctx, `M${x} ${y + 4}H${x + wide}`, null, 1.2);
        shape(ctx, `M${x + 7} ${y + 8}H${x + 16}M${x + 7} ${y + 11}H${x + 13}`, null, 1.5, yellow);
    });
    // cartridges side by side, out of the mouth of the box and down its end
    off(ctx, 'side', TORSO, 8, () => {
        for (let i = 0; i < 6; i++) {
            const at = y + 3.6 + i * 4;
            shape(ctx, `M${x - 6} ${at - 1.8}H${x + 2.4}V${at + 1.8}H${x - 6}L${x - 9.4} ${at}Z`, round, 1.2);
            shape(ctx, `M${x - 6} ${at - 1.8}L${x - 9.4} ${at}L${x - 6} ${at + 1.8}Z`, '#d9603a', 0.9);
        }
        shape(ctx, `M${x - 1.6} ${y + 1.6}V${y + 25.6}`, null, 1.8, dark(steel, 0.4));
    });
}

// --- Jack Stands: an axle stand over each foot -----------------------------------------

function axleStand(ctx) {
    const paint = '#e0483e';
    rod(ctx, 'M0 -6V-14', steel, 3.4, 1.4);
    shape(ctx, 'M-5.4 -17V-13.4Q0 -10.4 5.4 -13.4V-17L3 -15.4H-3Z', '#8c98b8', 1.4);
    for (const side of [-1, 1]) rod(ctx, `M${side * 2.4} -7.6L${side * 9} 6.6`, side < 0 ? dark(paint, 0.3) : paint, 3, 1.4);
    rod(ctx, 'M-6 1H6', dark(paint, 0.14), 2, 1.2);
    shape(ctx, rounded(-5, -10.4, 10, 5, 1.2), paint, 1.4);
    for (const side of [-1, 1]) shape(ctx, rounded(side * 9.4 - 3, 5.4, 6, 3, 1), gun, 1.3);
}

// --- Gyroscope: a toy one on its pin ----------------------------------------------------------

const GYRO_FRAMES = 8;

function toyGyroscope(ctx, frame) {
    const [frameColor, wheel] = ['#ff7a3c', '#3fa0e8'];
    seated(ctx, lid, 0, () => {
        shape(ctx, 'M-8 .4L-2 -14H2L8 .4Q0 3 -8 .4Z', '#8a5bd0');
        shape(ctx, 'M-4.4 -4H4.4', null, 1.2);
    });
    seated(ctx, [lid[0], lid[1] - 14], 0.16, () => {
        const y = -16;
        rod(ctx, `M0 0V${y * 2}`, steel, 1.8, 1.2);
        // the far half of the ring, the wheel, the near half
        const half = (sweep, color) => rod(ctx, `M0 -2.4A15 13.6 0 0 ${sweep} 0 -29.6`, color, 2.2, 1.3);
        half(1, dark(frameColor, 0.35));
        const [across, up, thick] = [12, 3.6, 4.4];
        const rim = `M${-across} ${y - thick / 2}A${across} ${up} 0 0 1 ${across} ${y - thick / 2}V${y + thick / 2}A${across} ${up} 0 0 1 ${-across} ${y + thick / 2}Z`;
        solid(ctx, rim, wheel, () => {
            // marks on the rim run past
            for (let i = 0; i < 8; i++) {
                const angle = (i + frame / GYRO_FRAMES) * Math.PI / 4;
                if (Math.sin(angle) <= 0) continue;
                const x = -Math.cos(angle) * across;
                const low = y + Math.sin(angle) * up;
                shape(ctx, `M${x} ${low - thick / 2}V${low + thick / 2}`, null, 1 + 1.8 * Math.sin(angle), '#ffffff');
            }
        });
        shape(ctx, oval(0, y - thick / 2, across, up), light(wheel, 0.4), 1.3);
        for (let i = 0; i < 4; i++) {
            const angle = (i + frame / GYRO_FRAMES) * Math.PI / 2;
            shape(ctx, oval(Math.cos(angle) * 7, y - thick / 2 + Math.sin(angle) * 2, 1.6, 0.8), dark(wheel, 0.5), 0);
        }
        rod(ctx, `M0 ${y - 3}V-31`, steel, 1.8, 1.2);
        half(0, frameColor);
        shape(ctx, circle(0, -32, 2.6), brass, 1.3);
        shape(ctx, circle(0, -0.6, 2.4), brass, 1.3);
    });
}

// --- Leech Wire: jump leads round the neck ----------------------------------------------------

function jumpLeads(ctx) {
    off(ctx, 'side', TORSO, 1, () => rod(ctx, 'M8 .6Q16 3.4 24.6 1.4', dark(red, 0.3), 2.2, 1.2));
    const lead = (x, lean, color) => {
        off(ctx, 'front', TORSO, 1.4, () => rod(ctx, `M${x - lean * 9} -.6Q${x - lean * 1} 0 ${x} 6`, color, 2.2, 1.2));
        off(ctx, 'front', TORSO, 3, () => seated(ctx, [x, 5], -lean * 0.12, () => {
            // two handles over a pivot, two jaws with teeth under it
            for (const side of [-1, 1]) {
                shape(ctx, `M${side * 0.4} 7.4L${side * 3.6} 9.4Q${side * 5} 13 ${side * 1.2} 17.4L${side * 0.6} 15L${side * 1.6} 13.6L${side * 0.4} 12.4Z`, '#e08a4a', 1.1);
                shape(ctx, `M0 8.6L${side * 1.4} -.6Q${side * 5.4} -2 ${side * 5.4} 1.4L${side * 3.8} 9.4Z`, side < 0 ? dark(color, 0.22) : color, 1.3);
            }
            shape(ctx, circle(0, 8.4, 1.7), steel, 1);
        }));
    };
    lead(-7.4, 1, '#454d70');
    lead(8.4, -1, red);
}

// --- Crash Pad: a striped pillow strapped on --------------------------------------------------

function pillow(ctx) {
    const [linen, stripe] = ['#fff3dc', '#5f9be0'];
    off(ctx, 'side', HEAD, 0.6, () => shape(ctx, 'M-1 10.4H29V15.4H-1Z', '#8a5230', 1.3));
    const [x, y] = point(-24, HEAD[3] + 13, -14);
    seated(ctx, [x - 7, y], 0.06, () => {
        const pad = 'M-7 -18.4Q0 -15.4 7 -18.4Q9.4 -18 8.6 -14.6Q11 0 8.6 14.6Q9.4 18 7 18.4Q0 15.4 -7 18.4Q-9.4 18 -8.6 14.6Q-11.4 0 -8.6 -14.6Q-9.4 -18 -7 -18.4Z';
        solid(ctx, pad, linen, () => {
            for (const at of [-5.6, 0.4, 6.4]) shape(ctx, `M${at} -20Q${at * 1.5} 0 ${at} 20`, null, 2.8, stripe);
            shape(ctx, 'M-12 -20H-6Q-9.4 0 -6 20H-12Z', 'rgba(27, 32, 64, 0.3)', 0);
        });
        shape(ctx, 'M-10.4 -3.4Q0 -1.6 10.4 -2.8V2.4Q0 3.6 -10.4 1.8Z', '#8a5230', 1.3);
    });
}

// --- Training Dummy: a fencing mask -----------------------------------------------------------

function fencingMask(ctx) {
    const [mesh, bib] = ['rgba(52, 62, 96, 0.55)', '#fff3dc'];
    off(ctx, 'side', HEAD, 0.4, () => {
        shape(ctx, 'M0 9H28V13.4H0Z', '#2c3145', 1);
        shape(ctx, 'M22 1H28V28H18Q22 14 22 1Z', dark(bib, 0.3), 1.3);
    });
    const edge = 'M-22 5Q-22 -.4 -15 -.4H15Q22 -.4 22 5V17Q21 24 14 26.4H-14Q-21 24 -22 17Z';
    for (let out = 0.4; out <= 3; out += 0.35) off(ctx, 'front', HEAD, out, () => shape(ctx, edge, null, 4.4));
    off(ctx, 'front', HEAD, 3, () => {
        solid(ctx, edge, mesh, () => {
            for (let i = -12; i < 13; i++) shape(ctx, `M${i * 4 - 14} -2L${i * 4 + 14} 28M${i * 4 + 14} -2L${i * 4 - 14} 28`, null, 0.7, '#aab8d8');
        });
        shape(ctx, edge, null, 4.6);
        shape(ctx, edge, null, 2, '#c3cede');
    });
    // the bib keeps the throat
    block(ctx, 'front', HEAD, 'M-22 19.4Q0 23.4 22 19.4L20 28Q0 34 -20 28Z', 2, 4.6, bib, dark(bib, 0.35));
    off(ctx, 'front', HEAD, 4.6, () => shape(ctx, 'M-19.4 23Q0 27 19.4 23', null, 1.6, red));
}

// --- Knight's Visor: the visor of a knight -------------------------------------------------------

function knightVisor(ctx) {
    const metal = '#b4c1d6';
    const plate = 'M-23 -1.4H20.6V16L13.6 27.6L-1 31.4L-15.4 27.6L-23 16Z';
    // The slits go the other way round, which leaves them out: the eyes look through them.
    const holes = 'M2 6.8V16.4L17.6 15V5.4ZM-18.8 5.4V15L-3.4 16.4V6.8Z';
    for (let out = 0.4; out < 2.6; out += 0.35) off(ctx, 'front', HEAD, out, () => shape(ctx, plate + holes, dark(metal, 0.45), 1.6));
    off(ctx, 'front', HEAD, 2.6, () => {
        solid(ctx, plate + holes, metal, () => {
            shape(ctx, 'M-24 -3H-1V33H-24Z', dark(metal, 0.2), 0);
            shape(ctx, 'M-24 21L0 26L24 21V33H-24Z', dark(metal, 0.36), 0);
        });
        shape(ctx, 'M-1 -1.4V31.4', null, 1.4);
        shape(ctx, 'M.6 3V6', null, 1.4, '#ffffff');
        rod(ctx, 'M-22 1H19.6', brass, 2, 1.2);
        for (const side of [-1, 1]) for (const [x, y] of [[4.6, 19], [9, 18.4], [13.4, 17.8], [6.8, 23], [11, 22]]) shape(ctx, circle(side * x - 1, y, 1.2), ink, 0);
    });
    // it turns on a bolt at the temple
    off(ctx, 'side', HEAD, 1, () => shape(ctx, 'M19 2L29 -1V16L19 11Z', dark(metal, 0.4), 1.4));
    tube(ctx, 'side', HEAD, [20.4, 6.6], 3.4, 1, 3, brass);
    off(ctx, 'side', HEAD, 3, () => shape(ctx, circle(20.4, 6.6, 3.4), brass, 1.3));
}

// --- Magnum Load: one huge cartridge between the teeth ----------------------------------------

function cartridge(ctx) {
    const at = [1, 22];
    off(ctx, 'front', HEAD, 0.3, () => shape(ctx, oval(at[0], at[1], 9, 6.6), '#3a2030', 1.4));
    // its rim is inside the mouth, the bullet out in front
    const length = 26;
    const size = out => out < 15 ? 5.2 : 4.6 * Math.sqrt(Math.max(0, 1 - ((out - 15) / (length - 15)) ** 2));
    const skin = out => out < 13 ? brass : out < 15 ? dark(brass, 0.4) : '#e0743c';
    for (let out = 0; out <= length; out += 0.3) if (size(out) > 0.3) off(ctx, 'front', HEAD, out, () => shape(ctx, circle(...at, size(out) + 0.85), ink, 0));
    for (let out = 0.6; out < length - 0.6; out += 0.3) {
        const radius = size(out + 0.6) - 0.8;
        if (radius <= 0) continue;
        off(ctx, 'front', HEAD, out, () => {
            shape(ctx, circle(...at, radius), dark(skin(out), 0.32), 0);
            shape(ctx, circle(at[0], at[1] - radius * 0.26, radius * 0.74), skin(out), 0);
            shape(ctx, circle(at[0], at[1] - radius * 0.56, radius * 0.2), light(skin(out), 0.6), 0);
        });
    }
}

// --- Emergency Shield: an open umbrella, its handle in the lid --------------------------------

function umbrella(ctx) {
    const [one, other] = ['#ffc83a', '#fff3dc'];
    seated(ctx, lid, 0, () => {
        shape(ctx, 'M-7 .4L-4.4 -5H4.4L7 .4Q0 3 -7 .4Z', '#6b7796', 1.5);
        rod(ctx, 'M0 -4V-46', '#a8623a', 2.6, 1.4);
        const top = -61;
        const ribs = [-34, -21, -7.4, 7.4, 21, 34];
        const hem = x => -33 - (1 - (x / 34) ** 2) * -3;
        const scallop = ribs.slice(1).map((x, i) => `Q${(ribs[i] + x) / 2} ${hem((ribs[i] + x) / 2) - 6} ${x} ${hem(x)}`).join('');
        const canopy = `M${ribs[0]} ${hem(ribs[0])}${scallop}Q32 ${top + 1} 0 ${top}Q-32 ${top + 1} ${ribs[0]} ${hem(ribs[0])}Z`;
        const panel = i => `M${ribs[i]} ${hem(ribs[i]) + 2}Q${ribs[i] * 0.94} ${top + 6} 0 ${top}Q${ribs[i + 1] * 0.94} ${top + 6} ${ribs[i + 1]} ${hem(ribs[i + 1]) + 2}Z`;
        solid(ctx, canopy, one, () => {
            for (let i = 0; i < 5; i++) {
                const color = i % 2 ? other : one;
                shape(ctx, panel(i), i ? color : dark(color, 0.26), 1.2);
            }
            shape(ctx, 'M12 -57Q22 -54 26 -45', null, 2, '#ffffff');
        });
        shape(ctx, `M-1.8 ${top + 1}L0 ${top - 6}L1.8 ${top + 1}Z`, steel, 1.3);
    });
}

// --- Growth Serum: a seedling in a clay pot ---------------------------------------------------

function seedling(ctx) {
    const [clay, leaf] = ['#d9774a', '#5fc23c'];
    seated(ctx, lid, 0, () => {
        rod(ctx, 'M0 -16Q-1 -24 .6 -30', dark(leaf, 0.12), 2.2, 1.3);
        const leafOf = (path, vein, color) => {
            shape(ctx, path, color);
            shape(ctx, vein, null, 1.2, dark(color, 0.4));
        };
        leafOf('M.4 -29Q-4 -42 -19 -38.4Q-17 -26 .4 -29Z', 'M-2 -30.4L-13 -35.6', dark(leaf, 0.2));
        leafOf('M.4 -29Q4 -46 21 -42.4Q19.4 -28 .4 -29Z', 'M3 -31L15 -38.4', leaf);
        const pot = 'M-10.4 -13L-7.6 .4Q0 3.4 7.6 .4L10.4 -13Z';
        solid(ctx, pot, clay, () => shape(ctx, 'M-12 -14H-5L-3 4H-12Z', dark(clay, 0.34), 0));
        shape(ctx, oval(0, -17.4, 11, 2.6), '#5a3a2c', 1.4);
        const rim = 'M-12.4 -17.4Q0 -12.6 12.4 -17.4V-12.4Q0 -7.8 -12.4 -12.4Z';
        solid(ctx, rim, light(clay, 0.12), () => shape(ctx, 'M-13 -19H-6V-8H-13Z', dark(clay, 0.24), 0));
    });
}

// --- Display Case: a glass dome with a gold gear under it -------------------------------------

function displayCase(ctx) {
    const [wood, gold] = ['#8a4a30', '#ffc93c'];
    seated(ctx, lid, 0, () => {
        shape(ctx, 'M-22 -4.6V0Q0 7 22 0V-4.6Z', dark(wood, 0.2));
        shape(ctx, oval(0, -4.6, 22, 4.4), wood);
        shape(ctx, oval(0, -5, 17.6, 3.2), '#7a2f5c', 1.2);
        const dome = 'M-18 -5.4V-19Q-18 -36.6 0 -36.6Q18 -36.6 18 -19V-5.4Q0 -.4 -18 -5.4Z';
        shape(ctx, dome, 'rgba(190, 232, 250, 0.42)', 0);
        rod(ctx, 'M0 -5V-12', steel, 2, 1.2);
        const teeth = 9;
        const cog = corners(Array.from({ length: teeth * 4 }, (_, i) => {
            const angle = (i + 0.5) * Math.PI / (teeth * 2) - Math.PI / 2;
            const reach = i % 4 < 2 ? 11.4 : 8.4;
            return [Math.cos(angle) * reach, -19.4 + Math.sin(angle) * reach];
        }));
        solid(ctx, cog, gold, () => shape(ctx, 'M12 -20Q2 -10 -12 -14V-6H12Z', dark(gold, 0.26), 0));
        shape(ctx, circle(0, -19.4, 3.4), '#7a4a1c', 1.2);
        shape(ctx, dome);
        shape(ctx, 'M-13.6 -12V-19Q-13.6 -29 -6 -31.4', null, 2.6, '#ffffff');
        shape(ctx, 'M13.6 -11V-14', null, 2, '#ffffff');
        shape(ctx, circle(0, -38, 2.6), brass, 1.3);
    });
}

// --- Silver Tongue: a megaphone ---------------------------------------------------------------

function megaphone(ctx) {
    const at = [1, 22];
    const metal = '#cfd9e8';
    const length = 21;
    const size = out => out < 4 ? 3.8 : 3.4 + (out - 4) * 0.37;
    for (let out = 0; out <= length; out += 0.3) off(ctx, 'front', HEAD, out, () => shape(ctx, circle(...at, size(out) + 0.85), ink, 0));
    for (let out = 0.6; out < length; out += 0.3) {
        off(ctx, 'front', HEAD, out, () => {
            const radius = size(out) - 0.8;
            shape(ctx, circle(...at, radius), out < 4 ? dark(red, 0.2) : dark(metal, 0.34), 0);
            if (out >= 4) shape(ctx, circle(at[0], at[1] - radius * 0.24, radius * 0.76), metal, 0);
        });
    }
    off(ctx, 'front', HEAD, length, () => {
        shape(ctx, circle(...at, 9.6), '#eef4fc', 1.5);
        shape(ctx, circle(...at, 7), '#c23a44', 1.2);
        shape(ctx, circle(at[0] - 0.8, at[1] + 0.4, 3.2), '#4a1830', 0);
    });
}

// --- Extra Arm: an arm in a striped sleeve and a glove, its fist up ----------------------------

function sleevedArm(ctx) {
    const [wool, stripe, glove] = ['#2f9e8f', '#fff0cf', '#ffc83a'];
    const [x, y] = [12.6, 11.6];
    // the harness it is sewn to
    off(ctx, 'side', TORSO, 0.8, () => {
        ctx.lineCap = 'butt';
        rod(ctx, `M0 ${y}H24`, light(leather, 0.12), 4, 1.2);
        ctx.lineCap = 'round';
    });
    block(ctx, 'side', TORSO, rounded(x - 8, y - 8.4, 16, 16.8, 3), 0, 3, leather, dark(leather, 0.35));
    off(ctx, 'side', TORSO, 3, () => {
        ctx.save();
        ctx.setLineDash([1.5, 1.6]);
        shape(ctx, rounded(x - 6.2, y - 6.6, 12.4, 13.2, 2), null, 0.9, '#e8b98a');
        ctx.restore();
    });
    const root = point(-TORSO[0] - 4, TORSO[3] + y, -TORSO[1] + x);
    const [elbow, wrist] = [[-40, 47.4], [-42, 27]];
    const limb = (from, to, color, band) => {
        rod(ctx, `M${from.join(' ')}L${to.join(' ')}`, color, 8.6, 1.5);
        const long = Math.hypot(to[0] - from[0], to[1] - from[1]);
        ctx.save();
        ctx.lineCap = 'butt';
        ctx.setLineDash([2.6, 3.4]);
        ctx.lineDashOffset = -3;
        const share = (long - 0.5) / long;
        shape(ctx, `M${from.join(' ')}L${from[0] + (to[0] - from[0]) * share} ${from[1] + (to[1] - from[1]) * share}`, null, 8.6, band);
        ctx.restore();
    };
    limb(root, elbow, dark(wool, 0.26), dark(stripe, 0.26));
    limb(elbow, wrist, wool, stripe);
    seated(ctx, wrist, -0.06, () => {
        const hand = 'M-5 1V-3Q-8.4 -6 -8 -12Q-7.6 -16 -4 -16.4H4Q8 -16 8 -11Q8 -5.4 5 -3V1Z';
        solid(ctx, hand, glove, () => shape(ctx, 'M-10 -18H-5V2H-10Z', dark(glove, 0.24), 0));
        // four fingers folded down, the thumb across them
        for (let i = 0; i < 4; i++) {
            const color = i ? glove : dark(glove, 0.12);
            shape(ctx, rounded(-8.4 + i * 4.2, -17.4 + [1, 0, 0.2, 1.4][i], 4.2, 10, 2), color, 1.2);
        }
        shape(ctx, 'M8 -8.6Q9 -4.4 5.4 -3.2L-2 -3.4Q-4.4 -4 -4 -6Q-3.6 -7.8 -1.4 -7.6L3.4 -7.4Z', light(glove, 0.16), 1.2);
        shape(ctx, rounded(-6.4, -1, 12.8, 5.2, 1.8), stripe, 1.4);
    });
}

// --- Glass Cannon: of clear blue glass, on wheels ---------------------------------------------

function glassCannon(ctx) {
    const [glass, deep, wood] = ['#8fdcff', '#3f9fe0', '#a8623a'];
    const [x, y] = point(-TORSO[0] - 6, TORSO[3] - 1, -TORSO[1] + 6);
    block(ctx, 'side', TORSO, 'M-6 -1.4H20V1.6Q20 4 17 4H-3Q-6 4 -6 1.6Z', 0, 8, wood, dark(wood, 0.36));
    seated(ctx, [x - 1, y - 9], -0.3, () => {
        const barrel = 'M-19 -5.6Q-15.4 -9.4 -9 -8.6L14 -6.4V-8.6H20V8.6H14V6.4L-9 8.6Q-15.4 9.4 -19 5.6Q-20.6 0 -19 -5.6Z';
        shape(ctx, circle(-22, 0, 3.4), glass, 1.4);
        solid(ctx, barrel, glass, () => {
            shape(ctx, 'M-22 2.4Q0 5 22 2.4V12H-22Z', deep, 0);
            shape(ctx, 'M-14 -5.4L10 -3.6', null, 2.4, '#ffffff');
            shape(ctx, 'M-6 -12V12M14 -12V12', null, 1.2, deep);
        });
        shape(ctx, 'M17 -5.4V-1', null, 1.8, '#ffffff');
        shape(ctx, 'M-15 -8L-17 -14', null, 3.4);
        shape(ctx, 'M-15 -8L-17 -14', null, 1.2, '#fff0cf');
    });
    const [wx, wy] = [x - 3, y - 4];
    shape(ctx, circle(wx, wy, 8.2), null, 5.4);
    shape(ctx, circle(wx, wy, 8.2), null, 2.6, brass);
    for (let i = 0; i < 3; i++) {
        const angle = 0.4 + i * Math.PI / 3;
        rod(ctx, `M${wx - Math.cos(angle) * 6.6} ${wy - Math.sin(angle) * 6.6}L${wx + Math.cos(angle) * 6.6} ${wy + Math.sin(angle) * 6.6}`, brass, 1.4, 0.9);
    }
    shape(ctx, circle(wx, wy, 2.6), red, 1.2);
}

// --- Wind-Up Key: a brass wind-up key in the back of the head, it turns ------------------------

const KEY_FRAMES = 12;

function windUpKey(ctx, frame) {
    const seat = [-24, HEAD[3] + 13, -2];
    // Along the key, out of the back; and across it, which turns.
    const turn = Math.PI * frame / KEY_FRAMES;
    const spot = (out, across) => point(seat[0] - out, seat[1] - Math.cos(turn) * across, seat[2] + Math.sin(turn) * across);
    const shown = (from, to, color, width) => rod(ctx, `M${point(seat[0] - from, seat[1], seat[2]).join(' ')}L${point(seat[0] - to, seat[1], seat[2]).join(' ')}`, color, width, 1.5);
    shown(0, 4, gun, 8);
    shown(4, 17, dark(brass, 0.2), 4);
    // Two rings and a bridge. Seen from the edge they are a bar.
    const ring = side => corners(Array.from({ length: 28 }, (_, i) => {
        const angle = i * 2 * Math.PI / 28;
        return spot(23 + Math.cos(angle) * 7.4, side * 9.6 + Math.sin(angle) * 8.4);
    }));
    const sides = Math.sin(turn) > 0 ? [-1, 1] : [1, -1];
    const tone = light(brass, 0.12);
    for (const [i, side] of sides.entries()) {
        shape(ctx, ring(side), null, 7.6);
        shape(ctx, ring(side), null, 4.4, i ? tone : dark(brass, 0.2));
    }
    shape(ctx, circle(...spot(19, 0), 4.2), brass, 1.5);
    shape(ctx, circle(...spot(19, 0), 1.4), light(brass, 0.7), 0);
}

// --- Big Game License: one great tooth on a cord ----------------------------------------------

function toothPendant(ctx) {
    off(ctx, 'side', TORSO, 1, () => rod(ctx, 'M8 -.4Q16 2.4 24.6 1.4', dark(leather, 0.2), 1.8, 1.1));
    off(ctx, 'front', TORSO, 1.4, () => {
        rod(ctx, 'M-14.6 -.4L-.4 7L15 -.4', '#8a5230', 1.8, 1.1);
        for (const [x, y, color] of [[-8, 3, red], [7.4, 3.2, '#35b0a0']]) shape(ctx, circle(x, y, 2), color, 1.1);
    });
    const tooth = 'M-5.4 7.4H5.6Q7.6 15 1.6 25Q-.6 26.4 -.8 24Q-1.4 16 -5.4 7.4Z';
    block(ctx, 'front', TORSO, tooth, 1, 4.6, '#fff3d6', '#c7ab84');
    off(ctx, 'front', TORSO, 4.6, () => {
        solid(ctx, tooth, '#fff3d6', () => shape(ctx, 'M8 6Q6 16 -2 27H10Z', '#e2c79c', 0));
        shape(ctx, 'M-1.4 12Q.8 16 .8 20', null, 1.2, '#ffffff');
        shape(ctx, rounded(-6.4, 4.6, 13, 5, 1.4), brass, 1.3);
    });
}

// --- Black Market Pass: an eye patch ----------------------------------------------------------

function eyePatch(ctx) {
    const [x, y, black] = [9.6, 11, '#2c3048'];
    off(ctx, 'side', HEAD, 0.4, () => shape(ctx, 'M-1 9.6L28.6 17.4', null, 2.6));
    off(ctx, 'front', HEAD, 0.4, () => shape(ctx, `M-24.4 17.4L${x - 4} ${y - 3}M${x + 4} ${y - 3}L23.4 1`, null, 2.6));
    const patch = `M${x - 7.4} ${y - 5.4}Q${x} ${y - 8} ${x + 7.4} ${y - 5.4}Q${x + 8.4} ${y + 4} ${x} ${y + 7.6}Q${x - 8.4} ${y + 4} ${x - 7.4} ${y - 5.4}Z`;
    block(ctx, 'front', HEAD, patch, 0.4, 2, black, black);
    off(ctx, 'front', HEAD, 2, () => {
        ctx.save();
        ctx.setLineDash([1.5, 1.6]);
        shape(ctx, `M${x - 5.4} ${y - 3.6}Q${x} ${y - 5.8} ${x + 5.4} ${y - 3.6}Q${x + 6} ${y + 2.6} ${x} ${y + 5.2}Q${x - 6} ${y + 2.6} ${x - 5.4} ${y - 3.6}Z`, null, 1, '#8c98c0');
        ctx.restore();
    });
}

// --- Phoenix Feathers: a wide fan of tail feathers -----------------------------------------------

function featherFan(ctx) {
    const [x, y] = [-2, 20];
    const feather = (angle, long, wide, color, inner) => seated(ctx, [x, y], angle, () => {
        const vane = `M-1.6 0L${-wide} ${-long * 0.62}Q${-wide * 1.2} ${-long * 0.94} 0 ${-long}Q${wide * 1.2} ${-long * 0.94} ${wide} ${-long * 0.62}L1.6 0Z`;
        solid(ctx, vane, color, () => {
            shape(ctx, `M${-wide * 1.4} 0V${-long}H${-wide * 0.3}V0Z`, dark(color, 0.22), 0);
            shape(ctx, oval(0, -long * 0.78, wide * 0.6, long * 0.13), inner, 1.1);
            shape(ctx, circle(0, -long * 0.77, wide * 0.24), ink, 0);
        });
        shape(ctx, `M0 0V${-long * 0.62}`, null, 1.1);
    });
    // long ones behind, short ones over the gaps
    for (const i of [-4, 4, -3, 3, -2, 2, -1, 1, 0]) feather(i * 0.33 - 0.06, 62 - Math.abs(i) * 1.6, 7.6, i % 2 ? '#f0502e' : '#d8283a', '#ffd34a');
    for (const i of [-3.5, 3.5, -2.5, 2.5, -1.5, 1.5, -0.5, 0.5]) feather(i * 0.33 - 0.06, 43, 6, '#ffb52e', '#fff0a8');
    shape(ctx, circle(x, y, 7), brass);
}

// --- Arsenal Harness: a shoulder harness with a holster on each side --------------------------

function shoulderHarness(ctx) {
    const [hide, holster, metal] = ['#8a4f2e', '#b06a3c', '#46506e'];
    // a pistol's grip stands out of the holster
    const armed = (plane, x, y, turn) => {
        off(ctx, plane, TORSO, 3.4, () => seated(ctx, [x, y], turn, () => {
            shape(ctx, 'M-4.4 -1V-6.4H5V-1Z', metal, 1.4);
            shape(ctx, 'M-4.4 -6.4H1.4L-1.4 -14.4Q-2 -16 -4 -15.4L-8 -14Z', '#d9a05c', 1.4);
        }));
        seatedBlock(plane, x, y, turn);
    };
    const seatedBlock = (plane, x, y, turn) => {
        const [c, s] = [Math.cos(turn), Math.sin(turn)];
        const outline = corners([[-6, -3], [6, -3], [5, 9], [2.6, 14], [-2.6, 14], [-5, 9]].map(([a, b]) => [x + a * c - b * s, y + a * s + b * c]));
        block(ctx, plane, TORSO, outline, 0.6, 5, holster, dark(holster, 0.42));
        off(ctx, plane, TORSO, 5, () => seated(ctx, [x, y], turn, () => {
            shape(ctx, 'M-5.6 1.4H5.6', null, 2.8);
            shape(ctx, 'M-5.6 1.4H5.6', null, 1.1, light(hide, 0.2));
            shape(ctx, circle(0, 1.4, 1.5), brass, 0.9);
        }));
    };
    off(ctx, 'side', TORSO, 0.8, () => rod(ctx, 'M12.6 -.4V6', dark(hide, 0.2), 3.4, 1.3));
    off(ctx, 'front', TORSO, 0.8, () => {
        rod(ctx, 'M-13 -.4L0 9.4L14 -.4M-16.6 11.4L0 9.4L16 11.4', hide, 3.2, 1.3);
        shape(ctx, circle(0, 9.4, 4), brass, 1.3);
        shape(ctx, circle(0, 9.4, 1.8), hide, 1);
    });
    armed('side', 12.6, 10, 0.12);
    armed('front', 14.4, 11.4, -0.12);
}

module.exports = {
    dented_hubcap: [{ slot: 'chest_plate', place: 'on_torso', paint: hubcap }],
    machined_sights: [{ slot: 'near_eye', place: 'on_head', paint: ringSight }],
    bent_antenna: [{ slot: 'crown', place: 'on_head', paint: rabbitEars }],
    fridge_magnet: [{ slot: 'feet', place: 'on_foot', paint: toeMagnet }],
    first_aid_kit: [{ slot: 'side_panel_torso', place: 'on_torso', paint: firstAid }],
    lunch_money: [{ slot: 'waist', place: 'on_torso', paint: lunchBox }],
    coupon_book: [{ slot: 'crown', place: 'on_head', paint: paperHat }],
    computer_fan: [{ slot: 'top_cover', place: 'on_head', paint: cooler, frames: FAN_FRAMES, frames_per_second: 18 }],
    long_barrel: [{ slot: 'behind_head', place: 'behind_head', paint: slungBarrel }],
    belt_feed: [{ slot: 'shoulder_top', place: 'in_front', paint: beltFeed }],
    jack_stands: [{ slot: 'leg_links', place: 'on_foot', paint: axleStand }],
    gyroscope: [{ slot: 'above_head', place: 'on_head', paint: toyGyroscope, frames: GYRO_FRAMES, frames_per_second: 14 }],
    leech_wire: [{ slot: 'neck', place: 'on_torso', paint: jumpLeads }],
    crash_pad: [{ slot: 'back_of_head', place: 'on_head', paint: pillow }],
    training_dummy: [{ slot: 'visor', place: 'on_head', paint: fencingMask }],
    knights_visor: [{ slot: 'visor', place: 'on_head', paint: knightVisor }],
    magnum_load: [{ slot: 'lower_face', place: 'on_head', paint: cartridge }],
    emergency_shield: [{ slot: 'above_head', place: 'on_head', paint: umbrella }],
    growth_serum: [{ slot: 'crown', place: 'on_head', paint: seedling }],
    display_case: [{ slot: 'top_cover', place: 'on_head', paint: displayCase }],
    silver_tongue: [{ slot: 'lower_face', place: 'on_head', paint: megaphone }],
    extra_arm: [{ slot: 'side_panel_torso', place: 'on_torso', paint: sleevedArm }],
    glass_cannon: [{ slot: 'shoulder_top', place: 'in_front', paint: glassCannon }],
    wind_up_key: [{ slot: 'back_of_head', place: 'on_head', paint: windUpKey, frames: KEY_FRAMES, frames_per_second: 10 }],
    big_game_license: [{ slot: 'neck', place: 'on_torso', paint: toothPendant }],
    black_market_pass: [{ slot: 'far_eye', place: 'on_head', paint: eyePatch }],
    phoenix_feathers: [{ slot: 'behind_head', place: 'behind_head', paint: featherFan }],
    arsenal_harness: [{ slot: 'chest_plate', place: 'on_torso', paint: shoulderHarness }],
};
