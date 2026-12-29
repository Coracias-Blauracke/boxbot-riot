// Ironbloom. Run from the project root with the toolchain in docs/art_guide.md.
const fs = require('node:fs'), path = require('node:path');
const {execFileSync} = require('node:child_process');
const {createCanvas, Path2D, loadImage} = require('@napi-rs/canvas');
const sharp = require('sharp');
const {outline:ink, joints:joint, shell_earth:earth, shell_sand:sand,
 shell_edge:edge, shell_stone:stone, shell_wet_earth:dark, bone, eye,
 shell_basalt:basalt, shell_clay:clay, shell_light_sand:lightSand} = require('../palettes/loess.cjs');
const {PI, sin, cos} = Math, tau = PI*2;
let c;
function paint(d, fill, width=0, stroke=ink) {
 const p = new Path2D(d);
 if (fill) { c.fillStyle=fill; c.fill(p); }
 if (width) { c.lineWidth=width; c.strokeStyle=stroke; c.stroke(p); }
}
function at(x,y,r,s,fn) {
 c.save(); c.translate(x,y); c.rotate(r); c.scale(s,s); fn(); c.restore();
}
function oval(x,y,rx,ry,fill,w=0) {
 c.beginPath(); c.ellipse(x,y,rx,ry,0,0,tau);
 c.fillStyle=fill; c.fill();
 if(w) { c.strokeStyle=ink; c.lineWidth=w; c.stroke(); }
}

// Hips, resting toe, thigh and shin lengths. The far tripod lands higher.
const legs=[
 [155,312,65,84,76], [264,315,198,70,69], [348,305,325,65,66],
 [228,342,274,48,53], [328,339,386,56,54], [422,316,489,67,65]
];
// The coxa extends under the lowest scutes and cups the moving femur.
function coxa(x,y,outline) {
 at(x,y,0,1,()=>{
  paint('M-23 -56 L13 -56 C0 -31 5 -11 17 0 Q11 13 1 12 Q-24 -2 -23 -56Z',dark,outline?8:0);
  if(!outline)paint('M-17 -42 Q-13 -6 5 4 Q-5 -9 -7 -28Z',earth);
 });
}
// The femur hangs below the shell and tapers into the folded knee.
function femur(x,y,kx,ky,dir,far,outline) {
 at(x,y,Math.atan2(ky-y,kx-x),1,()=>{
  c.scale(Math.hypot(kx-x,ky-y)/70,dir*(far?.8:1));
  paint('M-12 -17 C12 -19 20 3 45 -4 Q74 -10 72 5 C42 9 23 30 4 15 Q-9 7 -12 -17Z',far?joint:dark,outline?8:0);
  if(outline)return;
  paint('M-6 -13 Q13 -14 23 0 Q33 6 62 -3 Q22 22 9 10Z',far?dark:earth);
  paint('M3 -10 Q13 -8 19 2 L13 1Z M30 7 L58 0 L40 8Z',far?earth:sand);
 });
}
// A curved tibia folds over the femur. Its trailing edge carries a spur.
function tibia(kx,ky,ax,ay,dir,far,outline) {
 at(kx,ky,Math.atan2(ay-ky,ax-kx),1,()=>{
  c.scale(Math.hypot(ax-kx,ay-ky)/70,dir*(far?.82:1));
  const shin='M4 5 Q-11 7 -8 -3 Q-6 -12 13 -15 Q37 -21 71 -7 L75 6 Q56 1 43 4 L51 13 L25 7 Q15 5 4 5Z';
  paint(shin,far?joint:earth,outline?8:0);
  if(outline)return;
  c.save();
  c.clip(new Path2D(shin));
  paint('M-4 3 C-4 -10 19 -16 42 -12 Q13 -10 5 1Z',far?earth:sand);
  paint('M12 1 Q33 -9 63 0 L40 0 L44 7 L32 3Z',far?ink:dark);
  if(!far)paint('M-3 -5 Q6 -13 21 -12 L5 -7Z',edge);
  c.restore();
  // Restore the top rim after both fills, even at maximum flexion.
  paint('M-8 -3 Q-6 -12 13 -15 Q-4 -11 -8 1Z',ink);
  // Keep the inside edge visible over the thigh without circling the knee.
  paint('M4 5 Q15 5 25 7 L51 13 L43 4 Q56 1 73 6',null,4.5);
 });
}
function leg(i,frame,bob) {
 const far=i<3, [x,hip,toe,l1,l2]=legs[i], y=hip+bob;
 // Stagger the pairs from back to front; opposite legs stay half a cycle apart.
 const p=(frame+8*(i%2)+i%3)%16, swing=Math.max(0,(p-10)/6);
 const stride=p<=10?p/10-.5:.5*cos(PI*swing);
 const lift=[24,20,27][i%3]*sin(PI*swing)**2;
 const tx=toe+42*stride, ty=(far?399:414)-lift;
 // Keep the hook rigid and solve the leg back from its tip.
 const dir=toe<x?-1:1, ax=tx-dir*5, ay=ty-39;
 // Solve the outward-bending knee from the planted ankle.
 const dx=ax-x,dy=ay-y,d=Math.hypot(dx,dy);
 if(d>=l1+l2 || d<=Math.abs(l1-l2)) throw Error('Leg out of reach: '+i+' at '+frame);
 const along=(l1*l1-l2*l2+d*d)/(2*d), h=Math.sqrt(l1*l1-along*along);
 const kx=x+(along*dx+dir*h*dy)/d, ky=y+(along*dy-dir*h*dx)/d;
 // Draw the silhouette first, then layer the shin over the thigh.
 for(const outline of [true,false]) {
  if(!far)coxa(x,y,outline);
  femur(x,y,kx,ky,dir,far,outline);
  at(ax,ay,0,1,()=>{
   c.scale(dir,1);
   paint('M-5 -3 C-4 9 12 13 5 39 Q25 16 5 -4Z',far?earth:sand,outline?7:0);
   if(!outline)paint('M3 3 Q16 10 10 27 Q11 15 3 3Z',far?joint:bone);
  });
  tibia(kx,ky,ax,ay,dir,far,outline);
 }
}


