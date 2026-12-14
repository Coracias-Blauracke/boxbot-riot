// Lyrehorn. Run from the project root with the Scuttleback toolchain.
const fs = require('node:fs');
const path = require('node:path');
const sharp = require('sharp');
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const { execFileSync } = require('node:child_process');
const { outline: ink, shell_wet_earth: dark, shell_earth: earth,
    shell_clay: clay, shell_light_sand: light, shell_ochre: ochre,
    shell_sand: sand, shell_edge: edge, bone, eye: amber } = require('../palettes/loess.cjs');
const { sin, cos, PI, hypot, atan2, acos } = Math;
const tau = PI * 2;
let c;
function draw(d, fill, width = 0, stroke = ink) {
    const p = new Path2D(d);
    if (fill) { c.fillStyle = fill; c.fill(p); }
    if (width) { c.strokeStyle = stroke; c.lineWidth = width; c.stroke(p); }
}
function at(x, y, angle, paint) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    paint();
    c.restore();
}
function oval(x, y, rx, ry, fill, width = 0) {
    c.beginPath();
    c.ellipse(x,y,rx,ry,0,0,tau);
    c.fillStyle = fill;
    c.fill();
    if (width) { c.strokeStyle = ink; c.lineWidth = width; c.stroke(); }
}
function hornSeams(side) {
    c.save();
    c.scale(side, 1);
    draw('M11 -52 Q15 -49 15 -45 M34 -61 Q39 -60 42 -55 M42 -79 L51 -78 M42 -94 L49 -96',null,1.7,dark);
    c.restore();
}
function eye(x, y, scale) {
    at(x,y,.44,()=>{
        c.scale(scale,scale);
        oval(0,0,15,18,dark,3);
        oval(-1,-1,12,15,ochre);
        oval(-2,-4,10.5,11.5,amber);
        for (const [a,b] of [[-8,-4],[0,-4],[-4,3],[4,3],[4,-11]]) {
            at(a,b,0,()=>draw('M-3.5 0 L0 -5 L3.5 0 L0 5Z',light));
        }
        oval(-6,-9,4,5,bone);
        oval(0,-12,2,2,bone);
    });
}
function face() {
    draw('M-31 -6 Q-25 -37 5 -34 Q35 -33 36 -4 Q37 24 6 30 Q-35 33 -31 -6Z',earth,4.5);
    draw('M-29 1 Q-30 -30 -3 -31 Q24 -33 30 -9 Q22 21 -6 24 Q-24 24 -29 1',clay);
    c.save();
    c.translate(-4,-3);
    // A single outline keeps the fork continuous across the forehead.
    const fork = 'M0 -44 Q4 -49 14 -53 Q40 -60 41 -78 Q45 -96 33 -119 Q57 -96 51 -70 Q48 -51 24 -44 Q7 -39 6 -29 L4 -22 L0 -16 L-4 -22 L-6 -29 Q-7 -39 -24 -44 Q-48 -51 -51 -70 Q-57 -96 -33 -119 Q-45 -96 -41 -78 Q-40 -60 -14 -53 Q-4 -49 0 -44Z';
    draw(fork,dark);
    // One uninterrupted face leaves a continuous shadow under both branches.
    draw('M0 -41 Q5 -49 15 -51 Q41 -58 43 -77 Q46 -93 37 -112 Q52 -93 48 -74 Q46 -56 21 -49 Q4 -44 3.5 -32 L2 -24 L0 -20 L-2 -24 L-3.5 -32 Q-4 -44 -21 -49 Q-46 -56 -48 -74 Q-52 -93 -37 -112 Q-46 -93 -43 -77 Q-41 -58 -15 -51 Q-5 -49 0 -41Z',clay);
    hornSeams(-1);
    hornSeams(1);
    draw('M-4.5 -36 Q0 -34 4.5 -36 M-3.2 -29 Q0 -27.6 3.2 -29',null,1.7,dark);
    draw(fork,null,3.8);
    c.restore();
    eye(-24,-5,.87);
    eye(13,-6,.90);
    draw('M-18 12 Q-10 23 5 15 M-19 15 L-17 11 M3 14 L7 17',null,2.4);
}
function abdomen() {
    // Short, swept tufts break the round silhouette. Keep the underside in shadow.
    draw('M112 161 Q104 150 114 136 Q111 122 124 117 Q129 100 144 99 Q159 84 177 87 L174 91 Q199 84 207 102 Q224 104 227 121 L224 120 Q239 130 236 148 L232 146 Q239 166 227 175 Q229 191 210 196 Q200 208 181 204 Q166 212 151 200 Q134 201 127 187 Q112 184 112 161Z',dark,4.6);
    draw('M115 165 Q108 150 117 137 Q115 123 126 119 Q131 103 146 101 Q160 88 174 90 L170 94 Q197 87 205 105 Q222 106 224 123 L220 122 Q234 132 233 145 L228 142 Q234 159 222 165 L225 165 Q218 182 199 180 Q189 193 174 184 Q164 192 147 180 L150 185 Q132 184 130 172 Q120 175 115 165Z',earth);
    draw('M116 142 Q115 124 126 119 Q132 103 146 101 Q159 88 174 90 L170 94 Q191 89 201 101 Q191 98 184 104 L188 105 Q181 110 169 107 Q156 120 148 116 L151 120 Q134 119 130 133 Q123 131 116 142Z',sand);
    draw('M130 115 Q135 104 146 104 L140 110Z M149 101 Q161 90 172 91 L159 96Z M179 97 Q187 92 194 97 L186 97Z',edge);
    // Crescent shadows sit on the trailing edge of each clump.
    draw('M126 143 Q124 119 141 122 Q150 123 149 134 Q143 124 136 130Z M149 117 Q159 98 175 112 Q180 117 175 126 Q175 110 149 117Z M181 111 Q196 102 201 118 Q194 109 181 111Z',dark);
    draw('M128 140 Q131 119 145 128 Q136 129 133 138Z M152 118 Q165 106 173 116 L164 115 L166 118 L158 121Z M183 113 Q195 108 197 118 Q190 113 183 113Z',sand);
    draw('M132 134 Q135 126 142 128Z M154 117 Q161 110 169 114Z',edge);
    draw('M156 132 C173 133 179 156 157 155 L160 158 Q143 158 143 149 Q155 158 163 148 Q168 142 156 132 M183 128 Q203 120 205 140 Q205 148 197 149 Q208 130 183 128 M209 126 Q225 127 220 145 L216 148 Q221 135 209 126 M181 151 Q202 153 197 169 Q190 180 173 171 Q193 174 193 163 Q192 156 181 151 M209 150 Q224 160 204 171 Q216 160 209 150',dark);
    draw('M137 142 Q140 134 147 137 L144 141Z M146 135 Q151 130 155 137Z M157 137 Q166 139 162 145 L155 141Z M182 133 Q190 124 198 135 L191 134 L192 138Z M210 130 Q216 130 216 137Z M177 158 Q182 152 188 160 L181 159 L182 161Z',sand);
    draw('M126 142 Q128 126 139 125 M152 113 Q167 103 174 116 M187 126 Q200 124 203 136 M166 144 Q168 152 158 154 M214 152 Q222 161 210 167',null,2.1);
}
// Solve each knee from a planted toe target and two fixed segment lengths.
function leg(i, far, phase, bob) {
    const t = (phase + [0,.5,0][i] + (far ? .5 : 0)) % 1;
    const u = Math.max(0,(t-.5625)/.4375);
    const stride = t < .5625 ? 24*t-6.75 : 6.75-13.5*u+3.8*sin(tau*u);
    const x = [131,158,198][i] + (far ? -9 : 0), y = 202+bob - (far ? 8 : 0);
    const foot = [105,171,218][i] + (far ? [17,-11,2][i] : 0) + stride;
    const floor = (far ? 225 : 233)-6*sin(PI*u);
    const dx = foot-x, dy = floor-y, r = hypot(dx,dy);
    if (r < 20 || r > 62) throw Error("Unreachable foot target");
    const a = atan2(dy,dx) + (i===0 ? 1 : -1)*acos((r*r+21*21-41*41)/(42*r));
    const kx = x+21*cos(a), ky = y+21*sin(a);
    at(x,y,a,()=>{
        draw('M0 -5 Q11 -7 21 -4 L21 4 Q11 8 0 5 Q-8 0 0 -5Z',far ? earth : clay,3.4);
    });
    at(kx,ky,atan2(floor-ky,foot-kx),()=>{
        draw('M-3 -5 Q10 -8 41 -2 L41 2 Q21 3 2 6 Q-9 5 -3 -5Z',far ? earth : clay,3.4);
        // The seam and rounded knee plate rotate with the shin.
        draw('M21 -4 Q23.5 0 21 3',null,2,far ? ink : dark);
        draw('M-3 -7 Q4 -9 10 -3 Q13 0 9 4 Q3 9 -4 6 Q-11 0 -3 -7Z',far ? dark : earth,2.8);
        draw('M-5 3 Q1 6 10 -1 Q8 5 1 6 Q-4 6 -5 3Z',far ? ink : dark);
    });
    at(foot,floor,0,()=>draw('M-2 -4 Q-9 -3 -13 2 L3 2 L2 -4Z',far ? dark : earth,2.5));
}
function frame(i) {
    const cv = createCanvas(1024,1024);
    c = cv.getContext('2d');
    c.scale(4,4);
    c.lineJoin = c.lineCap = 'round';
    const phase = i/16, p = tau*phase, bob = 2*sin(2*p);
    for (let j=2;j>=0;j--) leg(j,true,phase,bob);
    at(0,bob+10,0,()=>{
        draw('M91 177 Q116 154 173 176 L199 202 Q118 230 91 187Z',earth,4);
        draw('M109 173 Q108 193 126 202 M134 174 Q131 194 147 207',null,2,dark);
    });
    // The collar and neck share a rigid base. Only the head pivots at the jaw.
    at(0,10 + .25*bob,0,()=>{
        draw('M87 186 Q82 167 99 161 Q113 156 119 173 L120 187 Q112 203 94 194Z',dark,4);
        draw('M95 165 Q111 154 118 174 Q117 188 101 191 L90 187Z',earth);
        draw('M90 187 C80 182 88 159 101 164 C112 170 101 193 90 187Z',dark,2.8);
        const neck = 'M103 163 Q84 165 76 146 L61 151 Q66 179 94 185 Q104 185 103 163Z';
        draw(neck,clay);
        c.save();
        c.clip(new Path2D(neck));
        draw('M68 171 Q77 166 83 154 M78 180 Q86 172 89 159',null,2,dark);
        c.restore();
        draw(neck,null,3.6);
        at(70,154,.032*sin(p-.8),()=>{
            c.translate(-5,-22);
            face();
        });
        // The near lip meets the neck at a fixed point.
        draw('M97 163 C111 165 101 190 87 185 Q96 197 112 185 Q126 162 101 161Z',earth);
        draw('M96 163 C111 165 101 190 87 185',null,3.2);
        draw('M87 185 C98 202 126 183 114 166 Q108 157 97 162',null,3.8);
    });
    // Let the moving tufts cover the rear of the collar, behind the near legs.
    at(167,185+bob,.045*sin(2*p-.6),()=>{
        c.translate(-167,-175);
        abdomen();
    });
    for (let j=2;j>=0;j--) leg(j,false,phase,bob);
    return cv;
}
async function render() {
    const tmp = '.godot/lyrehorn', art = 'art/enemies/lyrehorn';
    for (const dir of [tmp,art]) fs.mkdirSync(dir,{recursive:true});
    const cells = [];
    for (let i=0;i<16;i++) {
        const cv = frame(i), raw = cv.toBuffer('image/png');
        if (!i) fs.writeFileSync(path.join(__dirname,'lyrehorn.png'),raw);
        cells.push({input:await sharp(raw).resize(256).png().toBuffer(),left:i*256,top:0});
        const preview = createCanvas(576,576), g = preview.getContext('2d');
        g.fillStyle = '#1C1F29';
        g.fillRect(0,0,576,576);
        g.fillStyle = '#0000004d';
        g.beginPath();
        g.ellipse(288,503,215,47,0,0,tau);
        g.fill();
        g.drawImage(cv,32,32,512,512);
        fs.writeFileSync(tmp+'/'+i+'.png',preview.toBuffer('image/png'));
    }
    await sharp({create:{width:4096,height:256,channels:4,background:'#00000000'}})
        .composite(cells).png().toFile(art+'/walk.png');
    execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',tmp+'/%d.png',
        '-filter_complex','split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none',
        '-loop','0',path.join(__dirname,'walk.gif')]);
}
render().catch(e=>{ console.error(e); process.exitCode=1; });
