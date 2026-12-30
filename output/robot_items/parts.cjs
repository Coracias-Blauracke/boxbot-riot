// What the items are painted with besides ../robot_looks/paint.cjs.
const { Path2D } = require('@napi-rs/canvas');
const { ink, onPlane, bodyOutline } = require('../robot_base/shell.cjs');
const { shape, circle } = require('../robot_looks/paint.cjs');
const red = '#e8443c', yellow = '#ffc83a', steel = '#c3cede', gun = '#4a5470', leather = '#5a3c2c', brass = '#f0b83c';

// Dark first and a colour over it: a line with an outline of its own.
function rod(ctx, line, color, width, outline) {
    shape(ctx, line, null, width + outline * 2);
    shape(ctx, line, null, width, color);
}

// Draws in a plane `out` units in front of the front of a box, or of its side.
function off(ctx, plane, box, out, paint) {
    const [width, depth, ...rest] = box;
    onPlane(ctx, plane, plane === 'front' ? [width, depth + out, ...rest] : [width + out, depth, ...rest], paint);
}

// A round thing standing out of a plane, without its face.
function tube(ctx, plane, box, [x, y], radius, from, to, color) {
    const ring = (out, size, fill) => off(ctx, plane, box, out, () => shape(ctx, circle(x, y, size), fill, 0));
    for (let out = from; out <= to; out += 0.35) ring(out, radius + bodyOutline / 2, ink);
    for (let out = from + 0.6; out < to; out += 0.35) ring(out, radius - bodyOutline / 2, color);
}

// A flat thing with a thickness: its outline from one distance to another, face last.
function block(ctx, plane, box, outline, from, to, color, edge) {
    for (let out = from; out <= to; out += 0.35) off(ctx, plane, box, out, () => shape(ctx, outline, ink));
    for (let out = from + 0.6; out < to; out += 0.35) off(ctx, plane, box, out, () => shape(ctx, outline, edge, 0));
    off(ctx, plane, box, to, () => shape(ctx, outline, color));
}

// A drop hanging from (x, y).
const drip = (x, y, size) => `M${x} ${y}Q${x + size * 1.2} ${y + size * 1.6} ${x + size} ${y + size * 2.4}A${size} ${size} 0 0 1 ${x - size} ${y + size * 2.4}`
    + `Q${x - size * 1.2} ${y + size * 1.6} ${x} ${y}Z`;

// Draws round (x, y), turned.
function seated(ctx, [x, y], turn, paint) {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(turn);
    paint();
    ctx.restore();
}

// A body and what is painted on it, which stays inside its outline.
function solid(ctx, outline, color, inside, width = bodyOutline) {
    const drawn = typeof outline === 'string' ? new Path2D(outline) : outline;
    shape(ctx, drawn, color, 0);
    ctx.save();
    ctx.clip(drawn);
    inside();
    ctx.restore();
    shape(ctx, drawn, null, width);
}

function oval(x, y, across, up) {
    const drawn = new Path2D();
    drawn.ellipse(x, y, across, up, 0, 0, 2 * Math.PI);
    return drawn;
}

module.exports = { red, yellow, steel, gun, leather, brass, rod, off, tube, block, drip, seated, solid, oval };
