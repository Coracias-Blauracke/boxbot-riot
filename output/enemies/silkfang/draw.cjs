// Silkfang. node output/enemies/silkfang/draw.cjs [preview_directory]
// Suggested frame: 50 x 30 world units, floor at y = 27.5, 16 frames at 20 fps.
const fs=require('node:fs'),path=require('node:path');
const {execFileSync}=require('node:child_process');
const root=path.resolve(__dirname,'..');
const {createCanvas,Path2D}=require('@napi-rs/canvas');
const filter=require(path.join(root,'gif_filter.cjs'));
const {outline:ink,joints,shell_earth:earth,shell_wet_earth:dark,shell_sand:sand,
  shell_edge:edge,bone,eye,shell_clay:clay}=require(path.join(root,'palettes/loess.cjs'));
const {PI,sin,cos,hypot,acos,atan2}=Math,tau=2*PI;
const N=16;
const out=process.argv[2] ? path.resolve(process.argv[2]) : __dirname;
const art=process.argv[2] ? out : path.resolve(__dirname,'../../../art/enemies/silkfang');
const W=344,H=206,lift=-64;
const frame=createCanvas(W*3,H*3), c=frame.getContext('2d');
c.scale(1.5,1.5);
c.translate(0,lift);
c.lineCap=c.lineJoin='round';
function paint(p, fill, width = 0, stroke = ink) {
  if (typeof p === 'string') p = new Path2D(p);
  if (fill) { c.fillStyle = fill; c.fill(p); }
  if (width) { c.lineWidth = width; c.strokeStyle = stroke; c.stroke(p); }
}
function oval(x, y, rx, ry, fill, width = 0, angle = 0) {
  const p = new Path2D();
  p.ellipse(x, y, rx, ry, angle, 0, tau);
  paint(p, fill, width);
}
function local(x, y, angle, draw) {
  c.save();
  c.translate(x, y);
  c.rotate(angle);
  draw();
  c.restore();
}

// Four compact pairs frame the cheek. All eight feet have their own
// tracks. Solve the knee between the shoulder and the moving ankle.
const legs = [
  // shoulder, toe, femur, tibia, phase
  [271,347,219,119,137, 0],
  [345,350,310,103,127, 9],
  [415,350,469,106,124, 2],
  [482,339,595,122,139,11]
];

const farLegs = [
  [332,350,260,120,136,0],
  [410,350,350,102,115,9],
  [354,350,411,104,121,2],
  [431,351,516,132,142,11]
];

// The shadow edge belongs to the stationary plate, not the turning thigh.
const hipShadow = 'M-37 -15 Q-16 36 33 -3 Q16 35 -4 30 Q-32 26 -37 -15Z';
const thighMask = new Path2D('M-240 -240 H240 V240 H-240Z ' + hipShadow);

