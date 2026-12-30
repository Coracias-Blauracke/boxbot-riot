// The items of the precision build.
const { Path2D } = require('@napi-rs/canvas');
const { ink, HEAD, TORSO, point, bodyOutline } = require('../robot_base/shell.cjs');
const { dark, light, shape, circle, rounded } = require('../robot_looks/paint.cjs');
const { steel, gun, leather, brass, rod, off, tube, block } = require('./parts.cjs');

// --- Glass Eye: a big one with a blue iris, in a brass socket -------------------------------

function glassEye(ctx) {
    const at = [-9.5, 12.5];
    tube(ctx, 'front', HEAD, at, 9.4, 0, 1.4, dark(brass, 0.35));
    off(ctx, 'front', HEAD, 1.4, () => shape(ctx, circle(...at, 9.4), brass));
    const [x, y] = point(at[0], HEAD[3] + at[1], HEAD[1] + 2.4);
    const ball = circle(x, y, 7);
    shape(ctx, ball, '#ffffff', 0);
    ctx.save();
    ctx.clip(ball);
    shape(ctx, circle(x - 3, y - 2.6, 9.6), null, 5, '#c9d6ea');
    const oval = (radius, color, width) => {
        const drawn = new Path2D();
        drawn.ellipse(x + 2.2, y, radius * 0.86, radius, 0, 0, 2 * Math.PI);
        shape(ctx, drawn, color, width);
    };
    oval(4.9, '#2f8df2', 1.2);
    oval(2.4, ink, 0);
    shape(ctx, circle(x + 0.4, y - 2.4, 1.6), '#ffffff', 0);
    ctx.restore();
    shape(ctx, ball);
}

// --- Spotting Scope: a brass telescope drawn out of the far eye ---------------------------------

function telescope(ctx) {
    const at = [9, 12.5];
    const parts = [[4.2, 0, 8, light(brass, 0.12)], [5.6, 7, 15, brass], [7.2, 14, 22, '#9a4f2c']];
    for (const [radius, from, to, color] of parts) {
        tube(ctx, 'front', HEAD, at, radius, from, to, color);
        const [a, b] = [from + 1.4, to - 1.2].map(out => point(at[0], HEAD[3] + at[1] - radius * 0.5, HEAD[1] + out).join(' '));
        shape(ctx, `M${a}L${b}`, null, 1.3, light(color, 0.5));
        tube(ctx, 'front', HEAD, at, radius + 0.7, to - 1, to, dark(brass, 0.2));
        off(ctx, 'front', HEAD, to, () => shape(ctx, circle(...at, radius + 0.7), brass, 1.2));
    }
    off(ctx, 'front', HEAD, 22, () => {
        shape(ctx, circle(...at, 5.6), '#5fc3f0', 1.2);
        shape(ctx, 'M5.4 13.6L9.6 8.4H12L6.6 15.6Z', '#e6fbff', 0);
    });
}

// --- Exit Wound: an exhaust pipe bent up behind the head ---------------------------------------

function exhaust(ctx) {
    const chrome = '#b7c3d6';
    off(ctx, 'side', HEAD, 0.5, () => {
        shape(ctx, rounded(1.4, 12, 9, 13, 2), gun);
        for (const y of [14.2, 22.8]) shape(ctx, circle(5.9, y, 1), steel, 0);
    });
    const [x, y] = point(-24, HEAD[3] + 18.5, -8.4);
    ctx.save();
    ctx.translate(x, y);
    const pipe = 'M0 0H-5Q-12 0 -12 -7V-24';
    ctx.lineCap = 'butt';
    rod(ctx, pipe, chrome, 7, bodyOutline);
    shape(ctx, 'M0 2.2H-5Q-14.2 2.2 -14.2 -7V-24', null, 2.4, '#7c8aa6');
    shape(ctx, 'M-2 -2H-5Q-10 -2 -10 -7V-14', null, 1.4, '#ffffff');
    shape(ctx, 'M1.4 -5.2V5.2', null, 3.6);
    shape(ctx, 'M1.4 -3.8V3.8', null, 1.4, steel);
    // the end, burnt and cut at a slant
    const end = 'M-16.6 -17H-7.4V-26.4L-16.6 -30.6Z';
    shape(ctx, end, '#5b6488');
    shape(ctx, 'M-15.7 -17.8H-8.2V-20.6H-15.7Z', '#d08a4c', 0);
    const mouth = new Path2D();
    mouth.ellipse(-12, -28.5, 5, 2.3, 0.43, 0, 2 * Math.PI);
    shape(ctx, mouth, '#20243a', 1.3);
    ctx.restore();
}

