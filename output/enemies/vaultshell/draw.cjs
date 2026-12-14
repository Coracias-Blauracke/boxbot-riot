// Run from the project root using the Scuttleback toolchain in ENEMY_ART_GUIDE.md.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const sharp = require('sharp');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const w = 256, h = 192, frames = 16, tau = 2 * Math.PI;
const ink = '#181614', joint = '#463F37', stone = '#85827A', sand = '#AA9471';
const earth = '#70553E', edge = '#C3AF8B', bone = '#D8CBAE', eye = '#D4A34F';
const work = '.godot/vaultshell';
let c;
function draw(d, fill, width = 0, stroke = ink) {
    const p = new Path2D(d);
    if (fill) { c.fillStyle = fill; c.fill(p); }
    if (width) { c.strokeStyle = stroke; c.lineWidth = width; c.stroke(p); }
}
function at(x, y, angle, paint) {
    c.save(); c.translate(x, y); c.rotate(angle); paint(); c.restore();
}
function leg(i, far, frame, bob) {
    // Stagger the two tripods. Solve the knee from two fixed link lengths.
    const n = (frame + [0,10,3][i] + (far ? 8 : 0)) % frames;
    const t = Math.max(0,(n-10)/6);
    const x = 102 + i*36 + (far ? (i===0 ? 9 : -9) : 0), y = 124 + bob;
    // Faces left: push right under load, then swing left off the ground.
    const stride = n <= 10 ? -15 + 3*n : 15*Math.cos(Math.PI*t);
    const u = x + (i-1)*21 + stride;
    const v = (far ? 163 : 171) - 16*Math.sin(Math.PI*t);
    const dx = u-x, dy = v-y, d = Math.hypot(dx,dy);
    const a = (d*d + 29**2 - 46**2)/(2*d);
    const b = Math.sqrt(29**2-a*a)*(i===0 ? -1 : 1);
    const k = x+(dx*a+dy*b)/d, l = y+(dy*a-dx*b)/d;
    at(x,y,Math.atan2(l-y,k-x),()=>{
        draw('M0 -8 Q16 -13 30 -6 L31 6 Q17 12 0 7Z',far?joint:earth,4);
        if (!far) draw('M12 -6 L29 -5 L21 0Z',sand);
    });
    at(k,l,Math.atan2(v-l,u-k),()=>{
        draw('M-7 0 Q-6 -12 10 -9 L26 -5 L22 -2 L46 -4 L46 4 L14 8 Q-7 12 -7 0Z',far?joint:earth,4);
        if (!far) {
            draw('M-4 0 Q-3 -8 6 -6 L13 0 L5 5Z',stone,2);
            draw('M16 4 L37 1 L30 4Z',edge);
        }
    });
    at(u,v,0.36*Math.sin(Math.PI*t),()=>{
        draw('M-3 -4 Q-14 -1 -17 10 L1 6 L5 0 L3 -5Z',far?joint:earth,3.8);
        draw('M-5 0 L-6 6 L-15 9Z',far?sand:bone,1.8);
    });
}
function shell() {
    draw('M66 107 Q95 170 200 138 L229 104Z',joint,5);
    draw('M70 88 C85 -13 224 -13 240 107 L247 122 Q213 114 185 128 Q128 151 73 125Z',sand,5.5);
    // Hooked markings run up from the flared lip of the shell.
    draw('M84 105 Q121 89 128 47 Q146 73 127 96 Q165 86 178 42 Q192 66 172 89 Q201 82 211 63 Q218 77 210 88 L235 94 L242 118 Q215 113 178 128 Q118 145 79 123Z',earth);
    draw('M98 52 Q139 -3 202 45 Q148 16 111 57 L114 47Z',edge);
    draw('M119 39 Q132 27 154 26 L133 33Z',bone);
    draw('M82 116 C148 135 183 85 239 106 L247 122 Q215 115 185 128 Q128 151 78 125Z',earth,4);
    draw('M107 123 C153 125 193 94 235 108 Q199 105 165 122 Q129 134 107 123Z',sand);
    draw('M165 117 Q193 104 216 106 L190 111Z',edge);
}
function head(p) {
    // Paired feelers and an upturned fork above the mandibles.
    for (const far of [true,false]) at(far?57:74,86,(far?-0.19:0.13)+0.13*Math.sin(p+(far?1:0)),()=>{
        draw('M-3 0 Q-8 -31 -23 -40 Q-39 -44 -33 -52 Q-25 -60 -17 -45 Q0 -29 3 0Z',far?joint:earth,3.5);
        if(!far) draw('M-32 -50 Q-28 -56 -22 -47Z',edge);
    });
    at(64,129,-0.18+0.11*Math.sin(p),()=>{
        draw('M10 -6 Q9 12 -10 15 Q-22 17 -35 14 L-24 6 Q-11 5 -8 -10Z',earth,4);
        draw('M-22 8 Q-9 6 -5 -3 L-7 6 L-15 10Z',sand);
        draw('M-35 14 L-25 6 L-25 1 L-17 6 L-21 12Z',bone,2.5);
    });
    draw('M45 100 Q59 58 99 78 L114 115 L85 137 L63 136 L54 113 L38 110Z',joint,5);
    draw('M31 109 L61 112 L48 126 L46 118 L34 129Z',bone,3.5);
    draw('M49 103 C15 94 13 79 13 54 Q23 74 31 74 L32 60 Q38 74 56 80Z',earth,4.5);
    draw('M15 66 Q23 80 37 81 L43 89 Q23 84 15 66',edge);
    draw('M29 105 Q50 69 88 71 L104 92 L69 101Z',sand,4);
    draw('M39 96 Q53 79 75 78 L58 84Z',edge);
    draw('M38 103 L78 91 Q68 124 38 103Z',ink,4);
    draw('M44 103 L72 96 Q63 114 44 103Z',eye);
    draw('M52 100 L59 98 L56 106Z',ink);
    draw('M55 116 Q76 112 81 93 L99 108 L72 131Z',stone,3.5);
    draw('M64 117 L85 108 L73 120Z',sand);
    draw('M71 69 Q90 45 119 51 Q93 82 113 110 L90 137 L78 136 L92 112 Q95 86 71 69Z',earth,5);
    draw('M78 69 Q91 55 112 54 Q94 65 96 87Z',sand);
    draw('M83 68 L100 58 L89 69Z',edge);
}
function paint(f) {
    const canvas = createCanvas(w*4,h*4);
    c = canvas.getContext('2d');
    c.scale(4,4);
    c.lineJoin = c.lineCap = 'round';
    const p = tau*f/frames, bob = 3*Math.sin(2*p);
    for(const far of [true,false]) for(let i=2;i>=0;i--) leg(i,far,f,bob);
    at(0,bob,0,()=>{
        at(144,121,0.038*Math.sin(2*p-1),()=>{ c.translate(-144,-121); shell(); });
        at(90,104,0.065*Math.sin(2*p+1),()=>{ c.translate(-90,-104); head(p); });
    });
    return canvas.toBuffer('image/png');
}
function gif(pattern, fps, name) {
    execFileSync('ffmpeg',['-loglevel','error','-y','-framerate',String(fps),'-i',work+'/'+pattern,
        '-vf','split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none','-loop','0',__dirname+'/'+name+'.gif']);
}
async function render() {
    fs.mkdirSync(work,{recursive:true});
    const layers = [];
    for (let i=0;i<frames;i++) {
        const input = paint(i);
        if (!i) fs.writeFileSync(__dirname+'/vaultshell.png',input);
        const frame = await sharp(input).resize(w,h).png().toBuffer();
        const alpha = await sharp(frame).extractChannel('alpha').raw().toBuffer();
        if (alpha.some((a,j) => a && (j%w < 2 || j%w >= w-2 || j < 2*w || j >= (h-2)*w)))
            throw new Error('Insufficient margin in frame ' + i);
        layers.push({input:frame,left:w*i,top:0});
        await sharp(frame).flatten({background:'#1C1F29'}).toFile(work+'/'+i+'.png');
    }
    await sharp({create:{width:w*frames,height:h,channels:4,background:'#00000000'}})
        .composite(layers).png().toFile('art/enemies/vaultshell/walk.png');
    gif('%d.png',20,'walk');
}
render();