function leg(index, far, frameIndex, rise, pull) {
  const [hip, base, foot, a, , delay] = far ? farLegs[index] : legs[index];
  const x = hip + pull;
  const side = index < 2 ? -1 : 1;
  const phase = (16*frameIndex/N + delay + (far ? 8 : 0)) % 16;
  const swing = Math.max(0, phase - 10.5) / 5.5;
  const travel = phase <= 10.5 ? phase / 10.5 - .5 : .5*cos(PI*swing**1.45);
  const y = base + rise;
  const ax = foot + (far ? 46 : [46,46,46,46][index])*travel;
  const ay = 402 - (far ? 7 : 0) - [32,19,25,30][index]*sin(PI*swing)**1.5;
  const reach=far?[281,360,411,513]:[242,344,433,560];
  const kx=reach[index]+pull+20*travel+side*7*sin(PI*swing);
  const ky=y-Math.sqrt(a*a-(kx-x)**2)-9*sin(PI*swing);
  const theta=atan2(ky-y,kx-x);
  const shade = far ? joints : dark, mid = far ? dark : earth;
  const light = far ? earth : sand;
  c.save();
  if (!far) {
    c.translate(x,y);
    c.clip(thighMask,'evenodd');
    c.translate(-x,-y);
  }
  local(x, y, theta, () => {
    c.scale(a/130, side*(far ? .81 : 1));
    if (!far) {
      // Leave the hip end open so the thigh flows into the coxa.
      paint('M-10 -8 Q11 -24 40 -14 Q70 -8 132 -10 L132 8 C89 4 57 8 26 15 Q-2 24 -10 -8Z',dark);
      paint('M15 -17 Q23 -19 40 -14 Q70 -8 132 -10 L132 8 C89 4 57 8 26 15 Q15 18 6 16',null,7);
      paint('M-10 -19 Q1 -15 15 -14 Q26 -12 40 -10 L111 -7 Q60 -4 30 5 C7 11 4 20 -10 19 Q-23 0 -10 -19Z',earth);
      paint('M-6 -7 Q11 -16 43 -8 Q21 -9 14 -3 Q6 2 -6 -7Z M51 -6 L91 -6 L58 -3Z',sand);
      return;
    }
    paint('M-10 -12 C18 -31 42 -6 76 -9 Q110 -15 134 -10 L132 8 C89 4 54 11 22 17 Q-9 22 -10 -12Z', shade, 8);
    paint('M-5 -9 Q8 -21 38 -10 Q54 -4 117 -8 Q71 -4 37 5 Q6 14 -5 -9Z', mid);
    paint('M2 -10 Q11 -17 36 -9 L22 -8 L31 -4 Q12 1 2 -10Z M52 -3 L104 -7 L63 0Z', light);
  });
  c.restore();
  local(kx, ky, atan2(ay-ky,ax-kx), () => {
    c.scale(hypot(ay-ky,ax-kx)/160, side*(far ? .8 : 1.18));
    const shin = 'M-12 0 C-11 -15 12 -18 38 -15 L59 -26 L54 -14 Q91 -11 109 -6 L120 -12 L117 -4 L162 -4 L162 6 Q104 1 65 8 Q27 17 6 13 Q-10 12 -12 0Z';
    paint(shin, shade, 7);
    paint('M-8 0 Q-3 -18 49 -11 L55 -19 L51 -10 Q98 -6 143 1 Q66 -4 37 6 Q2 17 -8 0Z', mid);
    paint('M-6 0 Q-4 -14 37 -11 L28 -6 L79 -6 Q31 -4 11 5 Q0 8 -6 0Z', light);
    if (!far) paint('M-4 -1 Q2 -10 23 -10 Q8 -6 4 1Z M58 -3 L94 -4 L68 -1Z', edge);
    paint('M0 13 Q11 9 23 10 Q11 13 8 18Z', ink);
  });
  local(ax, ay, side*.52*sin(PI*swing), () => {
    c.scale(side, 1);
    paint('M-8 0 Q-1 -13 8 -3 Q7 19 18 38 Q-7 26 -8 0Z', mid, 6);
    paint('M-3 -2 L5 -4 Q3 19 13 32 Q-1 17 -3 -2Z', far ? sand : edge);
  });
}


