// What the looks are painted with, in the drawing's units.
const { Path2D } = require('@napi-rs/canvas');
const { ink, bodyOutline } = require('../robot_base/shell.cjs');

function mix(from, to, share) {
    return '#' + [1, 3, 5].map(i => {
        const [a, b] = [from, to].map(hex => parseInt(hex.slice(i, i + 2), 16));
        return Math.round(a * (1 - share) + b * share).toString(16).padStart(2, '0');
    }).join('');
}
const dark = (color, share) => mix(color, '#1b2040', share);
const light = (color, share) => mix(color, '#ffffff', share);

// A width of 0 leaves the outline out, no fill leaves the inside out.
function shape(ctx, outline, fill, width = bodyOutline, stroke = ink) {
    const drawn = typeof outline === 'string' ? new Path2D(outline) : outline;
    if (fill) {
        ctx.fillStyle = fill;
        ctx.fill(drawn);
    }
    if (width) {
        ctx.strokeStyle = stroke;
        ctx.lineWidth = width;
        ctx.stroke(drawn);
    }
}

function corners(points) {
    return 'M' + points.map(point => point.join(' ')).join('L') + 'Z';
}

function circle(x, y, radius) {
    const drawn = new Path2D();
    drawn.arc(x, y, radius, 0, 2 * Math.PI);
    return drawn;
}

function rounded(x, y, width, height, radius) {
    const drawn = new Path2D();
    drawn.roundRect(x, y, width, height, radius);
    return drawn;
}

function star(x, y, radius) {
    return corners(Array.from({ length: 10 }, (_, i) => {
        const angle = -Math.PI / 2 + i * Math.PI / 5;
        const reach = i % 2 ? radius * 0.48 : radius;
        return [x + Math.cos(angle) * reach, y + Math.sin(angle) * reach];
    }));
}

// The colours of a box painted in one colour.
const coat = color => ({ top: light(color, 0.42), side: dark(color, 0.36), front: color });

module.exports = { mix, dark, light, shape, corners, circle, rounded, star, coat };
