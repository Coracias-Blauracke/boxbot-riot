// node output/floors/desert/draw.cjs [palette] [seed]
const {createCanvas: create_canvas, Path2D: Shape} = require('@napi-rs/canvas');
const sharp = require('sharp');
const fs = require('node:fs');
const path = require('node:path');

const PALETTES = {
    // Keep the second set within the four original desert colour families.
    oasis: {
        base: '#494741', light: '#827c70', drift: '#302e29',
        ink: '#2a2926', seam: '#3b3a34', face: '#5d594d', rim: '#696452',
        mineral: '#525762', paint: '#515e50', metal: '#715737',
    },
    moon_ruins: {
        base: '#293745', light: '#657788', drift: '#18232f',
        ink: '#18232e', seam: '#24303b', face: '#414f5d', rim: '#556170',
        mineral: '#515365', paint: '#3b5961', metal: '#70583a',
    },
    fossil_bed: {
        base: '#3e342e', light: '#796651', drift: '#261f1b',
        ink: '#241f1c', seam: '#342a25', face: '#5c5044', rim: '#716049',
        mineral: '#505055', paint: '#655238', metal: '#445455',
    },
    amethyst: {
        base: '#47424e', light: '#78717f', drift: '#2e2933',
        ink: '#2c2732', seam: '#383441', face: '#595365', rim: '#696073',
        mineral: '#515864', paint: '#65557a', metal: '#435b66',
    },
    // White sand at night keeps the pale mineral edges below the HUD text.
    white_sand: {
        base: '#344453', light: '#72889a', drift: '#202936',
        ink: '#1b2935', seam: '#313b4b', face: '#48576b', rim: '#59636c',
        mineral: '#735331', paint: '#23655d', metal: '#63517a',
    },
    sandstone: {
        base: '#4d4034', light: '#8a775b', drift: '#2c2722',
        ink: '#2b231f', seam: '#42362e', face: '#685645', rim: '#706043',
        mineral: '#3c5a67', paint: '#23665c', metal: '#815224',
    },
    ash: {
        base: '#414344', light: '#787878', drift: '#28282d',
        ink: '#222428', seam: '#35363c', face: '#56575f', rim: '#606165',
        mineral: '#345d54', paint: '#83541f', metal: '#405d79',
    },
    basalt: {
        base: '#383541', light: '#716972', drift: '#201e29',
        ink: '#211f29', seam: '#322e3b', face: '#534f62', rim: '#665d71',
        mineral: '#76502d', paint: '#895120', metal: '#31635d',
    },
};

const decoration_density = 0.70;
const LAYERS = [
    {enabled: true, draw: base, density: 1},
    {enabled: true, draw: dry_cracks, density: 1},
    {enabled: true, palette: 'white_sand', draw: wind_ripples},
    {enabled: true, palette: 'white_sand', draw: salt_flats},
    {enabled: true, palette: 'white_sand', draw: salt_blades},
    {enabled: true, palette: 'sandstone', draw: dunes},
    {enabled: true, palette: 'sandstone', draw: pottery},
    {enabled: true, palette: 'sandstone', draw: dry_grass},
    {enabled: true, palette: 'ash', draw: panel_scraps},
    {enabled: true, palette: 'ash', draw: machine_parts},
    {enabled: true, palette: 'basalt', draw: pebbles},
    {enabled: true, palette: 'basalt', draw: mineral_veins},
    {enabled: true, palette: 'oasis', draw: palm_fronds},
    {enabled: true, palette: 'moon_ruins', draw: mosaic_tiles},
    {enabled: true, palette: 'fossil_bed', draw: fossils},
    {enabled: true, palette: 'amethyst', draw: geodes},
];

const width = 2048, height = 1536, scale = 2;
const tau = 2 * Math.PI;