function glare(x,scale) {
  local(x,0,0,()=>{
    c.scale(scale,scale<0?.85:1);
    const socket=new Path2D('M-32 1 Q-5 -3 34 -27 Q38 10 12 22 Q-15 33 -32 1Z');
    paint(socket,ink,5);
    c.save();
    c.clip(socket);
    paint('M-25 3 Q0 -1 30 -20 Q29 10 9 18 Q-10 25 -25 3Z',eye);
    oval(-3,4,10,19,ink,0,-.16);
    oval(-7,5,3.8,4,bone);
    paint('M15 10 L26 -5 Q23 8 15 10Z',bone);
    c.restore();
    paint('M-32 -5 Q-11 -7 5 -19 L2 -15 L36 -33 Q15 -12 -32 -5Z',sand);
    paint('M-25 -5 Q3 -12 23 -24 Q4 -9 -25 -5Z',edge);
  });
}
function face(t) {
  local(126,328+3*sin(2*t-.7),.055+.045*sin(2*t-.4),()=>{
    c.scale(1.37,1.28);
    // Low folds along the crown share one outline with the temple.
    const head='M-70 -1 Q-70 -23 -60 -35 Q-61 -49 -46 -50 Q-43 -66 -28 -62 C-24 -75 -9 -78 -1 -68 Q15 -78 24 -63 Q39 -65 44 -52 Q63 -46 71 -20 L62 -21 Q74 6 50 31 L57 35 Q30 53 -10 46 Q-68 44 -70 -1Z';
    paint(head,dark,9);
    paint('M-66 1 Q-65 -23 -56 -33 Q-57 -46 -44 -46 Q-41 -60 -27 -58 Q-17 -75 -3 -64 Q13 -72 22 -59 Q37 -60 41 -48 Q55 -43 63 -25 L43 -31 Q59 -14 53 3 Q46 35 -6 38 Q-59 35 -66 1Z',earth);
    // The folds sweep down the dome and flatten just above the brow.
    paint('M-55 -32 Q-54 -46 -44 -46 Q-49 -38 -55 -32Z',sand);
    paint('M-46 -31 C-44 -42 -46 -58 -29 -59 C-37 -54 -34 -39 -43 -31 Q-47 -27 -46 -31Z',sand);
    paint('M-30 -57 C-33 -48 -30 -38 -42 -30 C-33 -41 -37 -50 -30 -57Z',dark);
    paint('M-29 -36 C-23 -46 -33 -66 -15 -70 Q-7 -71 -4 -64 C-20 -68 -12 -44 -25 -35 Q-32 -30 -29 -36Z',sand);
    paint('M-25 -30 C-8 -41 -17 -62 -4 -63 C-11 -54 -6 -37 -25 -30Z',dark);
    paint('M-4 -41 C2 -48 -4 -64 10 -66 Q16 -66 20 -60 C7 -66 12 -46 0 -40 Q-6 -36 -4 -41Z',sand);
    paint('M1 -36 C13 -43 9 -58 19 -59 Q15 -39 1 -36Z',dark);
    paint('M19 -37 C27 -44 21 -58 33 -57 Q37 -56 40 -51 C30 -56 33 -40 19 -37Z',sand);
    paint('M-42 -44 Q-41 -56 -33 -57 Q-38 -53 -42 -44Z M-24 -53 Q-24 -68 -12 -68 Q-20 -66 -24 -53Z M3 -55 Q4 -64 12 -64 Q7 -63 3 -55Z',edge);
    c.save();
    c.clip(new Path2D(head));
    coil('M-51 -67 Q-8 -25 59 -47',7);
    silk([[-17,-83],[0,-53],[49,-40],[69,-8]],5,[[.68,1]]);
    silk([[18,-74],[34,-49],[43,-41],[72,-32]],3,[[.55,.62]]);
    c.restore();
    paint(head,null,5);
    silk([[-33,-60],[-9,-39],[20,-48],[54,-33]],3,[[.68,.78]]);
    glare(-46,-.62);
    glare(10,1);
    paint('M-58 17 Q-49 27 -34 22 Q-48 38 -58 17Z',sand);
    paint('M-9 24 Q27 34 47 -5 Q49 12 33 23 L42 21 Q20 42 -9 33Z',sand,3.5,dark);
    paint('M3 29 Q21 30 35 17 Q26 31 3 29Z',edge);
    // Each chelicera has a rounded base and a separate inward hook.
    for (const side of [-1,1]) {
      local(-25+side*22, 38, side*.18*sin(2*t+.6), () => {
        c.scale(side*(side < 0 ? .84 : 1), .75);
        paint('M-11 0 Q32 -3 13 32 Q6 42 -10 50 Q1 30 -11 15Z', earth, 7);
        paint('M-5 10 L13 9 Q17 22 -4 42 Q3 26 -5 10Z', bone);
        paint('M-18 6 Q-25 -14 -5 -18 Q16 -23 23 1 Q25 15 13 19 Q7 5 -18 6Z', earth, 6);
        paint('M-15 2 Q-19 -13 -3 -14 Q11 -16 16 1 Q4 -7 -15 2Z', sand);
        paint('M-13 -4 Q-10 -14 1 -11Z', edge);
      });
    }
  });
}

