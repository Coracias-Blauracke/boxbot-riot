const R = require('./rig.cjs'), { put, at, leg, turned, ctxg, T } = R, { ground, unit, EYES, LEG, HOLE } = require('./gazewing_parts.cjs'), { sin, cos, PI, max, min } = Math;
const FR = require('./gazewing_front.cjs');
const C = [700, 1416], BODY = [560, 1000], ROOT = [540, 930], O = {};
const p0 = (p, f) => [p[0] + (f?.x || 0), p[1] + (f?.y || 0)];
// An eye in its socket. e: look [x,y] in radii, blink 0..1, swell 0..1, gone, grow 0..1 (the next one, under a closed skin).
function eye(k, e) {
    const [x, y, r] = EYES[k - 1], g = ctxg(), s = e.swell || 0; put('ragged' + k, 12);
    const bead = (sc, look, blink, dy = 0) => { at(x, y, { x: -r * .1 * s, y: dy * r, sx: sc, sy: sc }, () => { put('orb' + k, 12 * (1 - s)); if (s > 0) { g.save(); g.globalAlpha = min(1, s * 1.4); put('hot' + k, 0); g.restore(); } at(0, 0, { x: look[0] * r, y: look[1] * r }, () => put('iris' + k, 0)); put('glint' + k, 0);
        if (blink > .02) { g.save(); g.beginPath(); g.moveTo(x - r * 1.3, y - r * 1.3); g.lineTo(x + r * 1.3, y - r * 1.3); const yy = y - r * 1.1 + 2.3 * r * blink; g.lineTo(x + r * 1.3, yy - r * .1); g.quadraticCurveTo(x, yy + r * .25, x - r * 1.3, yy - r * .05); g.closePath(); g.clip(); put('skin' + k, 0); g.restore(); if (blink < .97) { g.save(); g.beginPath(); g.arc(x, y, r * 1.02, 0, 7); g.clip(); g.strokeStyle = R.K.ink; g.lineWidth = 11; g.beginPath(); g.moveTo(x - r * 1.3, yy - r * .05); g.quadraticCurveTo(x, yy + r * .25, x + r * 1.3, yy - r * .1); g.stroke(); g.restore(); } } }); };
    if (e.gone) { put('gone' + k, 0); g.save(); g.globalCompositeOperation = 'destination-out'; g.drawImage(R.K.layers['hole' + k].im, R.K.layers['hole' + k].x, R.K.layers['hole' + k].y); g.restore();
        const q = e.grow || 0, t = R.ease.io(R.clamp((q - .5) / .5)), c = 1 + .62 * t, rim = R.K.path(HOLE(x, y, r, k).map(p => { const dx = p[0] - x, dy = p[1] - y, l = Math.hypot(dx, dy), s = (l * c + (r * 1.2 - l * c) * t) / l; return [x + dx * s, y + dy * s, p[2]]; })); if (q > 0) { g.save(); g.clip(rim); const u = R.clamp(q / .5); bead(.66 + .2 * u + .14 * (c - 1) / .62, [0, 0], 1, 1.25 * (1 - R.ease.out(u))); g.restore(); }
        if (t < .9) { g.lineJoin = 'round'; g.strokeStyle = R.K.ink; g.lineWidth = 10 * (1 - t * .7); g.stroke(rim); } if (e.lid > 0) at(x, y, { y: -r * (1 - e.lid) * .5, sx: .4 + .6 * e.lid, sy: e.lid }, () => put('lid' + k, 12)); return; }
    if (s > 0) at(x, y, { sx: .78 + .22 * s, sy: .78 + .22 * s }, () => put('torn' + k, 10)); bead(1 + .3 * s, e.look || [0, 0], e.blink || 0); at(x, y, { y: -r * .44 * s + r * .16 * (e.blink || 0), r: e.tilt || 0 }, () => put('lid' + k, 18));
}
function creature(p) {
    const body = { x: 0, y: 0, r: 0, ...p.body }, B = q => turned(q, BODY, body), inBody = fn => at(...BODY, body, fn), f = p.feet || O, w = { far: 0, hind: 0, fore: 0, sq: 1, ...p.wing }, h = p.head || O, a = p.abd || [0, 0, 0];
    for (const k of ['f1', 'f2', 'f3']) leg(LEG[k], [k + '_up', k + '_lo'], B(LEG[k][0]), p0(LEG[k][2], f[k]), { mid: () => 0 });
    inBody(() => {
        at(470, 920, { r: w.far }, () => put('far_wing', 0)); at(560, 920, { r: w.hind }, () => { put('hind_wing', 24); eye(2, p.eyes?.[1] || O); });
        at(640, 1050, { r: a[0] }, () => at(760, 1085, { r: a[1] }, () => { at(880, 1130, { r: a[2] }, () => put('ab1', 18)); put('ab2', 18); }) || put('ab3', 18));
        put('under', 16);
    });
    // the legs come from under the rim of the plates
    for (const k of ['n3', 'n2', 'n1']) leg(LEG[k], [k + '_up', k + '_lo'], B(LEG[k][0]), p0(LEG[k][2], f[k]), { mid: () => 0, shade: 8 });
    inBody(() => {
        put('plates', 18); at(500, 930, { r: w.fore }, () => { put('fore_wing', 20); put('edge_limb', 18); eye(1, p.eyes?.[0] || O); }); put('hinge', 14);
        // the neck shares out what the head does, ring by ring
        const JT = [372, 992], share = k => ({ r: (h.r || 0) * k, x: (h.x || 0) * k, y: (h.y || 0) * k }); FR.NECK.forEach((q, i) => at(...JT, share([.25, .5, .78][i]), () => put('neck' + i, 10))); put('fur', 10);
        const c = p.comb || [0, 0], s = p.sting || 0, ax = FR.AX, out = k => ({ x: cos(ax) * s * k, y: sin(ax) * s * k }), gape = p.gape || 0;
        at(...JT, share(1), () => at(330, 985, { x: -40, sx: .93, sy: .93 }, () => {
            at(...FR.FAR, { r: c[1] }, () => put('feeler_far', 0)); put('ring_far', 0); at(104, 1050, { r: gape * .8 }, () => put('jaw_far', 0)); put('cheek', 16); put('maw', 0);
            at(104, 1092, { r: (p.needle || 0) * .5 }, () => { at(0, 0, out(1), () => put('sting', 0)); at(0, 0, out(.5), () => put('sheath1', 6)); at(0, 0, out(.12), () => put('sheath0', 6)); });
            at(206, 1076, { r: -gape }, () => put('jaw', 12)); put('hood', 16); put('ring', 10); at(...FR.SOCKET, { r: c[0] }, () => put('feeler', 8)); put('ring_front', 0);
        }));
    });
}
// An eye on its way: middle at (x,y) of the drawing, looking along angle dir (0 is left).
function loose(x, y, dir, o = {}) {
    const [ex, ey, r] = EYES[0], g = ctxg(), s = o.s || 1, up = 1; at(ex, ey, { x: x - ex, y: y - ey, r: dir, sx: s, sy: s * up }, () => {
        [0, 1, 2].forEach(i => at(ex + r * .6, ey + [-.5, .55, 0][i] * r, { r: o.sway ? o.sway(i) : 0, sx: o.pull ?? 1 }, () => put('strand' + i, 8))); put('hot1', 12); at(0, 0, { x: -r * .10, y: 0 }, () => put('iris1', 0)); put('glint1', 0); at(ex, ey, { r: o.lid || 0, y: o.ly || 0 }, () => put('lid1', 16)); });
}
// the colours of the eyes and of the flesh, as they are on the drawing
const KEEP = [...new Set(['orb1', 'hot1', 'iris1', 'glint1', 'gone1', 'torn1', 'strand0'].flatMap(n => { const im = R.K.layers[n].im, d = im.getContext('2d').getImageData(0, 0, im.width, im.height).data, c = {}; for (let i = 0; i < d.length; i += 4) if (d[i + 3] === 255) { const h = '#' + [d[i], d[i + 1], d[i + 2]].map(v => v.toString(16).padStart(2, '0')).join(''); c[h] = (c[h] || 0) + 1; } return Object.entries(c).sort((a, b) => b[1] - a[1]).slice(0, 5).map(e => e[0]); }))];
module.exports = { KEEP, creature, loose, C, unit, LEG, EYES, BOX: [-350, -280, 2100, 1900] };