// Each layer gets an independent Mulberry32 stream.
function make_range(key) {
    let state = 2166136261;
    for (let i = 0; i < key.length; i++) {
        state = Math.imul(state ^ key.charCodeAt(i), 16777619);
    }
    return (min, max) => {
        state = (state + 0x6d2b79f5) | 0;
        let t = Math.imul(state ^ (state >>> 15), state | 1);
        t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
        return min + (max - min) * ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
}

// Include neighbouring cells beyond the arena edges.
function scatter(c, range, columns, rows, draw) {
    let remaining = columns * rows;
    let keep = Math.round(remaining * range.density);
    for (let y = -1; y <= rows; y++) {
        for (let x = -1; x <= columns; x++) {
            const inside = x >= 0 && x < columns && y >= 0 && y < rows;
            const visible = range.selection(0, 1) < (inside ? keep / remaining : range.density);
            if (inside) {
                remaining--;
                if (visible) keep--;
            }
            c.save();
            // Consume the same random draws even for hidden patches, keeping all others in place.
            if (!visible) {
                c.beginPath();
                c.clip();
            }
            c.translate((x + range(0, 1)) * width / columns,
                (y + range(0, 1)) * height / rows);
            draw();
            c.restore();
        }
    }
}

function mark(c, outline, fill, ink, weight = 1.65) {
    const shape = new Shape(outline);
    c.fillStyle = fill;
    c.fill(shape);
    if (ink) {
        c.lineJoin = 'round';
        c.lineWidth = weight;
        c.strokeStyle = ink;
        c.stroke(shape);
    }
}

function base(c, p, range) {
    c.fillStyle = p.base;
    c.fillRect(0, 0, width, height);
    scatter(c, range, 6, 5, () => {
        const radius = range(170, 290);
        const tone = range(0, 1) < 0.5 ? p.light : p.drift;
        const wash = c.createRadialGradient(0, 0, 0, 0, 0, radius);
        wash.addColorStop(0, tone);
        wash.addColorStop(1, tone + '00');
        c.globalAlpha = 0.055;
        c.fillStyle = wash;
        c.fillRect(-radius, -radius, 2 * radius, 2 * radius);
    });
}

function wind_ripples(c, p, range) {
    scatter(c, range, 8, 6, () => {
        c.globalAlpha = range(0.28, 0.45);
        c.rotate(range(-0.45, 0.15));
        c.scale(range(0.55, 1.2), range(0.7, 1.1));
        mark(c, 'M-19 2 Q-6 -5 5 -2 L18 -4 L6 0 Q-6 -2 -19 2', p.ink);
        mark(c, 'M-8 6 Q1 2 12 4 L1 5 Z', p.seam);
        mark(c, 'M-21 -2 L-15 -5 L-9 -5 Z', p.seam);
    });
}

function dunes(c, p, range) {
    scatter(c, range, 6, 4, () => {
        c.globalAlpha = range(0.09, 0.17);
        c.rotate(range(-0.45, 0.12));
        c.scale(range(0.6, 1.3), range(0.55, 1.1));
        mark(c, 'M-44 6 Q-21 -9 3 -5 L-3 -2 Q17 -6 39 1 Q15 -2 4 3 L-11 2 Z', p.drift);
        mark(c, 'M-44 6 Q-21 -9 3 -5 L-3 -2 Q-18 -5 -44 6', p.light);
    });
}

// Broken shale has the angular bevels of the nest armour, with a quieter outline.
function shale(c, p, x, y, size, angle, split = false) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    c.scale(size, size);
    const weight = 1.85 / Math.sqrt(size);
    if (split) {
        mark(c, 'M-12 3 L-6 -5 L4 -7 L2 -3 L7 -5 L11 1 L6 5 L-7 6 Z', p.seam, p.ink, weight);
        mark(c, 'M-10 2 L-6 -4 L2 -6 L-1 -1 L6 -4 L9 0 L1 2 Z', p.face);
        mark(c, 'M-9 1 L-6 -4 L1 -5 L-5 -2 Z', p.rim);
        mark(c, 'M-2 5 L0 0 L3 -2 Z', p.ink);
    } else {
        mark(c, 'M-8 1 L-4 -4 L3 -5 Q6 -4 8 2 L4 4 L-5 4 Z', p.seam, p.ink, weight);
        mark(c, 'M-7 1 L-4 -3 L3 -4 L6 0 L2 2 Z', p.face);
        mark(c, 'M-6 0 L-4 -3 L2 -4 Z', p.rim);
    }
    c.restore();
}