// Use the same curve to locate knots and loose fibres in every pose.
function along([a,b,d,e],t) {
  const u=1-t;
  return a.map((v,i)=>u*u*u*v+3*u*u*t*b[i]+3*u*t*t*d[i]+t*t*t*e[i]);
}

// A solid core with soft clumps of silk and short loops along its edge.
// The loops follow the local tangent and keep their positions as it bends.
function silk(points,width,clumps) {
  const [a,b,d,e]=points;
  const path = new Path2D(`M${a} C${b} ${d} ${e}`);
  c.save();
  c.translate(0,1.7);
  paint(path,null,width+2,earth);
  c.restore();
  paint(path,null,width,edge);
  c.save();
  c.translate(0,-.8);
  paint(path,null,width*.7,bone);
  c.restore();
  for (const [t,size] of clumps) {
    const [x,y]=along(points,t);
    const [px,py]=along(points,t+.005);
    local(x,y,atan2(py-y,px-x),()=>{
      c.scale(Math.abs(size),size);
      paint('M-16 0 Q-12 -5 -8 -4 Q-4 -9 2 -6 Q8 -7 11 -3 L17 0 Q9 3 6 3 Q0 7 -6 3 Q-12 3 -16 0Z',edge);
      paint('M-16 0 Q-10 -6 -7 -4 Q-3 -11 2 -6 Q7 -8 10 -2 L16 0 Q9 0 6 2 Q1 0 -3 2 Q-9 0 -16 0Z',bone);
      paint('M-17 0 Q-7 -13 7 -3 M-5 1 Q8 10 18 0',null,1.6,bone);
    });
  }
}

// Overlapping turns of silk. The lower edge falls into shadow while
// the upper fibres catch the light on the convex face of each cocoon.
function coil(path,width) {
  const p = new Path2D(path);
  paint(p,null,width+2,earth);
  paint(p,null,width,edge);
  c.save();
  c.translate(0,-width*.19);
  paint(p,null,width*.55,bone);
  c.restore();
}


