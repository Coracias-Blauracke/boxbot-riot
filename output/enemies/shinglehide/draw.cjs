// Run from the project root using the Scuttleback toolchain in ENEMY_ART_GUIDE.md.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const sharp = require('sharp');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const w = 288, h = 144, frames = 14, tau = 2 * Math.PI;
const ink = '#181614', joint = '#463F37', stone = '#85827A', sand = '#AA9471';
const earth = '#70553E', edge = '#C3AF8B', bone = '#D8CBAE', eye = '#D4A34F';
const work = '.godot/shinglehide';
let c;
function draw(d, fill, width = 0, stroke = ink) {
    const p = new Path2D(d);
    if (fill) { c.fillStyle = fill; c.fill(p); }
    if (width) { c.strokeStyle = stroke; c.lineWidth = width; c.stroke(p); }
}
function at(x, y, angle, paint) {
    c.save(); c.translate(x, y); c.rotate(angle); paint(); c.restore();
}
function link(x, y, u, v, color) {
    at(x, y, Math.atan2(v-y, u-x), () => {
        c.scale(Math.hypot(u-x,v-y)/22, 1);
        draw('M0 -4 Q8 -7 20 -3 Q25 0 20 3 L2 4 Q-4 2 0 -4Z', color, 3);
        if (color !== joint) draw('M4 -3 Q12 -5 17 -2 L6 0Z', sand);
    });
}
function leg(i, far, f, bob) {
    const n = (f + 2*i + (far ? 7 : 0)) % frames;
    const t = (n-8)/6;
    const x = 81 + i*23 + (far ? -6 : 0);
    const y = 94 + bob - (i-3)**2 * 0.6;
    // Eight steps of four texels on the floor. Solve the knee for two rigid links.
    const u = x + (n <= 8 ? 4*n-16 : 16*Math.cos(Math.PI*t));
    const v = (far ? 120 : 127) - (n <= 8 ? 0 : 11*Math.sin(Math.PI*t));
    const dx = u-x, dy = v-y, k = Math.sqrt(23**2/(dx*dx+dy*dy)-0.25);
    const a = x+dx/2+dy*k, b = y+dy/2-dx*k;
    link(x,y,a,b,far ? joint : earth);
    link(a,b,u,v,far ? joint : earth);
    at(u,v,0,()=>{
        draw('M3 -2 L4 4 Q-1 6 -10 5 L-4 -1Z',far ? joint : sand,2.7);
        if (!far) draw('M-6 4 L-2 0 L0 3Z',bone);
    });
}
// Each shield runs from its crown to a flared skirt. Draw tail to collar.
const shields = [[77,43,105,-15],[95,30,108,-10],[117,20,109,-5],
    [141,16,108,0],[165,18,106,5],[188,25,103,10],[204,38,99,15]];