function pebbles(c, p, range) {
    scatter(c, range, 15, 11, () => {
        c.globalAlpha = range(0.68, 0.94);
        c.rotate(range(-0.65, 0.65));
        if (range(0, 1) < 0.5) c.scale(-1, 1);
        const size = 0.70 + 1.28 * range(0, 1) ** 0.96;
        const vein = {...p, face: range(0, 1) < 0.7 ? p.mineral : p.metal};
        c.scale(size, size);
        const kind = range(0, 1);
        if (kind < 0.28) {
            shale(c, p, -5, -6, 0.72, -0.5);
            shale(c, vein, 2, 1, 1, 0.12, true);
            shale(c, p, 16, 5, 0.42, 0.32);
        } else {
            shale(c, p, 0, 0, 0.88, range(-0.4, 0.4), kind < 0.52);
            shale(c, vein, range(10, 17), range(-10, 5), range(0.35, 0.6), 0.2);
        }
        const count = Math.floor(range(1, 5));
        for (let i = 0; i < count; i++) {
            const angle = range(1, 4.8);
            shale(c, i % 2 ? p : vein, Math.cos(angle) * range(16, 32),
                Math.sin(angle) * range(14, 22), range(0.2, 0.42), angle);
        }
    });
}

function dry_cracks(c,p,range) {
    scatter(c,range,13,10,()=>{
        c.rotate(range(0,tau));
        const size=range(0.52,1.42);
        c.scale(size,size);
        c.globalAlpha=range(0.48,0.78);
        function fissure(x,y,angle,length,weight,steps,fork) {
            for(let i=0;i<steps;i++){
                const turn=angle+range(-0.74,0.74);
                const span=length*range(0.55,1.35);
                const dx=Math.cos(turn)*span,dy=Math.sin(turn)*span;
                const w=weight*(1-i/steps);
                const end=i===steps-1?0:w*0.7;
                c.save();
                c.translate(x,y);
                c.rotate(turn);
                mark(c,`M-0.6 0 L${span} ${end} L${span*0.38} ${w*1.7} Z`,p.face);
                mark(c,`M-0.6 ${-w*0.72} L${span} ${-end} L${span} ${end} L-0.6 ${w} Z`,p.ink);
                c.restore();
                x+=dx; y+=dy;
                if(fork && i===1) fissure(x,y,turn+(range(0,1)<0.5?-1:1)*1.25,length*0.69,weight*0.63,3,false);
            }
        }
        const arms=range(0,1)<0.67?3:2;
        for(let i=0;i<arms;i++) fissure(0,0,i*tau/arms+range(-0.39,0.39),range(5,12),range(1.05,2),Math.floor(range(3,7)),range(0,1)<0.42);
        if(arms===3) mark(c,'M-5 -2 L-2 -5 L6 -2 L1 4 Z',p.ink);
    });
}

function patch(c, p, range, min_size, max_size, draw) {
    const size = min_size * 1.32 + (max_size * 1.56 - min_size * 1.32) * range(0, 1) ** 0.84;
    c.scale(size, size);
    c.rotate(range(-0.85, 0.85));
    if (range(0, 1) < 0.5) c.scale(-1, 1);
    c.globalAlpha = range(0.74, 0.96);
    const accent = range(0, 1) < 0.5 ? p.metal : p.paint;
    draw(accent);
    const count = Math.floor(range(1, 5));
    for (let i = 0; i < count; i++) {
        const a = range(0, tau);
        const chip = {...p, face: i % 2 ? p.face : p.mineral};
        shale(c, chip, Math.cos(a) * range(16, 25), Math.sin(a) * range(13, 19),
            range(0.23, 0.54), range(-0.7, 0.7), i === 2);
    }
}

