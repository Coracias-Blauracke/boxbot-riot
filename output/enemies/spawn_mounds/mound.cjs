// Shared warning and debris animation. Coordinates are relative to the spawn floor.
const { Path2D } = require('@napi-rs/canvas');
const { outline: ink } = require('../palettes/loess.cjs');

const clamp = x => Math.min(1, Math.max(0, x));
const s = x => clamp(x) ** 2 * (3 - 2 * clamp(x));
const { sin } = Math;

// Stone placement: x, y, scale, angle in radians, shape (block, slab, wedge).
const stones = {
    c: [[-28,-3,.82,-.24,0],
        [24,-3,.81,.24,1],
        [32,1,.48,.2,2],
        [-17,2,.56,-.1,1],
        [10,1,.68,.23,0],
        [-5,5,.36,.15,2],
        [22,5,.42,-.2,1],
        [-38,3,.32,.2,1]],
    d: [[-10,-20,1.11,-.26,1],
        [10,-19,1.18,.52,1],
        [-19,-10,1.22,-.38,1],
        [17,-10,1.17,.23,1],
        [-29,-2,.94,-.15,1],
        [27,-1,1,.34,1],
        [-14,1,.9,.03,0],
        [5,4,1.22,-.06,1],
        [21,6,.45,.2,0],
        [-29,6,.47,-.19,1]],
    f: [[-26,-3,.82,-.24,1],
        [19,0,.7,.15,0],
        [32,2,.48,.12,1]],
    h: [[-18,-11,.82,-.45,0],
        [20,-13,.86,.7,1],
        [-29,0,.68,-.15,1],
        [9,1,.85,.14,0],
        [23,3,.6,.16,1],
        [-8,4,.43,-.22,1]],
    i: [[6,-20,1.15,-.14,1],
        [21,-8,.85,.54,1],
        [-23,-3,.89,-.24,1],
        [9,3,.68,.01,1]],
};

// Outline, midtone, lit face, edge highlight and opening crack.
// C and D share the original layered dirt mound drawn below.
const profiles = {
    f: ['M-39 1 Q-35 -6 -27 -7 Q-18 -18 1 -18 Q19 -19 28 -8 L34 -6 L39 1 Q7 11 -39 1Z',
        'M-36 0 Q-31 -5 -24 -6 Q-9 -21 14 -14 Q24 -11 29 -4 L20 -6 L13 0 L-8 -3 L-18 1Z',
        'M-25 -6 Q-12 -20 11 -15 L-5 -12 L-12 -8 L-18 -9Z M-13 0 L-4 -5 L8 -3 L-4 -3Z',
        'M-15 -12 Q-8 -17 5 -15 L-6 -14Z',
        'M4 -18 L-1 -13 L5 -10 L-3 -5 L1 -10 L-5 -13Z'],
    h: ['M-38 2 L-30 -6 L-20 -9 L-17 -18 L-9 -23 L1 -16 L9 -25 L17 -24 L24 -12 L30 -9 L37 1 L19 5 L-9 7Z',
        'M-34 1 L-24 -6 L-18 -7 L-15 -16 L-9 -21 L1 -14 L11 -23 L16 -22 L21 -11 L16 -12 L22 -5 L9 -8 L3 -3 L-12 -6 L-19 0Z',
        'M-19 -7 L-14 -16 L-9 -20 L-4 -16 L-10 -16Z M3 -13 L11 -22 L16 -21 L10 -18 L7 -13Z M-6 -1 L2 -6 L10 -4 L1 -3Z',
        'M-14 -14 L-10 -19 L-7 -18Z M6 -17 L11 -21 L14 -21Z',
        'M1 -17 L-2 -10 L3 -7 L-1 0 L0 -6 L-6 -10Z'],
    i: ['M-40 1 L-31 -6 L-19 -10 L-13 -17 L12 -25 L22 -22 L23 -14 L29 -7 L38 0 L23 5 L-14 6Z',
        'M-35 1 L-27 -5 L-17 -9 L-12 -16 L12 -23 L20 -21 L12 -18 L18 -12 L14 -10 L27 -5 L13 -5 L6 -1 L-7 -4 L-19 0Z',
        'M-28 -4 L-13 -11 L-10 -15 L12 -22 L17 -21 L5 -17 L-4 -12 L-11 -10Z M-10 -2 L-4 -7 L12 -9 L5 -6 L0 -6Z',
        'M-9 -14 L9 -21 L4 -18Z',
        'M8 -24 L3 -16 L7 -13 L-5 -7 L3 -13 L0 -16Z'],
};

