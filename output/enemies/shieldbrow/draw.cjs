// Run from the project root using the Scuttleback toolchain in ENEMY_ART_GUIDE.md.
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const sharp = require('sharp');
const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const w = 256, h = 160, frames = 16, tau = 2 * Math.PI;
const ink = '#181614', joint = '#463F37', stone = '#85827A', sand = '#AA9471';
const earth = '#70553E', edge = '#C3AF8B', bone = '#D8CBAE', eye = '#D4A34F';
const work = '.godot/shieldbrow';
let c;
function draw(d, fill, width = 0, stroke = ink) {
    const p = new Path2D(d);
    if (fill) { c.fillStyle = fill; c.fill(p); }
    if (width) { c.strokeStyle = stroke; c.lineWidth = width; c.stroke(p); }
}
function at(x, y, angle, paint) {
    c.save(); c.translate(x, y); c.rotate(angle); paint(); c.restore();
}
const chalk = '#EFE6D1';
// Coordinates follow the supplied side view. Draw each shell from tail to neck.
function stud(x,y,r) {
    at(x,y,0,()=>{
        c.scale(r/14,r/14);
        draw('M-14 0 A14 14 0 1 1 14 0 A14 14 0 1 1 -14 0',joint,5);
        draw('M-10 -2 A9 9 0 1 1 8 -3 Q3 9 -10 -2',stone);
        draw('M-9 -4 Q-5 -13 3 -8 L-2 -2Z',bone);
    });
}
function spine(x,y,angle,size,cap) {
    at(x,y,angle,()=>{
        c.scale(size,size);
        draw('M-12 8 Q21 -30 80 -18 L108 -3 L51 12Z',joint);
        draw('M0 0 Q12 -43 78 -79 Q57 -42 70 -14 Q37 10 0 0Z',earth,8);
        draw('M3 -2 Q18 -46 72 -73 L38 -23 L30 0Z',sand);
        draw('M5 -3 Q14 -39 72 -73 L29 -31 L24 -15 L22 -27Z',cap);
        draw('M37 0 L54 -35 L48 -7 L59 -11Z',joint);
    });
}
function abdomen() {
    draw('M263 315 Q390 175 809 234 L950 332 L1020 394 Q985 505 825 462 L742 449 Q605 498 490 449 Q308 489 263 400Z',joint,12);
    draw('M302 391 L422 344 L393 422 L339 440 L396 441 L431 411 L484 443 Q397 483 302 419Z',stone,7);
    draw('M523 404 L586 373 L563 438 L597 466 L538 454Z',earth,6);
    draw('M825 375 L913 403 L869 470 L833 452 L865 442Z',stone,7);
    draw('M921 360 L961 409 L930 468 L898 470 L921 432Z',earth,7);
    draw('M935 340 Q1001 377 1060 349 Q1039 395 989 406 L927 402Z',sand,10);
    draw('M945 370 Q985 333 1014 377 Q1040 391 1101 380 Q1056 452 969 435 L944 413Z',earth,10);
    draw('M961 409 Q995 365 1030 393 L1090 386 Q1048 423 978 416Z',sand);
    draw('M984 407 L1017 389 L1052 401Z',bone);
}
function shell(cap) {
    spine(902,276,.64,.65,bone);
    draw('M849 207 Q935 233 975 324 L963 360 L986 372 L961 414 L924 408 L882 364 L838 296Z',earth,10);
    draw('M891 239 L930 259 L967 322 L951 358 L921 374 L939 336 L910 311Z',stone);
    draw('M910 250 L944 285 L965 322 L949 314Z',edge);
    stud(921,382,10);
    spine(809,159,.6,.77,bone);
    draw('M712 125 Q841 142 881 190 L907 216 L899 236 L911 293 L884 320 L891 347 L856 351 L806 324 L743 316 L688 221Z',earth,10);
    draw('M767 145 Q848 165 877 193 L899 218 L892 234 L903 285 L859 257 L827 250 L805 229Z',stone);
    draw('M781 149 Q851 169 884 208 L864 195 L887 236 L877 236 L894 269 L850 221 L802 196Z',edge);
    draw('M799 243 L877 270 L898 287 L860 275 L884 302 L844 278 L812 274Z',joint);
    draw('M805 303 L860 338 L883 340 L860 345Z',sand);
    spine(849,223,.63,.36,bone);
    stud(862,321,11);
    spine(652,96,.41,.88,bone);
    draw('M547 103 Q655 51 777 122 L772 139 L797 199 L819 231 L793 260 L778 292 L786 317 L742 317 L705 335 L615 305Z',earth,11);
    draw('M604 90 Q682 76 771 124 L766 140 L791 197 L812 227 L764 222 L754 226 L669 197Z',stone);
    draw('M626 92 Q696 84 768 125 L741 122 L768 142 L793 207 L771 187 L744 179 L772 211 L733 196 L699 195 L665 146Z',sand);
    draw('M627 93 L657 87 L700 103 L665 100 L705 114 L666 112Z',bone);
    draw('M681 202 L758 223 L811 230 L791 253 L769 282 L727 248 L749 274 L689 250Z',joint);
    draw('M684 288 L715 321 L764 309 L777 313 L740 312 L706 329Z',edge);
    spine(700,144,.68,.43,bone);
    stud(748,296,13);
    draw('M357 124 Q489 39 620 68 L617 88 L647 116 L671 171 L694 199 L676 237 L691 260 L671 299 L686 342 L648 348 L574 325 L467 321Z',earth,11);
    draw('M403 103 Q506 48 614 72 L611 89 L639 117 L665 172 L687 196 L619 201 L585 204 L543 213 L484 197Z',stone);
    draw('M430 94 L496 68 L560 63 L531 83 L472 91 L534 112 L504 113 L612 104 L553 126 L544 151 L482 158Z',sand);
    draw('M597 83 L618 97 Q654 128 663 174 L685 196 L625 199 L658 185 L640 138Z',edge);
    draw('M515 207 L548 214 L586 204 L612 216 L686 200 L671 236 L686 257 L638 243 L663 258 L599 237 L627 260 L563 241 L600 270 L541 243Z',joint);
    draw('M559 288 L611 320 L672 332 L646 343 L570 321Z',stone);
    draw('M541 209 L582 196 L598 200Z',bone);
    spine(489,74,.18,1.1,cap);
    spine(559,134,.47,.8,bone);
    stud(638,301,13);
    spine(267,162,-.53,.5,bone);
    draw('M245 207 L250 171 Q315 101 426 65 L444 101 L506 130 L507 169 L516 216 L514 233 L549 275 L583 296 L568 331 L538 351 L482 328 Q441 332 400 365 L353 330 L307 251Z',earth,12);
    draw('M255 172 Q328 104 424 73 L438 105 L500 134 L504 185 L472 202 L446 229 L407 239 L384 258 L325 210Z',stone);
    draw('M255 172 Q328 104 424 73 L436 101 L411 85 L365 111 L392 109 L345 144 L407 129 L463 111 L471 118 L409 151 L364 169 L328 189 L296 169Z',sand);
    draw('M267 161 L316 129 L301 151 L328 177 L364 167 L329 185 L291 164Z',bone);
    draw('M458 123 L499 133 L475 150 L453 178 L430 169Z',edge);
    draw('M457 223 L474 197 L501 185 L508 219 L497 209Z',joint);
    draw('M362 293 L415 282 L463 307 L438 271 L479 284 L502 265 L540 288 L572 296 L535 338 L478 315 L401 353 L360 322Z',stone);
    draw('M365 314 L400 343 L472 317 L435 274 L489 320 L538 335 L569 303 L539 343 L482 323 Q436 332 401 358Z',edge);
    draw('M416 262 Q421 232 439 249 L425 250Z',joint);
    spine(315,138,-.21,1.05,cap);
    spine(403,179,.21,.69,bone);
    stud(402,319,14);
    stud(531,303,14);
    draw('M245 202 Q268 136 329 196 L357 237 L330 347 L356 371 L313 412 L244 399Z',ink,9);
}
function head(p,cap) {
    draw('M133 346 L269 244 L360 222 L338 325 L353 355 L315 400 L260 405 L203 432 L145 425Z',joint,11);
    at(170,392,.054*Math.sin(p),()=>{
        draw('M0 -21 Q-50 -17 -71 8 Q-95 22 -130 20 Q-65 76 -7 33Z',sand,10);
        draw('M-14 -14 Q-48 -12 -66 12 L-117 23 L-63 31 L-31 16Z',bone);
        draw('M-61 47 L-29 17 L-15 33Z',earth);
    });
    at(259,394,.095*Math.sin(p-.6),()=>{
        draw('M-36 -16 Q18 -32 38 3 Q11 38 39 61 L-50 107 Q-119 106 -164 73 Q-40 79 -36 38 L-57 22Z',earth,11);
        draw('M-34 -11 L11 -12 L23 6 L4 35 L24 58 L-26 72 L-55 99 L-116 92 L-151 77 L-72 70 L-24 42Z',sand);
        draw('M-32 4 L-4 -5 Q-11 60 -77 76 L-33 70 L-62 85 L-119 85 L-149 77 Q-47 85 -31 36Z',bone);
        draw('M-139 78 Q-69 82 -40 61 L-60 76 L-99 82Z',cap);
        draw('M-49 99 L-62 87 L-52 90 L-19 69Z',joint);
    });
    draw('M132 367 L198 338 L289 295 L272 362 L206 414 L169 406 L142 424Z',earth,8);
    draw('M138 392 L161 408 L155 445 Q135 427 138 392Z',sand,7);
    draw('M187 383 Q223 417 174 447 L169 409Z',sand,8);
    draw('M186 393 L181 432 L173 411Z',bone);
    draw('M171 351 L240 298 L288 299 Q276 371 197 365Z',ink,9);
    draw('M178 347 Q200 317 255 308 Q238 379 178 347Z',eye,5);
    draw('M191 347 L236 328 Q215 359 191 347Z',bone);
    draw('M202 329 L217 322 L214 347Z',ink);
    draw('M200 399 L222 365 Q278 358 282 304 L321 293 L336 340 L355 353 L314 396 L267 378 L247 392 L221 395 L209 410Z',stone,9);
    draw('M211 397 L228 370 Q273 363 285 332 L279 353 L304 345 L337 355 L305 375 L267 368 L240 388Z',sand);
    draw('M225 384 L266 366 L248 382Z',edge);
    draw('M109 344 L143 266 L173 233 L210 209 L231 179 Q253 214 296 193 L318 230 L363 209 Q354 270 313 310 Q246 289 190 342 L167 372 L126 389Z',joint,11);
    draw('M114 345 L148 267 L178 230 L212 211 L233 185 Q248 216 293 198 L242 254 Q307 253 358 217 L315 274 L268 284 L226 307 L174 329 L135 379Z',stone);
    draw('M150 274 L183 234 L210 219 L233 187 L245 205 L214 236 L260 212 L294 197 L242 254 L199 286 L230 271 L169 328 L132 357Z',sand);
    draw('M171 329 Q226 249 268 254 L238 267 Q310 255 355 218 L309 267 L250 287 L270 276Z',edge);
    draw('M157 344 L208 299 L193 320 L248 294 L317 271 L299 293 Q212 298 170 362 L136 378Z',earth);
    draw('M162 344 L221 302 L252 293 L212 312Z',bone);
    draw('M234 282 Q238 265 253 268Z',joint);
    draw('M181 239 Q168 223 181 188 Q191 206 213 213 Q204 238 181 239Z',earth,8);
    draw('M182 201 L201 224 L186 236Z',bone);
    draw('M122 337 L97 311 L75 301 Q41 247 50 177 Q84 242 110 241 L123 237 L142 254 L166 260 Q181 311 122 337Z',earth,11);
    draw('M55 194 Q79 241 115 247 L124 243 L139 260 L163 264 L156 296 L119 281 L147 312 L126 315 L89 285 L79 294Z',sand);
    draw('M54 197 Q72 238 109 261 L80 246 L102 280 L75 260 L77 283Z',bone);
    draw('M54 196 L79 239 L68 233 L71 252Z',cap);
    draw('M96 289 L137 316 L121 329Z',joint);
}
function leg(i,far,f,bob) {
    const n=(f+[0,10,4][i]+(far?8:0))%frames;
    const t=Math.max(0,(n-11)/5), lift=Math.sin(Math.PI*t);
    const x=(far?[345,547,729]:[442,605,810])[i], y=370+bob;
    const u=(far?[276,506,739]:[440,640,880])[i]+(n<=11?8*n-44:44*Math.cos(Math.PI*t));
    const v=(far?527:570)-51*lift;
    // Solve the knee at the intersection of two circles around hip and ankle.
    const dx=u-x, dy=v-y, d=Math.hypot(dx,dy);
    const lengthScale = i===2 ? .93 : 1;
    const a=(d*d+(114**2-152**2)*lengthScale**2)/(2*d);
    const b=Math.sqrt((114*lengthScale)**2-a*a)*(i===2?-1:1);
    const k=x+(dx*a+dy*b)/d, l=y+(dy*a-dx*b)/d;
    const scale=far ? .76 : i===0 ? 1 : .84;
    at(x,y,-Math.atan2(k-x,l-y),()=>{
        c.scale(scale,lengthScale);
        draw('M-44 3 Q-45 -48 14 -44 Q59 -32 41 59 L51 93 L31 129 L-29 133 L-50 99 L-38 71Z',joint,10);
        draw('M-34 7 Q-22 -35 19 -28 L34 0 L23 46 L42 84 Q5 62 -38 87 L-27 53Z',far?joint:earth,7);
        if(!far) {
            draw('M-30 6 Q-21 -23 2 -21 L23 40 L10 29 L19 68 L-29 76 L-17 58Z',stone);
            draw('M-21 7 L-4 -10 L6 49Z',edge);
            draw('M-24 94 Q12 76 33 97 L26 114 L-16 116Z',stone,6);
        }
    });
    at(u,v,.28*lift,()=>{
        c.scale(scale,scale);
        draw('M-63 -16 L-14 -43 L38 -32 L61 6 L53 32 L-2 43 L-82 30Z',far?joint:stone,10);
        for(const [x,y,r] of [[-60,1,.61],[-23,13,.4],[26,15,-.3]]) at(x,y,r,()=>{
            draw('M-22 8 L-9 -12 L15 0 Q26 20 -17 48 Q-19 27 -22 8Z',far?earth:sand,8);
            draw('M-16 7 L-8 -5 L8 3 L-14 35Z',far?sand:bone);
            draw('M-12 38 L12 8 L10 21Z',joint);
        });
    });
    at(k,l,-Math.atan2(u-k,v-l),()=>{
        c.scale(scale,lengthScale);
        draw('M-46 12 Q-20 -17 34 3 L52 32 L43 88 L61 115 L44 150 Q-6 123 -58 147 L-69 118 L-43 80Z',far?joint:earth,10);
        if(far) return;
        draw('M-41 17 Q-13 -2 14 5 L-3 52 L14 37 L3 87 L23 128 Q-20 119 -53 136 L-61 118 L-35 78Z',stone);
        draw('M-38 23 L-6 6 L-26 65 L-28 43 L-41 78Z',edge);
        draw('M-61 119 L-13 81 L-20 99 L4 118 L-34 118Z',sand);
        draw('M-40 131 L-5 119 L38 138 L12 124 L31 87 L34 119 L48 133 L41 143Z',joint);
        if(!i) {
            spine(34,45,-.58,.59,bone);
            spine(12,71,-.5,.38,bone);
            spine(47,103,-.26,.39,bone);
        } else {
            draw('M-25 16 L6 -12 L30 8 L5 55Z',sand,7);
            draw('M-17 16 L5 -4 L-1 35Z',bone);
        }
    });
}
function paint(f) {
    const cap=chalk;
    const canvas=createCanvas(w*4,h*4);
    c=canvas.getContext('2d');
    c.scale(w*4/1140,w*4/1140);
    c.translate(0,34);
    c.lineJoin=c.lineCap='round';
    const p=tau*f/frames, bob=9*Math.cos(2*p);
    for(let i=2;i>=0;i--) leg(i,true,f,bob);
    at(0,bob,0,abdomen);
    for(let i=2;i>=0;i--) leg(i,false,f,bob);
    at(0,bob,0,()=>{
        at(570,348,.018*Math.sin(2*p),()=>{ c.translate(-570,-348); shell(cap); });
        at(327,328,.049*Math.sin(2*p-.8),()=>{ c.translate(-327,-328); head(p,cap); });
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
        if (!i) fs.writeFileSync(__dirname+'/shieldbrow.png',input);
        const frame = await sharp(input).resize(w,h).png().toBuffer();
        const alpha = await sharp(frame).extractChannel('alpha').raw().toBuffer();
        if (alpha.some((a,j) => a && (j%w < 2 || j%w >= w-2 || j < 2*w || j >= (h-2)*w)))
            throw new Error('Insufficient margin in frame ' + i);
        layers.push({input:frame,left:w*i,top:0});
        await sharp(frame).flatten({background:'#1C1F29'}).toFile(work+'/'+i+'.png');
    }
    await sharp({create:{width:w*frames,height:h,channels:4,background:'#00000000'}})
        .composite(layers).png().toFile('art/enemies/shieldbrow/walk.png');
    gif('%d.png',20,'walk');
}
render();