function mineral_veins(c, p, range) {
    scatter(c, range, 7, 5, () => patch(c, p, range, 0.72, 1.48, accent => {
        shale(c, p, -6, -6, 0.86, -0.34, true);
        mark(c, 'M-17 1 L-8 -5 L8 -7 L16 1 L9 8 L-7 8 Z', p.seam, p.ink, 2);
        mark(c, 'M-15 1 L-8 -4 L7 -6 L13 0 L5 4 L-6 4 Z', p.face);
        mark(c, 'M-10 5 L-5 -1 L1 0 L5 -6 L9 -4 L3 3 L-4 2 Z', accent, p.ink, 1.2);
        mark(c, 'M-14 1 L-8 -4 L0 -5 L-6 -2 Z', p.rim);
        shale(c, p, 11, 6, 0.56, 0.14);
    }));
}

function salt_flats(c, p, range) {
    scatter(c, range, 13, 10, () => patch(c, p, range, 0.48, 1.22, accent => {
        const count = Math.floor(range(1, 4));
        for (let i = 0; i < count; i++) {
            c.save();
            c.translate((i - (count - 1) / 2) * 11, i % 2 ? -5 : 2);
            c.rotate(range(-0.5, 0.5));
            const s = range(0.55, 1.1);
            c.scale(s, s);
            mark(c, 'M-8 -2 L-2 -7 L6 -5 L8 1 L3 6 L-5 5 Z', p.seam, p.ink);
            mark(c, 'M-7 -2 L-2 -6 L5 -4 L6 0 L2 3 L-5 2 Z', i ? accent : p.face);
            mark(c, 'M-7 -2 L-2 -6 L5 -4 L-2 -4 Z', p.rim);
            mark(c, 'M-5 2 L2 3 L6 0 L3 4 Z', p.ink);
            c.restore();
        }
    }));
}

function salt_blades(c, p, range) {
    scatter(c, range, 8, 6, () => patch(c, p, range, 0.7, 1.42, accent => {
        const count = Math.floor(range(2, 5));
        for (let i = 0; i < count; i++) {
            c.save();
            c.translate(-6 + i * 5, 4);
            c.rotate(-0.65 + i * 0.5);
            c.scale(range(0.7, 1.2), range(0.48, 1.25));
            mark(c, 'M-4 0 L-4 -11 L1 -17 L4 -13 L3 0 Z', i % 2 ? accent : p.face, p.ink);
            mark(c, 'M1 -16 L0 -10 L-3 -11 Z', p.rim);
            mark(c, 'M0 -10 L3 -12 L2 -1 L-1 -1 Z', p.seam);
            c.restore();
        }
        shale(c, p, 0, 5, 0.86, 0.06, true);
    }));
}

function pottery(c, p, range) {
    scatter(c, range, 10, 8, () => patch(c, p, range, 0.58, 1.38, accent => {
        c.rotate(range(-1, 1));
        if (range(0, 1) < 0.5) {
            mark(c, 'M-14 -4 Q-4 -13 12 -7 L10 0 L5 -1 L2 7 L-5 4 L-6 7 Z', p.face, p.ink, 2);
            mark(c, 'M-12 -4 Q-4 -11 11 -6 L10 -3 Q-2 -7 -10 -1 Z', accent);
            mark(c, 'M-9 0 Q-3 -4 5 -2 L0 0 L-2 4 L-5 0 Z', p.rim);
            mark(c, 'M7 3 L13 1 L11 8 L6 7 Z', accent, p.ink);
        } else {
            mark(c, 'M-11 0 Q-7 -8 6 -8 L12 -1 L4 1 L1 8 L-8 6 Z', p.metal, p.ink, 2);
            mark(c, 'M-9 0 L-3 -5 L0 -2 L5 -7 L8 -4 L1 1 L-3 -2 L-7 3 Z', p.paint);
            mark(c, 'M-8 4 L-3 1 L1 5 L-3 3 Z', p.rim);
        }
    }));
}