function shield(i, phase) {
    const [x,y,base,angle] = shields[i];
    at(x,y,0,()=>{
        c.transform(1,0,angle/140 + 0.023*Math.sin(phase-i*0.8),1,0,0);
        c.scale(1,(base-y)/90);
        const d = 'M-12 15 Q-2 -3 25 0 Q38 5 35 33 Q34 55 49 75 Q36 88 8 90 Q-11 75 -12 15Z';
        c.save(); c.clip(new Path2D(d));
        draw(d,stone);
        draw('M-10 5 L3 1 Q0 44 31 52 L43 33 L55 95 H-12Z',joint);
        draw('M-4 46 Q13 55 32 37 Q33 56 50 76 L-5 104Z',sand);
        draw('M-5 54 Q15 66 37 52 Q28 66 16 70 L42 64 L54 79 L0 97Z',earth);
        draw('M4 86 Q31 78 39 62 L50 78 L5 96Z',joint);
        draw('M-2 12 Q9 1 25 4 L31 10 Q21 6 6 14Z',edge);
        draw('M8 53 Q23 48 30 42 L26 51Z',edge);
        draw('M7 56 Q23 54 34 39',null,2.5);
        c.restore(); draw(d,null,4);
    });
}
function feeler(x,y,phase,far) {
    at(x,y,0.12*Math.sin(phase),()=>{
        link(0,0,-18,-13,far ? joint : earth);
        at(-18,-13,0.19*Math.sin(phase-0.8),()=>{
            draw('M4 0 Q0 -10 -10 -9 L-20 -6 Q-24 -4 -25 0 Q-19 -4 -11 -2 L-2 4Z',far ? joint : sand,3);
        });
    });
}
function head(p) {
    at(66,78,0.04*Math.sin(p),()=>{
        at(-2,20,0.16*Math.sin(p),()=>{
            draw('M12 0 Q-5 1 -18 13 L-10 14 L-15 19 Q8 18 18 8Z',earth,3);
            draw('M-8 9 L-21 7 L-14 15Z',bone,2);
        });
        draw('M-25 16 Q-26 -21 10 -36 Q29 -46 37 -42 Q22 -16 39 16 Q24 31 5 30 L-4 20Z',stone,4);
        draw('M-21 9 Q-2 0 23 -11 Q20 10 34 16 L9 26Z',joint);
        draw('M-5 19 Q15 15 24 3 L34 16 Q25 24 8 27Z',sand,3);
        draw('M4 21 L27 15 L12 25Z',earth);
        draw('M-18 -4 Q-6 -26 23 -34 Q16 -22 5 -22Z',edge);
        draw('M-18 7 Q-17 -5 19 -12 Q13 11 -7 13Z',ink,2);
        draw('M-12 5 L11 -6 Q6 13 -10 8Z',eye);
        draw('M-4 1 L2 -2 L0 8Z',ink);
        draw('M-9 5 L-5 2 L-6 6Z',bone);
        draw('M-23 9 L-6 14 L-18 28 L-20 21 L-28 25Z',sand,3);
        feeler(-13,15,p,false);
    });
}
function paint(f) {
    const canvas = createCanvas(w*4,h*4);
    c = canvas.getContext('2d'); c.scale(4,4); c.lineJoin = c.lineCap = 'round';
    const p = tau*f/frames, bob = 1.6*Math.sin(2*p);
    for (const far of [true,false]) for (let i=6;i>=0;i--) leg(i,far,f,bob);
    at(0,bob,0,()=>{
        feeler(66,72,p+2,true);
        draw('M56 80 Q128 4 227 65 L246 90 Q193 122 73 107Z',joint,4);
        at(226,78,0.09*Math.sin(p-1),()=>{
            draw('M6 -11 Q32 -4 50 -11 Q40 3 19 6 L53 8 Q38 19 7 15Z',earth,3.5);
            draw('M28 10 L46 9 L33 13Z',edge);
        });
        draw('M207 43 Q242 44 261 88 L233 96Z',stone,4);
        draw('M228 57 Q248 63 261 88 L235 94Z',sand,3);
        for (let i=6;i>=0;i--) shield(i,p);
        head(p);
    });
    return canvas.toBuffer('image/png');
}
async function render() {
    fs.mkdirSync(work,{recursive:true});
    const layers = [];
    for (let i=0;i<frames;i++) {
        const input = paint(i);
        if (!i) fs.writeFileSync(__dirname+'/shinglehide.png',input);
        const frame = await sharp(input).resize(w,h).png().toBuffer();
        const alpha = await sharp(frame).extractChannel('alpha').raw().toBuffer();
        if (alpha.some((a,j) => a && (j%w < 2 || j%w >= w-2 || j < 2*w || j >= (h-2)*w)))
            throw new Error('Insufficient margin in frame ' + i);
        layers.push({input:frame,left:w*i,top:0});
        await sharp(frame).flatten({background:'#1C1F29'}).toFile(work+'/'+i+'.png');
    }
    await sharp({create:{width:w*frames,height:h,channels:4,background:'#00000000'}})
        .composite(layers).png().toFile('art/enemies/shinglehide/walk.png');
    execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',work+'/%d.png',
        '-vf','split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none','-loop','0',__dirname+'/walk.gif']);
}
render();
