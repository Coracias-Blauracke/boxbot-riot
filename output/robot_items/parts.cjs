// What the items are painted with besides ../robot_looks/paint.cjs.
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

module.exports = { red, yellow, steel, gun, leather, brass, rod, off, tube, block };
