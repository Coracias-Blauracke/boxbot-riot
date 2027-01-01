// Colours and tools of the bosses (concepts/nest.cjs), plus the three shells of the elites.
const K = require('./kit.cjs'), { P, ink, S, ctx, part, fill, line, cut, tube, hull, spike } = K;
// The only two ramps outside plain shell, dark to light. No bright red: it belongs to attack marks.
const FLESH = ['#47201b', '#73342b', '#98493b', '#bb6d58', '#e0a98f'];         // sick flesh, on all four
const BREW = [P.shell_wet_earth, '#8A5229', P.shell_ochre, P.shell_light_sand, P.porcelain]; // what swells and burns
// One dominant shell each. tooth is worn shell: horns, claws, edges.
const SHELL = {
    sand: [P.shell_wet_earth, P.shell_earth, P.shell_sand, P.shell_edge, P.bone],      // Rifthead
    stone: ['#2a2420', P.joints, '#6A6156', P.shell_stone, '#B9AF9A'],            // Hollowmaul
    clay: ['#33211a', P.shell_wet_earth, '#6E4A38', '#8A6049', '#B8946F'],            // Hangbrood
    basalt: ['#1e1a18', '#322c28', '#4d4741', '#736a60', '#ab9f8d'],                     // Rampback
    bleach: ['#43392f', '#6f6353', '#978a76', '#bfb199', '#e0d5bf'],                     // Gazewing
    ochre: ['#32241a', '#553e29', '#7b5d3b', '#a07e4e', '#c6a56f'],                       // Siltmaw
    umber: ['#1f1713', '#35261e', '#4c3729', '#664c39', '#917860'],                        // Brimshell
};
const T = {
    flesh: FLESH, brew: BREW, pale: [FLESH[1], FLESH[3], P.shell_edge, P.bone, P.porcelain], ...SHELL,
    tooth: [P.shell_earth, P.shell_sand, P.shell_edge, P.bone, P.porcelain],
    shade: ['#1c1815', '#2a2420', '#38302a', '#473e36', '#5d5246'],
    dark: ['#1f1916', '#2c231d', '#3a2f27', P.joints, P.shell_earth],
    deep: ['#16110f', '#1f1714', '#2b1e19', '#3b2820', P.shell_wet_earth],
    eye: [P.shell_ochre, P.shell_ochre, P.eye, P.eye, P.shell_light_sand],
};
const CALM = { facet: .9, cell: 120, jit: .12 };
function band(t, t0, t1, uo, ui, front, low, tones, o, inside) {
    const a = [], n = 6;
    for (let i = 0; i <= n; i++) a.push(t.pt(t0 + (t1 - t0) * i / n, uo));
    a[0].push(1); a[n].push(1);
    front.forEach((d, i) => { const k = (i + 1) / (front.length + 1); a.push(t.pt(t1 + d, uo + (ui - uo) * k, 1)); });
    low.forEach((d, i) => a.push(t.pt(t1 + (t0 - t1) * i / (low.length - 1), ui + d, 1)));
    return part(a, tones, { facet: .94, stretch: [2.3, 1, t.at((t0 + t1) / 2).a], ...o }, inside);
}
const claw = (x, y, a, s, tones, o = {}) => spike(x, y, a, 52 * s, 26 * s, 12 * s, tones, { w: 6, ...o });
function limb(pts, tones, o = {}, inside) { const t = tube(pts); part(hull(t, 0, 1, 1, -1, 10), tones, { facet: .9, cell: 40, stretch: [2.6, 1, t.at(.5).a], w: 11, ...o }, inside && (() => inside(t))); return t; }
const cracks = (list, w = 8, col = P.shell_wet_earth, hi = P.bone) => list.forEach(p => { cut(p.map(q => [q[0] + 3, q[1] + 5]), w * .6, hi); cut(p, w, col); });
// The thickened edge a plate ends in. Call it inside a part, along that part's own edge.
function lip(pts, w, light, dark = ink, inner = 6) { line(pts, w * 2 + inner * 2, dark); line(pts, w * 2, light); }
function feeler(p, n, tones, w = 8) {
    const t = tube(p);
    for (let i = n - 1; i >= 0; i--) { const a = i / n, b = (i + 1.25) / n; part([t.pt(a, .6, 1), t.pt((a + b) / 2, .75), t.pt(b, 1.15, 1), t.pt(b + .012, 0), t.pt(b, -1.15, 1), t.pt((a + b) / 2, -.75), t.pt(a, -.6, 1)], tones, { k: i, facet: .6, cell: 16, R: 10, w, cast: 6 }); }
}
const ring = (x, y, rx, ry, n = 12, a0 = 0, rot = 0) => Array.from({ length: n }, (_, i) => { const a = a0 + i * 2 * Math.PI / n, u = Math.cos(a) * rx, v = Math.sin(a) * ry; return [x + u * Math.cos(rot) - v * Math.sin(rot), y + u * Math.sin(rot) + v * Math.cos(rot)]; });
// A heavier contour round the whole animal than between its parts.
function finish(cv, r = 9) {
    const o = require('@napi-rs/canvas').createCanvas(cv.width, cv.height), g = o.getContext('2d');
    for (let i = 0; i < 24; i++) g.drawImage(cv, r * Math.cos(i * Math.PI / 12), r * Math.sin(i * Math.PI / 12));
    g.globalCompositeOperation = 'source-in'; g.fillStyle = ink; g.fillRect(0, 0, o.width, o.height); g.globalCompositeOperation = 'source-over'; g.drawImage(cv, 0, 0);
    return o;
}
// Each joint of a feeler is a layer of its own: name0 at the root.
const roots = {};
function joints(p, n, tones, w, name) { const t = tube(p); roots[name] = Array.from({ length: n }, (_, i) => t.pt(i / n, 0));
    for (let i = n - 1; i >= 0; i--) { const a = i / n, b = (i + 1.25) / n; K.layer(name + i); part([t.pt(a, .7, 1), t.pt((a + b) / 2, .8), t.pt(b, 1.12, 1), t.pt(b + .012, 0), t.pt(b, -1.12, 1), t.pt((a + b) / 2, -.8), t.pt(a, -.7, 1)], tones, { R: 10, w, cast: 0 }); } }
module.exports = { joints, roots, ...K, T, FLESH, BREW, SHELL, CALM, band, claw, limb, cracks, lip, feeler, ring, finish };
// Cuts a real hole, so the floor shows through.
module.exports.punch = pts => { const c = ctx(); c.save(); c.globalCompositeOperation = 'destination-out'; c.fill(K.path(pts)); c.restore(); };
// Points given along an axis: f(length, side).
module.exports.frame = (x, y, a) => (l, s, k) => { const q = [x + Math.cos(a) * l - Math.sin(a) * s, y + Math.sin(a) * l + Math.cos(a) * s]; if (k) q.push(1); return q; };
