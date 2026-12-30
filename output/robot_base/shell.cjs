// The two boxes every robot is made of, for whatever draws on them.
const ink = '#151722';
const paper = '#e6ebf3';
const side = '#96a6be';
const gold = '#ffbc48';

// The game draws the frame 60 units tall and the foot 22 wide. Four pixels a unit, like
// the weapons, is a whole mipmap step at 1080p; anything between two steps is blurred.
const FRAME = { width: 56, height: 65, world: 60 };
const PIXELS_PER_UNIT = 4;
// In world units, the same on every part. Under one it fades into the floor.
const OUTLINE = 1.55;
// Leaves room for the outline inside the frame.
const FIT = 0.985;
const bodyOutline = OUTLINE * FRAME.height / FRAME.world / FIT;
const frameScale = pixels => pixels * FRAME.world / FRAME.height;

// Half the width, half the depth, the height and where the top is.
const TORSO = [17, 12, 24, 33];
const HEAD = [24, 14, 27.9, -1.55];

// The drawing's units at `scale` pixels each. Call it with the origin in the middle of the frame.
function enterFrame(ctx, scale) {
    ctx.scale(scale * FIT, scale * FIT);
    ctx.translate(0, -27.36);
    ctx.lineJoin = 'round';
}

function polygon(ctx, points, color) {
    ctx.beginPath();
    for (const [x, y] of points) ctx.lineTo(x, y);
    ctx.closePath();
    if (color) {
        ctx.fillStyle = color;
        ctx.fill();
    } else {
        ctx.stroke();
    }
}

// Everything uses one orthographic projection: x runs along the front of a box, z out of it.
const K = Math.SQRT1_2;
const SLOPE = 0.115;
const point = (x, y, z) => [(x + z) * K, y + (z - x) * K * SLOPE];

// Draws in the plane of the front or of the side: x from the middle of the front, or from
// the back edge of the side; y down from the top edge.
function onPlane(ctx, plane, [halfWidth, halfDepth, , y], paint) {
    const front = plane === 'front';
    ctx.save();
    ctx.transform(K, (front ? -1 : 1) * SLOPE * K, 0, 1,
        ...(front ? point(0, y, halfDepth) : point(-halfWidth, y, -halfDepth)));
    paint(ctx);
    ctx.restore();
}

// A box, each shared edge drawn once. `look` recolours it and paints on its planes, under
// the outline.
function shell(ctx, halfWidth, halfDepth, height, y, look = {}) {
    const k = K;
    const project = (x, z) => point(x, y, z);
    const left = project(-halfWidth, -halfDepth);
    const rear = project(halfWidth, -halfDepth);
    const right = project(halfWidth, halfDepth);
    const front = project(-halfWidth, halfDepth);
    const bottom = [front[0], front[1] + height];
    const bevel = ([x, v], sign) => [[x, v + height - 2], [x + sign * 2 * k, v + height]];
    const [l1, l2] = bevel(left, 1);
    const [r1, r2] = bevel(right, -1);
    const silhouette = [left, rear, right, r1, r2, bottom, l2, l1];
    polygon(ctx, [left, rear, right, front], look.top || (y > 0 ? '#c1cddd' : '#ffffff'));
    polygon(ctx, [left, front, bottom, l2, l1], look.side || side);
    polygon(ctx, [front, right, r1, r2, bottom], look.front || paper);
    ctx.save();
    ctx.beginPath();
    for (const corner of silhouette) ctx.lineTo(...corner);
    ctx.clip();
    for (const plane of ['side', 'front']) {
        const paint = look[plane + 'Paint'];
        if (paint) onPlane(ctx, plane, [halfWidth, halfDepth, height, y], paint);
    }
    ctx.restore();
    ctx.strokeStyle = ink;
    ctx.lineWidth = bodyOutline;
    ctx.beginPath();
    ctx.moveTo(...left);
    ctx.lineTo(...front);
    ctx.lineTo(...right);
    ctx.moveTo(...front);
    ctx.lineTo(...bottom);
    ctx.stroke();
    polygon(ctx, silhouette);
}

module.exports = {
    ink, paper, side, gold, FRAME, FIT, PIXELS_PER_UNIT, OUTLINE, bodyOutline, frameScale,
    K, SLOPE, TORSO, HEAD, point, polygon, onPlane, enterFrame, shell,
};
