// Three other heads for Brimshell, all in the finish of the legs. HEAD=A, B or C; without it the head stays as it was.
const K = require('./kit.cjs'), N = require('./nest.cjs'), { P, ink, T, ctx, part, fill, line, cut, tube } = N, { sin, cos, PI } = Math;
const RAW = ['#4e2a20', '#74402f', '#9a5a43', '#bd7a5c'];
module.exports = (kind, H, { m, UM, FIN, TAR, glow, SHINE, spr, one }) => {
    const c = (p, w, col, h) => cut(m(p), w, col, h), lt = UM[4], edge = P.shell_edge;
    const eye = (e, [x, y], q, tilt = 0) => { part(m(e), T.eye, { facet: 0, R: 50, w: 10, cast: 0 }); const a = cos(tilt), b = sin(tilt), f = (u, v) => [x + u * a - v * b, y + u * b + v * a, 1]; fill(m([f(-36 * q, -8), f(36 * q, -8), f(36 * q, 9), f(-36 * q, 9)]), ink); c([[x + 20 * q, y + 24 * q], [x + 34 * q, y + 20 * q], [x + 42 * q, y + 8 * q]], 8 * q, P.porcelain); };
    const EY = [[[[18, 62, 1], [56, 8], [150, -18, 1], [156, 38], [96, 78]], [94, 32], 1], [[[-24, 62, 1], [-58, 8], [-134, -14, 1], [-140, 34], [-88, 74]], [-86, 30], .88]];
    const skullBase = () => part(m([[-126, -90], [-60, -144], [60, -152], [150, -104], [182, -4], [146, 92], [64, 134, 1], [0, 108], [-58, 134, 1], [-140, 78], [-158, -4]]), UM, { ...FIN, R: 74, dome: .9, w: 13, cast: 18, lift: .04 }, () => { c([[-52, 98], [0, 78], [52, 98]], 12, T.umber[0]); c([[158, 20], [150, 60], [118, 96]], 14, lt); c([[-144, 30], [-128, 62], [-100, 90]], 10, lt); });
    // A lipped edge like the rim of the basin: ink, then one light band.
    const lipped = (p, w = 11) => { line(m(p), w * 2 + 22, ink); line(m(p), w * 2, edge); line(m(p).map(q => [q[0] + 2, q[1] + 4]), w * .7, UM[2]); };
    // A spur grown out of the shell: no line at its root, bone only at the point.
    const spur = (p, r, tones = UM) => { const t = tube(m(p).map((q, i) => [q[0], q[1], r[i]])), o = []; for (let i = 0; i <= 10; i++) o.push(t.pt(i / 10, 1)); for (let i = 9; i >= 0; i--) o.push(t.pt(i / 10, -1)); o[0].push(1); o[10].push(1); o[20].push(1); part(o, tones, { ...FIN, R: 34, dome: .6, w: 12, cast: 14, lift: .04 }, () => { fill([t.pt(.62, 1.6, 1), t.pt(.74, .2, 1), t.pt(.64, -1.6, 1), t.pt(1, -3, 1), t.pt(1.0, 3, 1)], edge); fill([t.pt(.78, 1.8, 1), t.pt(.84, .5, 1), t.pt(1, 2, 1)], P.porcelain); cut([t.pt(.1, .5), t.pt(.3, .5), t.pt(.56, .45)], r[1] * .5, lt); }); return t; };
    // Tar that hangs straight down, whatever the head does. x, y on the canvas.
    const hang = (x, y, l, w, k = 1) => part([[x - w * 2, y - w * .3, 1], [x - w * .6, y - w * .9], [x + w * .7, y - w * .7], [x + w * 1.9, y - w * .5, 1], [x + w * .95, y + w * .7], [x + w * .5, y + l * .42], [x + w * .42, y + l * .6], [x + w * .8, y + l * .84], [x, y + l], [x - w * .8, y + l * .84], [x - w * .42, y + l * .6], [x - w * .5, y + l * .42], [x - w * .95, y + w * .8]], TAR, { facet: 0, R: 18, w: 9, cast: 8, lift: .04 }, pp => { glow(pp, 9, .75 * k, 50, 24); cut([[x - w * .3, y], [x - w * .24, y + l * .3], [x - w * .1, y + l * .55]], w * .4, SHINE); });
    const thickJaws = (teeth, tar) => { H.jaws = [-1, 1].map(s => ({ s, p: one(s * 76, 84), im: spr(() => { const q = m([[s * 14, 92, 1], [s * 110, 56], [s * 190, 118], [s * 212, 210], [s * 158, 314], [s * 28, 366, 1], [s * 88, 286], ...(teeth ? [[s * 50, 272, 1], [s * 102, 236], [s * 62, 212, 1], [s * 104, 184]] : [[s * 62, 264, 1], [s * 106, 226], [s * 104, 190]]), [s * 54, 176, 1], [s * 60, 148]]);
            part(q, T.tooth, { ...FIN, th: [-.04, .18, .5, .86], R: 56, dome: .6, w: 13, lift: -.02 }, () => { fill(m([[s * -10, 70, 1], [s * 120, 40, 1], [s * 200, 80, 1], [s * 158, 118, 1], [s * 132, 104, 1], [s * 112, 134, 1], [s * 84, 112, 1], [s * 58, 142, 1], [s * 10, 120, 1]]), tar ? RAW[1] : UM[1]); c([[s * 30, 104], [s * 90, 92], [s * 150, 92]], 13, tar ? RAW[2] : UM[2]); c([[s * 184, 160], [s * 190, 224], [s * 136, 306]], 17, T.tooth[4]); c([[s * 104, 140], [s * 164, 214], [s * 96, 322]], 13, P.shell_earth); }); }) })); };
    if (kind === 'A') { // the same head, grown instead of cut
        thickJaws(false);
        H.skull = spr(() => {
            for (const [y, w, k] of [[-236, 120, 0], [-204, 150, 1], [-170, 176, 2]]) part(m([[-w, y + 30], [-w * .84, y - 16], [0, y - 34], [w * .9, y - 16], [w * 1.08, y + 34], [w * .8, y + 60], [-w * .8, y + 60]]), UM, { ...FIN, R: 30, dome: .5, w: 12, cast: 14, lift: -.04 }, () => { c([[-w * .8, y + 8], [-w * .2, y - 16], [w * .7, y - 8]], 15, lt); });
            skullBase(); EY.forEach(e => eye(...e));
            const front = [[-184, -84], [-164, -48], [-104, -34], [-46, -12], [0, 40, 1], [46, -12], [108, -32], [178, -52], [206, -98]];
            part(m([...front, [172, -152], [88, -186], [0, -194], [-88, -180], [-158, -138]]), UM, { ...FIN, R: 90, dome: 1, w: 13, cast: 18, lift: .06 }, () => { c([[-120, -140], [-60, -168], [20, -172]], 16, lt); c([[60, -150], [120, -132], [156, -96]], 20, lt); c([[-130, -90], [-90, -66], [-50, -56]], 12, lt); c([[10, -176], [2, -120], [0, -34]], 12, T.umber[0]); c([[22, -160], [14, -110], [12, -50]], 9, lt); lipped(front); });
            for (const s of [1, -1]) { const q = s > 0 ? 1 : .88; part(m([[s * 6 * q, 78, 1], [s * 20 * q, 16], [s * 84 * q, -32], [s * 150 * q, -50], [s * 214 * q, -46, 1], [s * 166 * q, -12], [s * 104 * q, 4], [s * 52 * q, 22]]), UM, { ...FIN, R: 24, dome: .5, w: 11, cast: 12, lift: .14 }, () => c([[s * 30 * q, 22], [s * 90 * q, -18], [s * 168 * q, -36]], 15, lt)); }
        });
    }
    if (kind === 'B') { // upside down: the crown hangs below, the soft throat lies open above, and it leaks
        thickJaws(false, true);
        H.skull = spr(() => {
            part(m([[-120, -60], [-90, -190], [0, -232], [120, -214], [176, -110], [140, -20], [0, 0]]), RAW, { facet: 0, soft: .22, th: [.06, .34, .74], R: 60, dome: .8, w: 13, cast: 16 }, () => { for (let i = 0; i < 6; i++) c([[-90 + i * 48, -214], [-80 + i * 46, -140], [-60 + i * 38, -60]], 11, i % 2 ? RAW[0] : RAW[3]); });
            part(m([[-126, -90], [-60, -144], [60, -140], [140, -84], [176, 0], [146, 92], [64, 134, 1], [0, 108], [-58, 134, 1], [-140, 78], [-158, -4]]), UM, { ...FIN, R: 74, dome: .9, w: 13, cast: 18, lift: .04 }, () => { fill(m([[20, 40], [40, -40], [90, -30], [150, -60], [220, -60], [200, -200], [-40, -200], [-20, -40]]), RAW[1]); for (const [x, y] of [[34, 30], [70, -14], [118, -22], [164, -40]]) c([[x - 10, y - 110], [x - 4, y - 50], [x, y]], 20, RAW[2], 0); for (const x of [56, 96, 138]) c([[x - 8, -130], [x, -80], [x + 2, -34]], 9, RAW[0]); c([[-52, 98], [0, 78], [52, 98]], 12, T.umber[0]); c([[162, 24], [150, 62], [118, 98]], 13, lt); });
            // the throat: three soft folds under the chin, now on top
            for (const [y, w] of [[-158, 70], [-116, 82], [-72, 92]]) part(m([[30, y + 6], [70, y - 22], [30 + w * 1.4, y - 14], [66 + w * 1.5, y + 22], [30 + w * 1.3, y + 40], [60, y + 34]]), RAW.slice(1), { facet: 0, soft: .22, th: [.3, .8], R: 26, dome: .6, w: 10, cast: 8 }, () => c([[60, y - 6], [30 + w * .9, y - 8], [40 + w * 1.4, y + 6]], 8, RAW[3]));
            EY.forEach(e => eye(...e));
            const lip = [[62, -214, 1], [24, -150], [50, -98], [14, -46], [26, -6, 1], [0, 44, 1], [-44, -4], [-104, -26], [-178, -44]];
            part(m([...lip, [-196, -70], [-176, -150], [-110, -210], [-20, -234]]), UM, { ...FIN, R: 90, dome: 1, w: 13, cast: 20, lift: .02 }, () => { c([[-150, -60], [-110, -30], [-50, -18]], 16, lt); c([[-40, -200], [-20, -160], [-30, -110]], 13, lt); c([[-130, -150], [-100, -110], [-60, -90]], 11, lt); lipped(lip, 9); });
            part(m([[-8, 78, 1], [-18, 14], [-76, -28], [-130, -44], [-188, -40, 1], [-146, -10], [-92, 4], [-46, 22]]), UM, { ...FIN, R: 24, dome: .5, w: 11, cast: 12, lift: .12 }, () => c([[-28, 20], [-80, -16], [-146, -32]], 10, lt)); part(m([[8, 78, 1], [20, 16], [84, -26], [150, -46], [196, -40, 1], [158, -12], [104, 4], [52, 22]]), RAW.slice(1), { facet: 0, soft: .2, th: [.4, .85], R: 20, w: 11, cast: 10 });
            const at = (x, y) => one(x, y); { let q = at(20, 62); hang(q[0] + 6, q[1] + 2, 84, 15); q = at(-150, 26); hang(q[0], q[1] + 4, 128, 17); q = at(-34, 128); hang(q[0] + 4, q[1] - 6, 150, 19); }
        });
        // the jaws drip as well
        const old = H.jaws; H.jaws = old.map(j => ({ ...j, im: j.im, drip: j.s < 0 ? [one(-176, 214), 112, 17] : [one(80, 284), 92, 15] })); H.drips = H.jaws.map(j => spr(() => hang(j.drip[0][0], j.drip[0][1], j.drip[1], j.drip[2])));
    }
    if (kind === 'C') { // it grew the same spurs as its elbows and knee, and the heat shows through the old crown
        thickJaws(true);
        H.skull = spr(() => {
            for (const [y, w] of [[-198, 124], [-170, 150]]) part(m([[-w, y + 30], [-w * .84, y - 16], [0, y - 34], [w * .9, y - 16], [w * 1.08, y + 34], [w * .8, y + 60], [-w * .8, y + 60]]), UM, { ...FIN, R: 30, dome: .5, w: 12, cast: 14, lift: -.08 }, () => c([[-w * .5, y - 8], [0, y - 18], [w * .6, y - 6]], 9, lt));
            spur([[-110, -110], [-176, -126], [-226, -96], [-262, -24]], [44, 34, 20, 2]);
            skullBase(); EY.forEach(e => eye(...e));
            const pl = m([[0, 66, 1], [44, 0], [116, -28], [200, -40], [192, -104], [124, -166], [20, -192], [-90, -174], [-164, -118], [-178, -46], [-108, -24], [-42, 2]]);
            part(pl, UM, { ...FIN, R: 90, dome: 1, w: 13, cast: 18, lift: .05 }, () => { c([[-130, -110], [-80, -146], [-20, -158]], 15, lt); c([[-130, -50], [-90, -30], [-50, -20]], 11, lt); c([[130, -40], [160, -50], [176, -74]], 11, lt);
                const net = [[[[2, -4], [-8, -46], [14, -78]], 0], [[[14, -78], [-2, -112], [16, -144], [4, -180]], 1], [[[-8, -46], [-44, -62], [-62, -92], [-100, -104]], 1], [[[-62, -92], [-58, -118], [-76, -138]], 1], [[[14, -78], [50, -74], [70, -98], [112, -96]], 1], [[[70, -98], [76, -126], [98, -140]], 1], [[[50, -74], [72, -56], [104, -60]], 1]]; for (const [w, col] of [[26, T.umber[0]], [17, '#6b3517']]) for (const [q, h] of net) c(q, w * (h ? 1 : 1.2), col, h); H.embers = null; H.net = net; });
        });
        H.embers = [[12, '#c2681f'], [6, '#f0a041']].map(([w, col]) => spr(() => { for (const [q, h] of H.net) c(q, w * (h ? 1 : 1.2), col, h); }));
        H.horns = spr(() => {
            // brows that run out into horns
            const horn = (s, pts, r) => { const t = spur(pts, r); return t; }; horn(1, [[14, 46], [82, -24], [166, -62], [250, -150]], [18, 35, 29, 2]); horn(-1, [[-14, 46], [-72, -20], [-140, -50], [-226, -40]], [16, 29, 22, 2]);
        });
    }
};