function dry_grass(c, p, range) {
    scatter(c, range, 12, 9, () => patch(c, p, range, 0.47, 1.26, accent => {
        const count = Math.floor(range(2, 6));
        for (let i = 0; i < count; i++) {
            c.save();
            c.rotate(-1.3 + i * 2.5 / count + range(-0.18, 0.18));
            c.scale(1, range(0.5, 1.25));
            mark(c, 'M0 3 L-4 -7 L-2 -15 L0 -7 L3 -3 Z', i % 2 ? p.rim : accent, p.ink);
            c.restore();
        }
        shale(c, p, -2, 4, 0.83, -0.15);
        shale(c, p, 6, 5, 0.52, 0.25);
    }));
}

// Worn paint, a sheared edge and a recessed fastener on buried robot panels.
function panel_scraps(c, p, range) {
    scatter(c, range, 8, 6, () => {
        const size = range(1.02, 2.12);
        c.scale(size, size);
        c.rotate(range(-1.1, 1.1));
        if (range(0, 1) < 0.5) c.scale(-1, 1);
        c.globalAlpha = range(0.7, 0.9);
        const enamel = range(0, 1) < 0.55 ? p.paint : p.metal;
        if (range(0, 1) < 0.5) {
            mark(c, 'M-15 4 L-11 -6 L-6 -9 L12 -7 L8 -3 L14 -3 L7 4 Z', p.seam, p.ink, 2);
            mark(c, 'M-13 2 L-10 -5 L-6 -8 L9 -6 L5 -3 L-1 -3 L-4 2 Z', enamel);
            mark(c, 'M-9 -5 L-6 -8 L8 -6 L-5 -6 Z', p.rim);
            mark(c, 'M-8 -3 L-5 -3 L-6 0 L-9 0 Z', p.ink);
            mark(c, 'M0 1 L3 -2 L10 -2 L7 1 Z', p.face);
        } else {
            mark(c, 'M-17 2 L-9 -6 L13 -5 L8 -1 L12 0 L6 4 L-12 5 Z', p.face, p.ink, 2);
            mark(c, 'M-14 1 L-8 -5 L-4 -5 L-9 2 Z M-6 2 L-1 -5 L3 -5 L-1 1 Z', enamel);
            mark(c, 'M-9 -5 L10 -4 L-11 -3 Z', p.rim);
            mark(c, 'M2 2 L6 -2 L8 0 L6 2 Z', p.seam);
        }
        mark(c, 'M-21 6 L-9 1 L-4 3 L4 1 L18 5 L-7 9 Z', p.base);
        mark(c, 'M-21 6 L-9 1 L-4 3 L4 1 L18 5 L4 3 L-4 5 L-10 3 Z', p.ink);
        shale(c, p, 12, 4, 0.43, -0.3);
        shale(c, p, -16, 8, 0.28, 0.25);
    });
}