// Pointed scutes grow from broad sockets. Each plate hinges at its root.
function scalePlate(x,y,angle,length,width,t,row) {
 const tilt=.042*sin(t*2-x*.015-row*.75);
 at(x,y,angle+tilt,1,()=>{
  c.scale(length/140,width/100);
  paint('M-9 -24 Q24 -57 79 -53 L140 -9 L102 39 Q49 61 -6 34Z',dark,7);
  paint('M-5 -23 Q26 -54 78 -49 L134 -9 L63 2 L-5 24Z',row===2?clay:sand);
  paint('M-3 27 L62 6 L134 -6 L99 35 Q56 54 -3 32Z',earth);
  paint('M21 -35 Q45 -48 78 -49 L132 -10 L77 -28Z',row===2?edge:bone);
  paint('M31 9 L73 -26 L131 -9 L65 -5Z',row===1?edge:row===0?lightSand:sand);
  paint('M49 -37 L77 -46 L102 -29 L76 -38Z',row===0?bone:lightSand);
  oval(89,22,5,5,earth,3);
  oval(88,20,2.4,2,edge);
 });
}
const rows=[
 [[341,144,-.3,136,82],[254,150,-.56,168,104],[178,163,-.86,155,103],[113,211,-1.03,162,94],[89,233,-1.35,120,74]],
 [[384,215,-.33,128,88],[298,218,-.42,183,117],[207,229,-.53,185,120],[135,245,-.6,167,108]],
 [[396,271,-.19,109,77],[326,280,-.2,155,100],[240,286,-.16,166,108],[168,286,-.1,153,100]]
];
function shell(t) {
 paint('M89 220 Q124 103 274 82 Q455 60 478 191 Q496 313 335 320 Q166 358 89 286Z',joint,9);
 paint('M152 280 Q315 272 459 243 Q427 316 311 319 L189 327Z',dark,6);
 for(let row=0;row<rows.length;row++) {
  for(const plate of rows[row]) scalePlate(...plate,t,row);
 }
}
// The crown is a fan of stone blades, shorter on the far cheek.
function petal(angle,length,width) {
 at(0,0,angle,1,()=>{
  c.scale(length/125,width/70);
  paint('M34 -23 L79 -36 L125 -4 L84 31 L38 22Z',basalt,7);
  paint('M39 -19 L78 -32 L118 -5 L81 2 L40 16Z',stone);
  paint('M43 17 L81 6 L114 -2 L81 24Z',joint);
  paint('M51 -20 L78 -31 L114 -6 L76 -17Z',edge);
  paint('M69 -26 L78 -29 L98 -16 L79 -22Z',bone);
  paint('M44 16 L81 4 L118 -4 L79 10Z',sand);
 });
}
function face(t) {
 at(122+3*cos(t),277+3*sin(2*t+.45),.035*sin(t-.4),1,()=>{
  oval(7,-1,76,71,joint,7);
  for(const blade of [[2.44,93,50],[1.97,99,51],[1.19,110,58],[.62,128,63],
    [3.3,101,56],[3.92,111,59],[4.4,122,66],[4.98,147,82],[5.58,149,74],[6.19,154,70]]) petal(...blade);
  paint('M-54 -23 Q-21 -69 51 -43 L76 -8 L61 30 L27 54 L-29 48 L-57 18Z',earth,7);
  paint('M-49 0 L-26 24 L12 33 L56 13 L38 39 L-16 42Z',sand);
  // A three-quarter view leaves the far eye narrower.
  for(const side of [-1,1]) {
   at(-11,0,0,1,()=>{
    c.scale(side===1?1:-.68,1);
    paint('M4 13 L57 -27 Q67 17 42 23 Q20 31 4 13Z',ink,5);
    paint('M11 12 L51 -16 Q54 15 37 17 Q21 21 11 12Z',eye);
    oval(26,3,6,9,ink);
    oval(35,3,3,3,bone);
    at(23,36,.12*sin(t+.6),1,()=>{
     paint('M-9 5 Q15 -17 22 3 Q25 16 -9 36 Q-1 19 -9 5Z',sand,6);
     paint('M-5 5 Q12 -10 17 3 L0 18Z',bone);
    });
   });
  }
  paint('M-61 -19 L-36 -53 L-5 -72 L44 -54 L69 -27 Q31 -22 -3 13 L-19 12Z',basalt,7);
  paint('M-55 -20 L-34 -49 L-9 -64 L-21 -22 L-18 6Z M-13 6 Q-21 -32 -3 -66 L34 -54 L5 -27Z M0 3 L11 -23 L41 -50 L60 -30Z',stone);
  paint('M-53 -21 L-33 -48 L-20 -54 L-34 -28Z M-13 -21 L-4 -62 L21 -53Z M16 -24 L41 -47 L52 -33Z',edge);
  paint('M-33 32 L-12 15 L12 27 L3 47 L-21 48Z',earth,5);
  paint('M-28 32 L-13 20 L3 28 L-13 38Z',sand);
 });
}
function frame(i) {
 const canvas=createCanvas(1620,1350);
 c=canvas.getContext('2d'); c.scale(3,3); c.lineJoin=c.lineCap='round';
 const t=tau*i/16, bob=4*cos(2*t);
 for(let j=0;j<3;j++)leg(j,i,bob);
 at(0,bob,0,1,()=>{
  paint('M158 275 L433 240 Q444 328 364 338 Q261 373 158 328Z',joint,7);
 });
 for(let j=3;j<6;j++)leg(j,i,bob);
 at(278,286+bob,.021*sin(t),1,()=>{
  c.translate(-278,-300); shell(t);
 });
 at(0,bob,0,1,()=>face(t));
 return canvas.toBuffer('image/png');
}