function mantle(t){
  const tilt=.052*sin(2*t-.7);
  function anchor(x,y){
    return [348+(x-348)*cos(tilt)-(y-282)*sin(tilt),
            282+(x-348)*sin(tilt)+(y-282)*cos(tilt)];
  }
  local(348,282,tilt,()=>{
    c.translate(-348,-282);
    const shell=new Path2D('M265 253 C271 154 346 77 456 77 C546 77 601 124 601 193 C601 264 549 313 460 319 C364 325 294 301 265 253Z');
    paint(shell,dark,11);
    c.save();
    c.clip(shell);
    paint('M256 230 C277 106 427 30 543 88 C626 156 561 288 406 290 Q321 283 256 230Z',earth);
    paint('M273 194 C318 85 450 46 536 97 C580 145 514 235 390 244 Q301 241 273 194Z',sand);
    paint('M304 166 Q370 61 509 92 Q449 108 404 155 L415 135 Q369 147 359 179 L365 157Z',edge);
    paint('M401 164 Q504 111 547 124 L505 140 L522 141 Q476 187 408 196 L441 173Z',earth);
    paint('M437 179 Q462 143 509 136 Q494 170 437 179Z',clay);
    coil('M253 196 Q428 44 608 150',15);
    coil('M274 222 Q437 57 635 176',6);
    coil('M316 108 Q401 254 617 236',19);
    coil('M325 92 Q409 241 631 220',6);
    coil('M279 245 Q499 258 600 85',17);
    coil('M300 268 Q504 253 627 68',7);
    coil('M408 62 Q594 142 530 315',16);
    coil('M434 64 Q601 148 549 297',5);
    coil('M279 149 Q370 325 623 259',12);
    silk([[356,100],[383,192],[532,274],[620,256]],6,[[.38,1.2],[.44,-.7],[.81,1.4]]);
    silk([[326,242],[477,238],[512,130],[543,76]],7,[[.36,1.25],[.52,-.9],[.85,1.2]]);
    silk([[441,63],[507,157],[536,251],[522,320]],5,[[.47,1.1],[.84,-1.3]]);
    silk([[274,223],[364,148],[450,95],[578,95]],5,[[.41,1.45],[.8,-1]]);
    c.restore();
    paint(shell,null,8);
  });
  const thorax=new Path2D('M106 281 Q132 176 242 174 Q335 171 418 270 L405 265 Q436 300 487 293 Q444 342 342 323 Q210 343 106 281Z');
  paint(thorax,dark,9);
  c.save();
  c.clip(thorax);
  paint('M101 266 Q154 141 306 176 L425 275 Q337 235 300 271 L311 260 Q250 270 216 313Z',earth);
  paint('M118 230 Q214 112 362 225 Q312 211 255 232 L274 214 Q197 225 169 264Z',sand);
  coil('M204 158 Q297 175 358 340',15);
  coil('M223 151 Q329 204 373 345',6);
  coil('M138 261 Q214 193 355 212',10);
  silk([[156,293],[236,185],[337,248],[417,301]],6,[[.47,1.35],[.6,-1]]);
  c.restore();
  paint(thorax,null,6);
  silk([[143,247],[206,145],[310,191],anchor(387,118)],4,[[.38,1],[.986,.85]]);
  silk([[307,250],[347,271],[405,306],anchor(469,273)],5,[[.5,1.3],[.58,-.8],[.98,.83]]);
  silk([[153,238],[261,251],[310,213],anchor(364,169)],7,[[.26,1.25],[.5,-1],[.73,1.4],[.98,.92]]);
  silk([[155,243],[284,273],[373,256],anchor(422,208)],5,[[.57,1.15],[.66,-.83],[.98,.92]]);
}
function draw(i) {
  const t = tau*i/N;
  const rise=5*sin(2*t), pull=3*sin(t);
  c.clearRect(0,-lift,W*2,H*2);
  for (let j=0;j<4;j++) leg(j,true,i,rise+18,pull);
  local(pull,rise,0, () => {
    c.translate(0,18);
    paint('M119 331 Q156 260 301 263 L539 267 C571 372 477 412 364 396 Q205 404 119 331Z',dark,9);
    // Each belly plate supports one leg, sharing its colour at the joint.
    for (const [x,y] of legs) {
      local(x,y,0,()=>{
        paint('M-42 -38 Q-42 32 0 34 Q40 31 39 -38Z',earth,7);
        paint(hipShadow,dark);
      });
    }
    mantle(t);
  });
  local(pull+3*sin(2*t-.5),rise+3*cos(2*t),0, () => face(t));
  // The inner legs pass in front of the outer pair on recovery.
  for (const j of [0,3,1,2]) leg(j,false,i,rise+18,pull);
}

fs.mkdirSync(out,{recursive:true});
fs.mkdirSync(art,{recursive:true});
const sheet=createCanvas(200*N,120),p=createCanvas(600,360),g=p.getContext('2d'),frames=[];
for(let i=0;i<N;i++){
  draw(i);
  if(!i)fs.writeFileSync(path.join(out,'silkfang.png'),frame.toBuffer('image/png'));
  sheet.getContext('2d').drawImage(frame,200*i,0,200,120);
  g.fillStyle='#1C1F29';g.fillRect(0,0,600,360);
  g.fillStyle='rgba(0,0,0,.4)';g.beginPath();g.ellipse(300,330,257,25,0,0,tau);g.fill();
  g.drawImage(frame,0,0,600,360);
  frames.push(p.toBuffer('image/png'));
}
fs.writeFileSync(path.join(art,'walk.png'),sheet.toBuffer('image/png'));
execFileSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate','20','-vcodec','png','-i','pipe:0','-filter_complex',filter,'-loop','0',path.join(out,'walk.gif')],{input:Buffer.concat(frames)});
