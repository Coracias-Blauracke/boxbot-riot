// Run from the project root using the Scuttleback toolchain in ENEMY_ART_GUIDE.md.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const sharp = require('sharp');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const w = 256, h = 256, frames = 16, tau = 2 * Math.PI;
const ink = '#181614', joint = '#463F37', stone = '#85827A', sand = '#AA9471';
const earth = '#70553E', edge = '#C3AF8B', bone = '#D8CBAE', eye = '#D4A34F';
const work = '.godot/sicklewing';
let c;
function draw(d, fill, width = 0, stroke = ink) {
    const p = new Path2D(d);
    if (fill) { c.fillStyle = fill; c.fill(p); }
    if (width) { c.strokeStyle = stroke; c.lineWidth = width; c.stroke(p); }
}
function at(x, y, angle, paint) {
    c.save(); c.translate(x, y); c.rotate(angle); paint(); c.restore();
}
function oval(x,y,rx,ry,fill,width=0) {
    c.beginPath();
    c.ellipse(x,y,rx,ry,0,0,tau);
    c.fillStyle=fill;
    c.fill();
    if (width) { c.lineWidth=width; c.strokeStyle=ink; c.stroke(); }
}
function foldedLegs(far) {
    // All three pairs trail under the abdomen, fixed relative to the body.
    for(let i=2;i>=0;i--) {
        at(94+23*i+(far?7:0),159+(far?4:0),-.08*i,()=>{
            draw('M0 0 Q7 24 34 21',null,13);
            draw('M0 0 Q7 24 34 21',null,6,far?joint:earth);
            oval(35,21,9,5,far?joint:sand,3.5);
        });
    }
}
// Rotate about the body axis. A slightly elevated side view separates
// the two spans in projection as they reach toward and away from the viewer.
function projectWing(far,phase,sweep) {
    const flap=1.02-.82*Math.cos(phase);
    const depth=(far?-1:1)*Math.sin(flap);
    const elevation=.21;
    const vertical=Math.cos(flap)*Math.cos(elevation)-depth*Math.sin(elevation);
    c.transform(1,0,-.16*depth,vertical,0,0);
    c.rotate(sweep);
    return vertical;
}
function wing(far,phase) {
    at(far?106:120,far?147:150,0,()=>{
        if (far) c.scale(.83,.94);
        // The smaller hindwing trails the forewing on a shorter arc.
        c.save();
        projectWing(far,phase-.24,.34);
        draw('M0 0 C19 -92 93 -76 86 -35 Q83 -18 69 -17 C63 5 31 16 0 0Z',earth,5);
        draw('M21 -4 Q51 -12 54 -38 Q67 -30 80 -46 Q80 -25 63 -24 Q53 -4 21 -4',sand);
        oval(55,-16,5,4,bone);
        c.restore();
        const span=projectWing(far,phase,.53);
        const outline='M0 0 C-22 -13 -50 -76 -39 -109 C-27 -145 31 -148 50 -116 C70 -82 40 -32 0 0Z';
        draw(outline,far || span<0?joint:earth,5);
        draw('M-37 -92 C-40 -147 52 -149 54 -94 Q45 -70 27 -80 Q10 -60 -8 -77 Q-29 -67 -37 -92',far?stone:edge);
        draw('M-36 -101 C-26 -143 38 -142 51 -107 Q43 -87 23 -95 Q8 -77 -10 -93 Q-28 -86 -36 -101',far?earth:sand);
        draw('M-31 -108 Q-16 -138 21 -129 Q-12 -129 -31 -108',bone);
        draw('M-31 -79 Q-25 -60 -7 -66 Q10 -50 30 -69 Q39 -64 48 -75 Q42 -53 27 -58 Q9 -39 -9 -57 Q-26 -54 -31 -79',joint);
        oval(9,-106,16,17,earth);
        draw('M15 -119 C-10 -119 -6 -88 20 -101 C8 -88 -8 -99 -3 -112 Q2 -122 15 -119',bone);
        oval(-19,-106,4,5,bone);
        oval(35,-107,4,5,bone);
        draw('M-16 -48 Q0 -42 1 -12 Q-12 -28 -16 -48 M10 -17 Q11 -44 30 -49Z',far?earth:sand);
        if (span<0) draw(outline,'rgba(70,63,55,0.22)');
    });
}
function head(phase) {
    for (const far of [true,false]) {
        at(far?56:76,123,(far?-.2:.23)+.14*Math.sin(phase-.85),()=>{
            draw('M0 0 C-14 -34 0 -49 22 -49',null,7);
            draw('M-3 -8 Q-12 -43 20 -49',null,2.5,far?stone:sand);
            oval(22,-49,8,6,far?stone:edge,4);
        });
    }
    // Puffy ruff and a rounded face with no exposed teeth.
    draw('M87 116 C94 99 112 102 117 113 C133 107 141 119 136 131 C155 140 144 157 136 158 C141 174 124 185 113 179 C102 191 84 179 85 169Z',bone,5);
    draw('M119 118 Q138 117 130 136 Q149 145 129 155 Q135 176 114 173 Q105 185 95 168 Q118 164 112 148 Q130 139 119 118',edge);
    draw('M43 149 C39 132 51 115 68 115 C77 102 96 107 98 118 C115 117 120 135 111 145 C118 164 95 179 70 174 Q42 173 43 149Z',earth,5);
    draw('M45 146 Q46 119 70 118 Q82 104 95 119 Q114 119 109 137 Q98 125 86 130 Q74 122 64 131 Q54 130 45 146',sand);
    draw('M46 151 Q52 160 69 154 Q85 163 106 147 Q99 174 67 171 Q49 170 46 151',edge);
    draw('M65 120 Q76 106 88 113 Q77 112 74 119 Q84 115 90 121 Q77 119 71 125Z',edge);
    oval(68,143,13,16,ink);
    oval(67,144,10,12,eye);
    oval(65,142,8,10,ink);
    oval(62,137,3.7,4,bone);
    oval(70,148,2,2,bone);
    oval(92,151,6,3,sand);
    draw('M49 156 Q53 161 58 157',null,2.7);
}
function paint(f) {
    const canvas=createCanvas(w*4,h*4);
    c=canvas.getContext('2d');
    c.scale(4,4);
    c.lineJoin=c.lineCap='round';
    const phase=tau*f/frames, bob=8*Math.cos(phase-.95);
    // Lift follows the downstroke. Pitch the entire body around the wing roots.
    at(105,154+bob,-.06+.055*Math.sin(phase-.4),()=>{
        c.translate(-120,-150);
        wing(true,phase);
        foldedLegs(true);
        oval(150,153,48,26,earth,5);
        draw('M145 132 Q162 154 144 176 L157 176 Q175 157 156 131Z',sand);
        draw('M172 135 Q188 154 171 173 L182 169 Q195 154 182 140Z',stone);

        foldedLegs(false);
        wing(false,phase);
        head(phase);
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
        if (!i) fs.writeFileSync(__dirname+'/sicklewing.png',input);
        const frame = await sharp(input).resize(w,h).png().toBuffer();
        const alpha = await sharp(frame).extractChannel('alpha').raw().toBuffer();
        if (alpha.some((a,j) => a && (j%w < 2 || j%w >= w-2 || j < 2*w || j >= (h-2)*w)))
            throw new Error('Insufficient margin in frame ' + i);
        layers.push({input:frame,left:w*i,top:0});
        await sharp(frame).flatten({background:'#1C1F29'}).toFile(work+'/'+i+'.png');
    }
    await sharp({create:{width:w*frames,height:h,channels:4,background:'#00000000'}})
        .composite(layers).png().toFile('art/enemies/sicklewing/walk.png');
    gif('%d.png',20,'walk');
}
render();