// --- Hollow Points: a necklace of large cartridges -----------------------------------------------

function cartridges(ctx) {
    const copper = '#d9683a';
    const cartridge = (x, top, shade) => {
        const outline = `M${x - 4} ${top}H${x + 4}V${top + 10}Q${x + 3.8} ${top + 16.6} ${x + 1.6} ${top + 18}H${x - 1.6}`
            + `Q${x - 3.8} ${top + 16.6} ${x - 4} ${top + 10}Z`;
        shape(ctx, outline, dark(copper, shade), 0);
        shape(ctx, `M${x - 4} ${top}H${x + 4}V${top + 10}H${x - 4}Z`, dark(brass, shade), 1.2);
        shape(ctx, `M${x - 1.8} ${top + 3.6}V${top + 8}`, null, 1.5, light(brass, shade ? 0.1 : 0.65));
        shape(ctx, outline);
        shape(ctx, rounded(x - 4.9, top - 1.8, 9.8, 4, 1), dark(brass, shade + 0.15), 1.3);
    };
    for (const [plane, strap, xs, shade] of [
        ['side', 'M0 1.2H25', [6.6, 18.4], 0.3], ['front', 'M-18 1.2H18', [-11.6, 0, 11.6], 0],
    ]) {
        off(ctx, plane, TORSO, 1, () => rod(ctx, strap, dark(leather, shade), 2.6, 1.2));
        off(ctx, plane, TORSO, 2, () => xs.forEach(x => cartridge(x, 2, shade)));
    }
}

// --- Overkill: a ship's cannon on the shoulder ------------------------------------------------------

function cannon(ctx) {
    const [iron, wood] = ['#46506e', '#a8603a'];
    // the carriage, bolted to the side
    block(ctx, 'side', TORSO, 'M-3 20.5V11H3V7.5H25V20.5Z', 0, 8, wood, light(wood, 0.12));
    off(ctx, 'side', TORSO, 8, () => {
        shape(ctx, 'M-2.4 15.8H24.4', null, 1.1);
        for (const x of [1, 21]) shape(ctx, circle(x, 18.2, 1.2), steel, 0.9);
    });
    // the barrel runs from the back to the front, so its rings are seen as the front is
    const at = [-TORSO[0] - 6, 3.5];
    const barrel = (radius, from, to, color) => {
        tube(ctx, 'front', TORSO, at, radius, from, to, color);
        const [a, b] = [from + 1, to - 0.4].map(out => point(at[0] - radius * 0.2, TORSO[3] + at[1] - radius * 0.62, TORSO[1] + out).join(' '));
        shape(ctx, `M${a}L${b}`, null, 1.6, light(color, 0.35));
    };
    const back = -2 * TORSO[1];
    barrel(2.4, back - 13, back - 9.5, iron);
    barrel(8.8, back - 9, back + 7, iron);
    barrel(9.4, back + 7, back + 9, brass);
    barrel(7.6, back + 9, 3, iron);
    barrel(8.2, 3, 5, brass);
    barrel(7, 5, 15, iron);
    barrel(8.6, 15, 19, iron);
    off(ctx, 'front', TORSO, 19, () => {
        shape(ctx, circle(...at, 8.6), '#7a87a8');
        shape(ctx, circle(...at, 5.4), '#151722', 1);
    });
    const [x, y] = point(at[0], TORSO[3] + at[1] - 8, TORSO[1] + back - 3);
    rod(ctx, `M${x} ${y}Q${x - 1} ${y - 6} ${x - 6} ${y - 5}`, '#e8dcc0', 1.5, 1.1);
    shape(ctx, circle(x - 6.4, y - 5, 2.2), '#ff7a2e', 1.1);
    off(ctx, 'side', TORSO, 14, () => {
        shape(ctx, 'M7 -4H11.4V11H7Z', gun, 1.2);
        shape(ctx, circle(9.2, 9.2, 1), steel, 0);
    });
}

module.exports = {
    glass_eye: [{ slot: 'near_eye', place: 'on_head', paint: glassEye }],
    spotting_scope: [{ slot: 'far_eye', place: 'on_head', paint: telescope }],
    exit_wound: [{ slot: 'back_of_head', place: 'on_head', paint: exhaust }],
    hollow_points: [{ slot: 'neck', place: 'on_torso', paint: cartridges }],
    overkill: [{ slot: 'shoulder_top', place: 'in_front', paint: cannon }],
};