function machine_parts(c, p, range) {
    scatter(c, range, 14, 11, () => patch(c, p, range, 0.46, 1.32, accent => {
        const kind = range(0, 1);
        if (kind < 0.36) {
            mark(c, 'M-13 3 Q-3 -14 7 -5 L14 0 L11 4 L4 -1 Q-2 -6 -10 6 Z', accent, p.ink, 2);
            mark(c, 'M-15 0 L-10 -3 L-5 3 L-10 8 L-15 6 Z', p.face, p.ink);
            mark(c, 'M-14 1 L-10 -1 L-9 1 L-13 3 Z', p.rim);
            mark(c, 'M10 3 L13 0 L17 5 L13 4 L14 7 Z', p.paint, p.ink, 1);
        } else if (kind < 0.68) {
            mark(c, 'M-10 -4 L-5 -9 L5 -8 L10 -2 L7 6 L-2 8 L-9 4 Z', p.face, p.ink, 2);
            mark(c, 'M-5 -2 L0 -5 L5 -2 L3 3 L-3 4 Z', p.base, p.ink);
            mark(c, 'M-8 -4 L-5 -8 L4 -7 L-3 -6 Z', accent);
            mark(c, 'M-7 4 L-2 6 L6 4 L-2 7 Z', p.seam);
        } else {
            mark(c, 'M-12 -5 L7 -7 L12 -2 L8 6 L-8 6 Z', p.seam, p.ink, 2);
            mark(c, 'M-10 -4 L6 -6 L10 -2 L6 3 L-7 4 Z', accent);
            mark(c, 'M-7 -2 L-5 -3 L-3 2 L-5 2 Z M-2 -3 L0 -3 L2 2 L0 2 Z M3 -4 L5 -4 L7 1 L5 1 Z', p.ink);
        }
    }));
}

function palm_fronds(c, p, range) {
    scatter(c, range, 16, 12, () => patch(c, p, range, 0.48, 1.36, accent => {
        if (range(0, 1) < 0.45) {
            const count = Math.floor(range(2, 5));
            for (let i = 0; i < count; i++) {
                c.save();
                c.rotate(i * 0.72 - 1.4);
                c.scale(1, range(0.55, 1.2));
                mark(c, 'M0 5 Q-8 -3 -2 -14 Q6 -8 0 5 Z', i % 2 ? p.face : accent, p.ink);
                mark(c, 'M0 4 L-3 -6 L-2 -10 Z', p.seam);
                c.restore();
            }
            shale(c, p, 2, 5, 0.73, 0.2);
        } else {
            mark(c, 'M-17 5 Q-15 -1 -10 -4 L-9 0 L-7 -6 L0 -8 L-2 -3 L4 -8 Q12 -8 19 -3 L8 -1 L4 -3 L6 0 L-2 4 L-6 2 L-5 5 Z', accent, p.ink);
            mark(c, 'M-20 8 Q-6 -4 13 -4 Q-4 -1 -17 9 Z', p.seam);
            mark(c, 'M-10 -3 L-15 3 L-11 1 Z M3 -5 L8 -7 L12 -6 Z', p.rim);
        }
    }));
}

function mosaic_tiles(c, p, range) {
    scatter(c, range, 16, 12, () => patch(c, p, range, 0.45, 1.24, accent => {
        const count = Math.floor(range(1, 4));
        for (let i = 0; i < count; i++) {
            c.save();
            c.translate(i === 1 ? 10 : -4, i === 2 ? 10 : -3);
            c.rotate(range(-0.2, 0.2));
            if (i === 0) {
                mark(c, 'M-8 -7 L7 -7 L7 3 L3 7 L-8 7 Z', p.face, p.ink);
                mark(c, 'M-6 -5 H5 V-2 H-3 V4 H-6 Z', accent);
                mark(c, 'M-1 0 H5 L2 4 H-1 Z', p.seam);
                mark(c, 'M-7 -6 H4 L-7 -4 Z', p.rim);
            } else {
                mark(c, 'M-5 -5 L5 -5 L6 1 L2 0 L4 4 L-5 5 Z', accent, p.ink);
                mark(c, 'M-4 -3 L3 -3 L-4 3 Z', p.seam);
            }
            c.restore();
        }
    }));
}