async function main() {
 const tmp=path.resolve('.godot/ironbloom'), art=path.resolve('art/enemies/ironbloom');
 for(const dir of [tmp,art])fs.mkdirSync(dir,{recursive:true});
 const cells=[];
 for(let i=0;i<16;i++){
  const raw=frame(i);
  if(!i)fs.writeFileSync(path.join(__dirname,'ironbloom.png'),raw);
  const input=await sharp(raw).resize(360).png().toBuffer();
  cells.push({input,top:0,left:i*360});
  const cv=createCanvas(620,470), g=cv.getContext('2d');
  g.fillStyle='#1C1F29'; g.fillRect(0,0,620,470);
  g.fillStyle='#10121b'; g.beginPath(); g.ellipse(310,424,242,31,0,0,tau); g.fill();
  g.drawImage(await loadImage(await sharp(raw).resize(540).png().toBuffer()),40,10);
  fs.writeFileSync(path.join(tmp,'walk'+i+'.png'),cv.toBuffer('image/png'));
 }
 await sharp({create:{width:5760,height:300,channels:4,background:'#00000000'}})
  .composite(cells).png().toFile(path.join(art,'walk.png'));
 execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',path.join(tmp,'walk%d.png'),
  '-filter_complex',require('../gif_filter.cjs'),
  '-loop','0',path.join(__dirname,'walk.gif')]);
}
main().catch(e=>{console.error(e);process.exitCode=1});