// terrain: the floor the mound bursts out of - its colours and the shape of
// the stone fragments thrown up with it (see draw.cjs).
function drawMound(c, id, t, terrain) {
    function draw(d, fill, stroke = 0) {
        const path = new Path2D(d);
        c.fillStyle = fill;
        c.fill(path);
        if (stroke) {
            c.lineWidth = stroke;
            c.strokeStyle = ink;
            c.stroke(path);
        }
    }

    function at(x, y, scale, angle, paint) {
        c.save();
        c.translate(x, y);
        c.rotate(angle);
        c.scale(scale, scale);
        paint();
        c.restore();
    }

    c.lineJoin = 'round';
    const age = t - 1, burst = s(age / .24);
    const push = .24 + .37*s(t/.24) - .1*s((t-.24)/.11) + .34*s((t-.35)/.2)
        - .08*s((t-.55)/.12) + .23*s((t-.67)/.19);
    const width = .52 + .48*push, shake = sin(46*t)*push*.84;
    const flash = t < 1 && Math.cos(Math.PI*2*(1.45*t + 1.85*t*t)) > .02;
    const soil = terrain.colors;
    const {low, mid, top, light, shale, face, rim, deep} = flash
        ? {low: '#61121d', mid: '#bf1a2a', top: '#fa3740', light: '#ff686b',
            shale: '#ae1224', face: '#f9353e', rim: '#ff7376', deep: '#661323'}
        : soil;

    function rock(x,y,z,a,type,index) {
        if (z<.03) return;
        at(x,y,z,a,() => {
            if (index % 3 === 1) {
                const [body, facet, stripe, glint] = terrain.fragment;
                draw(body, shale, 1.65);
                draw(facet, face);
                draw(stripe, flash ? deep : soil.accent);
                draw(glint, rim);
                return;
            }
            if (type===0) {
                draw('M-10 2 L-6 -5 L4 -7 L9 -3 L7 4 L-5 5Z',shale,1.7);
                draw('M-9 2 L-5 -4 L3 -6 L1 0 L-5 4Z',face);
                draw('M-5 -4 L3 -6 L8 -3 L1 -2Z',rim);
                draw('M1 -2 L8 -3 L6 3 L4 1 L2 2Z',deep);
                draw('M-8 2 L-5 -4 L-2 -3Z',rim);
            } else  if (type===1) {
                draw('M-12 0 L2 -5 L12 -3 L9 2 L-5 4 L-11 3Z',shale,1.5);
                draw('M-11 0 L2 -4 L11 -3 L-2 1Z',face);
                draw('M-9 0 L2 -4 L5 -3Z',rim);
                draw('M-3 1 L11 -3 L8 1 L1 2Z',deep);
            } else {
                draw('M-7 3 L-4 -6 L2 -9 L8 2 L5 5 L-3 5Z',deep,1.6);
                draw('M-6 3 L-3 -5 L2 -8 L0 1Z',face);
                draw('M-3 -5 L2 -8 L-1 -3 L-5 0Z',rim);
                draw('M2 -7 L7 2 L1 1Z',shale);
            }
        });
    }

    if (burst < 1) at(0, 0, width, 0, () => {
        c.scale(1, push*(1-burst));
        if (profiles[id]) {
            c.translate(shake*.64, 0);
            const [base, soil, lit, highlight, crack] = profiles[id];
            draw(base, low, 2.2);
            draw(soil, mid);
            draw(lit, top);
            draw(highlight, light);
            if (t > .36) {
                c.beginPath();
                c.rect(-50, -40, 100, 14 + 40*s((t-.36)/.49));
                c.clip();
                draw(crack, ink);
            }
            return;
        }
        draw('M-34 2 L-29 -6 Q-25 -10 -21 -10 L-17 -17 L-10 -18 L-6 -23 L3 -25 L10 -22 L12 -18 L19 -17 L23 -10 Q31 -8 34 1 L21 6 L-18 6Z',low,2.4);
        draw('M-32 1 L-24 -6 L-16 -7 L-11 -12 L-3 -11 L7 -16 L17 -11 L18 -6 L27 -4 L31 1 L13 3 L-6 2Z',mid);
        at(shake,-1,1,0,() => {
            draw('M-22 -8 L-17 -16 L-10 -17 L-6 -22 L3 -24 L9 -21 L12 -17 L18 -15 L21 -9 L15 -11 L9 -9 L3 -14 L-5 -11 L-11 -12Z',mid,1.4);
            draw('M-20 -11 L-16 -15 L-9 -16 L-5 -21 L3 -23 L8 -20 L3 -18 L0 -19 L-6 -15 L-13 -14Z',top);
            draw('M-6 -20 L3 -23 L5 -22 L0 -21Z',light);
            draw('M9 -17 L17 -14 L19 -11 L14 -13 L9 -12Z',top);
            if (t>.4) draw('M1 -24 L5 -19 L0 -15 L5 -10 L-2 -15 L2 -19Z',ink);
            if (t>.71) draw('M1 -16 L-7 -16 L-12 -11 L-6 -14 L1 -14Z',ink);
        });
        draw('M-22 -2 L-12 -9 L-3 -8 L-10 -7 L-15 -3Z M3 -5 L10 -9 L16 -5 L10 -6Z',top);
    });


    // Heavy stones slide out, then settle. Small chips follow separate arcs.
    stones[id].forEach(([x,y,z,a,type],i)=> {
        const dir=Math.sign(x),u=clamp(age/(.32+(i%3)*.06)),lift=y<-6,angle=dir*(lift?1.26:.65);
        const hop=4*u*(1-u)*(lift?8:3)*(1+(i%3)*.26);
        const xx=x*width+dir*((lift?43*(1-(1-u)**3):u*14)+s((t-.67)/.33)*1.5)+shake*.42;
        const yy=(y<0?y*push:y)*(1-u)+u*4-hop;
        rock(xx,yy,z*(lift ? .28+.72*push : width)*(1-s((age-.21)/.2)),a+angle*u+dir*(push-1)*.32,type,i);
    });
    const chips = profiles[id] ? 6 : 10;
    for (let i = 0; i < chips; i++) {
        const k=i%2?1:-1,u=clamp((age+.025*(i%3))/(.34+.04*(i%5))),h=10+((i*17)%29);
        if (u>0&&u<1) rock(k*(3+i%5*2+u*(19+i*2)),-19*(1-u)-4*u*(1-u)*h,(.17+.085*(i%4))*(1-s((u-.73)/.27)),k*(i+u*5),i%3,i);
    }
}


module.exports = { drawMound, ids: Object.keys(stones) };