function fossils(c, p, range) {
    scatter(c, range, 16, 12, () => patch(c, p, range, 0.5, 1.24, accent => {
        if (range(0, 1) < 0.45) {
            mark(c, 'M-13 4 Q-12 -11 2 -10 Q14 -9 12 3 L7 8 L1 6 L-2 10 Z', p.face, p.ink);
            mark(c, 'M-11 4 Q-10 -8 1 -8 Q11 -8 10 2 L6 5 Q-2 5 0 -2 L4 -3 L5 0 L3 0 Q7 5 8 0 Q6 -7 -1 -5 Q-8 -3 -6 6 Z', p.seam);
            mark(c, 'M-9 -4 L-4 -8 L-5 -4 Z M-2 7 L-4 1 L-1 3 Z', p.rim);
        } else {
            const ribs = Math.floor(range(3, 6));
            for (let i = 0; i < ribs; i++) {
                c.save();
                c.translate((i - ribs / 2) * 6, 0);
                c.scale(1, range(0.54, 1.14));
                mark(c, 'M-2 4 Q-5 -5 5 -10 Q0 -3 2 4 Z', i % 2 ? p.face : p.rim, p.ink, 1.3);
                c.restore();
            }
            mark(c, 'M-17 3 L5 1 L15 4 L7 7 L-14 7 Z', accent, p.ink);
        }
    }));
}

function geodes(c, p, range) {
    scatter(c, range, 16, 12, () => patch(c, p, range, 0.45, 1.28, accent => {
        if (range(0, 1) < 0.52) {
            mark(c, 'M-15 1 L-8 -9 L4 -11 L14 -3 L12 6 L1 10 L-10 7 Z', p.face, p.ink, 2);
            mark(c, 'M-11 1 L-6 -6 L3 -8 L11 -2 L8 4 L0 7 L-8 4 Z', accent);
            mark(c, 'M-8 0 L-4 -3 L-2 -1 L2 -6 L3 -2 L8 -1 L4 3 L-3 4 Z', p.ink);
            mark(c, 'M-9 -3 L-5 -7 L1 -7 L-4 -5 Z M3 6 L9 1 L8 4 Z', p.rim);
        } else {
            const count = Math.floor(range(2, 5));
            for (let i = 0; i < count; i++) {
                c.save();
                c.translate(i * 8 - count * 4, range(-5, 5));
                c.rotate(range(-0.7, 0.7));
                mark(c, 'M-5 0 L0 -11 L5 -2 L2 6 Z', i % 2 ? p.mineral : accent, p.ink);
                mark(c, 'M-4 0 L0 -9 L-1 -1 L2 5 Z', p.rim);
                mark(c, 'M-1 -1 L4 -2 L2 4 Z', p.seam);
                c.restore();
            }
        }
    }));
}

async function main(name = 'white_sand', seed = '42') {
    if (!Object.hasOwn(PALETTES, name)) {
        throw new Error('Choose a palette from ' + Object.keys(PALETTES).join(', '));
    }
    const canvas = create_canvas(width * scale, height * scale);
    const c = canvas.getContext('2d');
    c.scale(scale, scale);
    for (const {enabled, palette, draw, density = decoration_density} of LAYERS) {
        if (!enabled || (palette && palette !== name)) continue;
        c.save();
        const key = seed + '/' + name + '/' + draw.name;
        const range = make_range(key);
        range.density = density;
        range.selection = make_range(key + '/selection');
        draw(c, PALETTES[name], range);
        c.restore();
    }

    const dir = path.resolve(__dirname, '../../../art/floors', name);
    fs.mkdirSync(dir, {recursive: true});
    const png = canvas.toBuffer('image/png');
    fs.writeFileSync(path.join(dir, 'floor.png'), png);
    await sharp(png).resize(width, height).png().toFile(path.join(__dirname, name + '_preview.png'));
}

module.exports = { PALETTES };
if (require.main === module) main(...process.argv.slice(2)).catch(error => {
    console.error(error.message);
    process.exitCode = 1;
});
