// Shared vector art and joint motion for the layered Lyrehorn.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const { outline: ink, shell_wet_earth: dark, shell_earth: earth,
    shell_clay: clay, shell_light_sand: light, shell_ochre: ochre,
    shell_sand: sand, shell_edge: edge, bone, eye: amber } = require('../palettes/loess.cjs');
const { sin, cos, PI, hypot, atan2, acos } = Math;
const tau = PI * 2;
// The charge that climbs the horns and the sparks at release. Every colour of
// the attack light is here, so recolouring it is these lines and nothing else.
// The orb itself is the game's projectile: keep its tint in
// content/projectiles/horn_orb.tres the same hue.
const glow = {
    fade: '#ff3a2600',   // transparent leading edge of the rising light
    light: '#ffd3c9',    // hot band at the front of the charge
    mid: '#ff5a3c',      // the body of the charge
    deep: '#b81c12',     // the base, deepest in the horn
    vein: '#ffbdae',     // the bright line up each horn
    spark: '#ff7d62',    // release sparks, alternating with...
    flash: '#fff0ea'     // ...the white-hot ones
};
const scale = 4;
const release = 20;
let c, anchor, brace, kick, settle, blink, heat, spread, age;
function canvas(width,height) {
    const cv=createCanvas(width*scale,height*scale);
    c=cv.getContext('2d');
    c.scale(scale,scale);
    c.lineJoin=c.lineCap='round';
    return cv;
}
function ease(x) {
    const t=Math.max(0,Math.min(1,x));return t*t*(3-2*t);
}
function power(i) {
    age=i-release;
    const charge=ease(i/18);
    brace=charge*(1-ease((age+1)/3));
    kick=ease(age/2)*(1-ease((age-2)/5));
    settle=ease((age-4)/4)*(1-ease((age-8)/6));
    blink=ease((age+1)/2)*(1-ease((age-1)/3));
    heat=ease(i/10)*(1-ease(age/5));
    spread=.19*brace+.25*kick-.055*settle;
}
function current(fork){
    if (!heat) return;
    c.save(); c.clip(new Path2D(fork));
    const top=30+111*ease((age+release)/19);
    const gradient=c.createLinearGradient(0,-top-5,0,-top+35);
    gradient.addColorStop(0,glow.fade);gradient.addColorStop(.24,glow.light);
    gradient.addColorStop(.54,glow.mid);gradient.addColorStop(1,glow.deep);
    c.globalAlpha=.72*heat;
    c.fillStyle=gradient;c.fillRect(-65,-top-5,130,top-12);
    c.globalAlpha=heat;
    for(const dir of [-1,1]){
        c.save();c.scale(dir,1);
        c.beginPath();c.rect(-5,-top,80,top);c.clip();
        draw('M1 -34 Q3 -49 22 -53 Q61 -64 34 -116',null,2.4,glow.vein);
        c.restore();
    }
    c.restore();
}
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
    draw('M11 -55 Q18 -51 17 -42 M30 -65 Q36 -56 46 -53 M36 -81 Q47 -77 57 -80 M37 -99 Q46 -96 54 -101',null,1.7,dark);
    c.restore();
}
function eye(x, y, scale) {
    at(x,y,.44,()=>{
        c.scale(scale,scale);
        const shut=.15*brace+.98*blink;
        c.save();
        if(shut>0){
            c.beginPath(); c.ellipse(0,0,15,18,0,0,tau); c.clip();
            oval(0,0,15,18,clay);
            const top=-20+21*shut, bottom=20-19*shut;
            c.beginPath();
            c.moveTo(-21,top);c.quadraticCurveTo(0,top+7*shut,21,top);
            c.lineTo(21,bottom);c.quadraticCurveTo(0,bottom+7*shut,-21,bottom);c.closePath();
            c.clip();
        }
        oval(0,0,15,18,dark,3);
        oval(-1,-1,12,15,ochre);
        oval(-2,-4,10.5,11.5,amber);
        for (const [a,b] of [[-8,-4],[0,-4],[-4,3],[4,3],[4,-11]]) {
            at(a,b,0,()=>draw('M-3.5 0 L0 -5 L3.5 0 L0 5Z',light));
        }
        oval(-6,-9,4,5,bone);
        oval(0,-12,2,2,bone);
        c.restore();
        if(shut>0){
            c.beginPath(); c.ellipse(0,0,15,18,0,0,tau);c.clip();
            for(const h of [-20+21*shut,20-19*shut]){
                c.beginPath();c.moveTo(-21,h);c.quadraticCurveTo(0,h+7*shut,21,h);
                c.lineWidth=2.6;c.strokeStyle=ink;c.stroke();
            }
        }
    });
}
function face() {
    draw('M-31 -6 Q-25 -37 5 -34 Q35 -33 36 -4 Q37 24 6 30 Q-35 33 -31 -6Z',earth,4.5);
    draw('M-29 1 Q-30 -30 -3 -31 Q24 -33 30 -9 Q22 21 -6 24 Q-24 24 -29 1',clay);
    c.save();
    // Brow ridges and cheek shadows follow the eye sockets.
    draw('M-28 6 Q-21 17 -8 3 Q-4 -1 -6 -11 Q-9 5 -28 6 M-4 0 Q-3 15 11 15 Q24 14 29 -4 Q13 12 -4 0',earth);
    draw('M-23 -22 Q-13 -32 -6 -26 L-9 -21 Q-15 -25 -23 -22 M4 -26 Q18 -30 25 -17 Q15 -24 5 -21Z',ochre);
    draw('M14 15 Q26 12 30 1 Q25 15 11 19Z',dark);
    c.translate(-4,-3); c.scale(.97*(1+spread),.96-.045*kick);
    const m=c.getTransform();
    anchor={x:(m.e-85*m.c)/scale,y:(m.f-85*m.d)/scale};
    // A single outline keeps the fork continuous across the forehead.
    const fork = 'M0 -46 Q6 -52 17 -57 Q34 -63 36 -79 Q40 -100 28 -125 Q63 -101 56 -69 Q52 -46 26 -41 Q10 -38 8 -29 L5 -22 L0 -16 L-5 -22 L-8 -29 Q-10 -38 -26 -41 Q-52 -46 -56 -69 Q-63 -101 -28 -125 Q-40 -100 -36 -79 Q-34 -63 -17 -57 Q-6 -52 0 -46Z';
    draw(fork,dark);
    // One uninterrupted face leaves a continuous shadow under both branches.
    draw('M0 -43 Q7 -51 18 -55 Q36 -62 38 -78 Q42 -98 33 -118 Q56 -98 51 -73 Q49 -53 24 -47 Q6 -42 5 -32 L3 -24 L0 -20 L-3 -24 L-5 -32 Q-6 -42 -24 -47 Q-49 -53 -51 -73 Q-56 -98 -33 -118 Q-42 -98 -38 -78 Q-36 -62 -18 -55 Q-7 -51 0 -43Z',clay);
    for (const sign of [-1,1]) {
        c.save(); c.scale(sign,1);
        draw('M14 -52 Q34 -59 38 -73 L33 -61 L26 -55Z M39 -82 Q42 -100 34 -116 Q45 -103 44 -94Z',ochre);
        c.restore();
    }
    current(fork);
    hornSeams(-1);
    hornSeams(1);
    draw('M-6 -36 Q0 -33 6 -36 M-4.8 -29 Q0 -27 4.8 -29',null,1.7,dark);
    draw(fork,null,3.8);
    c.restore();
    eye(-24,-5,.87);
    eye(13,-6,.90);
    if (age>=0 && age<5) oval(-6,16,3.8,3+kick,ink);
    else draw('M-18 12 Q-10 23 5 15 M-19 15 L-17 11 M3 14 L7 17',null,2.4);
}
function abdomen(drawThighs) {
    // Short, swept tufts break the round silhouette. Keep the underside in shadow.
    draw('M112 161 Q104 150 114 136 Q111 122 124 117 Q129 100 144 99 Q159 84 177 87 L174 91 Q199 84 207 102 Q224 104 227 121 L224 120 Q239 130 236 148 L232 146 Q239 166 227 175 Q229 191 210 196 Q200 208 181 204 Q166 212 151 200 Q134 201 127 187 Q112 184 112 161Z',dark,4.6);
    drawThighs();
    draw('M115 165 Q108 150 117 137 Q115 123 126 119 Q131 103 146 101 Q160 88 174 90 L170 94 Q197 87 205 105 Q222 106 224 123 L220 122 Q234 132 233 145 L228 142 Q234 159 222 165 L225 165 Q218 182 199 180 Q188 184 182 181 Q177 188 166 188 L169 185 Q159 185 154 179 Q150 185 138 185 L141 182 Q136 187 125 189 L127 185 Q116 184 115 165Z',earth);
    draw('M118 180 Q122 185 127 185 L125 189 Q136 187 141 182 L138 185 Q150 185 154 179 M166 188 Q177 188 182 181',null,1.9,dark);
    draw('M122 171 Q126 164 132 171 L128 170Z M165 177 Q169 173 173 178 L168 177Z',sand);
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
function neck(jaw){
        const neck='M134 160 Q90 170 76 146 L61 151 Q72 190 131 186Z';
        draw(neck,earth);
        c.save();
        c.clip(new Path2D(neck));
        draw('M60 150 L76 146 Q86 163 129 162 L129 177 Q77 179 60 150Z',clay);
        draw('M68 171 Q77 166 83 154 M78 180 Q86 172 89 159 M94 185 Q101 177 102 161',null,2,dark);
        c.restore();
        draw(neck,null,3.6);
        at(70,154,jaw-.112*brace+.02*kick+.014*settle,()=>{
            c.translate(-5,-22);
            face();
        });
}
function leg(i, far, frame, pose, lower=false) {
    // Roll from rear to front, offsetting the other tripod by eight frames.
    const n=(frame+[0,9,2][i]+(far?8:0))%16;
    const u=Math.max(0,(n-10)/6);
    const step=n<=10?n/10-.5:.5*cos(PI*u);
    const lift=[10,8,10][i]*sin(PI*u)**2;
    const dir=i===0?-1:1;
    const hipX=(far?[136,155,192]:[131,150,197])[i];
    const hipY=(far?183:190)+[6,1,-1][i];
    const {x,y}=pose.point(hipX,hipY);
    const tx=(far?[112,140,196]:[100,159,228])[i]+step*22;
    const ty=(far?230:235)-lift;
    const hook=i===2?1:-1;
    const ax=tx-hook*6,ay=ty-12;
    const dx=ax-x,dy=ay-y,d=hypot(dx,dy),thigh=24,shin=36;
    if(d>=thigh+shin || d<=shin-thigh) throw Error([frame,i,far,d].join(' '));
    const a=atan2(dy,dx)-dir*acos((d*d+thigh*thigh-shin*shin)/(2*d*thigh));
    const kx=x+thigh*cos(a),ky=y+thigh*sin(a);
    for (const outline of [true,false]) {
        const w=outline?3.7:0;
        if (!lower) at(x,y,a,()=>{
            c.scale(1,dir);
            draw('M-2 -4 Q1 -7 8 -6 Q16 -3 25 -5 L26 4 Q10 12 1 7 L-2 -4Z',far?dark:earth,w);
            if(!outline) {
                draw('M0 -1 Q3 -6 7 -4 Q15 0 23 -4 Q13 5 5 5 Q2 4 0 -1Z',far?earth:clay);
                draw('M0 3 Q4 8 15 3 L10 7 Q2 9 0 3',dark);
            }
        });
        if (!far && !lower) continue;
        at(ax,ay,0,()=>{
            c.scale(hook,1);
            draw('M-4 0 Q-4 8 6 12 Q3 6 4 0 C4 -6 -4 -6 -4 0Z',far?earth:sand,w);
            if(!outline)draw('M-3 0 Q-1 6 4 10 Q-4 7 -3 0',far?dark:earth);
        });
        at(kx,ky,atan2(ay-ky,ax-kx),()=>{
            c.scale(1,dir);
            const inner='M36 3 Q27 2 22 4 L24 7 Q13 6 6 4 Q2 3 -1 4';
            draw(inner+' C-11 5 -9 -7 1 -9 Q16 -12 36 -4 Q38 -1 36 3Z',far?dark:earth,w);
            if(outline)return;
            draw('M-5 1 Q-5 -9 9 -8 Q20 -7 33 -3 Q18 -4 10 1 Q4 4 -5 1',far?earth:clay);
            draw('M8 3 Q15 -2 31 -1 L21 2 L22 5Z',dark);
            draw('M-5 1 Q-6 -6 5 -7 L10 -6 Q4 -5 1 0Z',far?earth:sand);
            draw('M10 -8 Q13 -3 9 4',null,1.5,dark);
            draw(inner,null,2.1);
            draw('M36 -4 Q38 -1 36 3',null,1.5,ink);
        });
    }
}
function gait(i) {
    const p=tau*i/16, beat=2*p+.45;
    const sway=1.5*sin(p-.4),rise=2.7*cos(beat)+.42*cos(2*beat-.4);
    const tilt=.033*sin(p-.65)+.012*sin(beat);
    const pose={point(x,y){
        return {x:158+sway+(x-158)*cos(tilt)-(y-190)*sin(tilt),
                y:184+rise+(x-158)*sin(tilt)+(y-190)*cos(tilt)};
    }};
    return {beat,sway,rise,tilt,pose,
        swing:.041*sin(beat-.95)-.027*sin(p),
        jaw:.032*sin(p-.8)-tilt-.033*sin(beat-1.35)};
}
function body(i) {
    const cv=canvas(224,240);
    c.translate(-80,-16);
    const {beat,sway,rise,tilt,pose}=gait(i);
    const world=c.getTransform();
    for(let j=2;j>=0;j--)leg(j,true,i,pose);
    at(158+sway,184+rise,tilt,()=>{
        c.translate(-158,-180);
        draw('M117 176 Q123 154 173 176 L199 196 Q133 221 117 186Z',dark,4);
        draw('M120 181 Q128 196 179 192 L165 200 Q126 205 120 181',earth);
        draw('M134 174 Q131 194 147 204',null,2,dark);
        at(163,186,.025*sin(beat-.7),()=>{
            c.translate(-163,-186);
            c.translate(114,204);
            c.scale(Math.SQRT2,Math.SQRT2);
            c.translate(-114,-204);

            // The entire coat covers both the neck and the hip pivots.
            abdomen(()=>{
                c.save();
                c.setTransform(world);
                for(let j=2;j>=0;j--)leg(j,false,i,pose);
                c.restore();
            });
        });
    });
    for(let j=2;j>=0;j--)leg(j,false,i,pose,true);
    return cv;
}

// The head sheet uses (-36,-32) as its top left in drawing coordinates.
// Walking supplies a rigid transform around the jaw for the timed clip.
// Idle poses already contain this motion, so they need only a translation.
function head(i,attack=false) {
    const cv=canvas(208,240);
    power(attack?i:0);
    const {sway,rise,tilt,swing,jaw}=gait(i);
    c.save();
    c.translate(36,32);
    if(!attack) {
        c.translate(158+sway,184+rise);
        c.rotate(tilt);
        c.translate(-158,-180);
    }
    c.translate(99,177);
    c.rotate(attack ? .085*brace+.14*kick-.05*settle : swing);
    c.translate(-99,-177);
    const m=c.getTransform();
    const angle=tilt+swing+jaw;
    const px=(m.a*70+m.c*154+m.e)/scale;
    const py=(m.b*70+m.d*154+m.f)/scale;
    // Rotate the attack sheet around its neutral jaw (106,186).
    const mount={x:px-106*cos(angle)+186*sin(angle),
                 y:py-106*sin(angle)-186*cos(angle),angle};
    neck(attack?0:jaw);
    c.restore();
    // Brief release accents on the character layer.
    if(age>=0 && age<4) {
        at(anchor.x,anchor.y,0,()=>{
            c.globalAlpha=1-age*.24;
            for(let j=0;j<7;j++){
                const angle=j*tau/7+.22;
                at(0,0,angle,()=>{
                    c.translate(32+age*7,0);
                    draw('M0 0 L6 -2 L15 0 L6 2Z',j%2?glow.spark:glow.flash);
                });
            }
        });
    }
    return {cv,anchor,mount};
}
module.exports={body,head,release};
