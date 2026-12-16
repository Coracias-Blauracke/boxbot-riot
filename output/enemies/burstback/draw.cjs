// Burstback. Run from the project root with the toolchain in ENEMY_ART_GUIDE.md.
const fs=require('node:fs'),path=require('node:path'),sharp=require('sharp');
const {createCanvas,Path2D,loadImage}=require('@napi-rs/canvas');
const {execFileSync}=require('node:child_process');
const out=__dirname, tmp=path.resolve('.godot/burstback');
fs.mkdirSync(tmp,{recursive:true});
const {shell_sand:sand,shell_earth:earth,outline:ink,joints:joint,shell_edge:edge,bone,
 eye:amber,shell_light_sand:light,shell_ochre:ochre,shell_clay:clay,shell_wet_earth:dark}=require('../palettes/loess.cjs');
const {sin,cos,PI}=Math,T=2*PI;
const death=require('./death.cjs');
let c;
function draw(d,f,w=0,s=ink){
 const a=new Path2D(d);
 if(f){c.fillStyle=f;c.fill(a)}
 if(w){c.strokeStyle=s;c.lineWidth=w;c.stroke(a)}
}
function local(x,y,r,fn){c.save();c.translate(x,y);c.rotate(r);fn();c.restore()}
function oval(x,y,a,b,f,w=0,s=ink){
 c.beginPath();c.ellipse(x,y,a,b,0,0,T);c.fillStyle=f;c.fill();
 if(w){c.strokeStyle=s;c.lineWidth=w;c.stroke()}
}
// One membrane. The surface rolls beneath the branching folds of skin.
function sac(p,pose,fx){
 const charge=pose?.charge??0;
 local(340,260,.024*sin(p-.8),()=>{
  c.translate(-340,-260);
  c.translate(0,3*sin(2*p-1));
  draw('M145 178 C151 113 198 65 250 53 C306 14 378 20 427 54 C501 76 541 151 545 233 Q546 302 475 295 Q439 307 389 290 Q340 311 296 288 Q242 305 201 254Z',sand,9);
  draw('M158 165 Q171 86 255 58 C310 17 386 37 425 59 Q508 87 531 195 Q475 101 361 103Z',edge);
  const membrane='M166 168 C186 95 260 65 322 62 C427 54 511 116 523 204 C531 265 495 262 483 249 Q447 279 414 254 Q348 289 312 256 Q263 284 231 233Z';
  draw(membrane,light,5,earth);
  c.save();c.clip(new Path2D(membrane));
  local(344,122-42*charge+4*cos(2*p),.088*sin(p+.3),()=>{
   const wave=16*cos(p-.4);
   const surface=`M-220 0 Q-168 ${wave} -107 -2 T12 0 T133 1 T240 0`;
   draw(surface+' V220 H-220Z',clay,5,dark);
   draw(surface+' Q164 24 99 15 T-32 19 T-220 16Z',light);
   draw('M-159 21 Q-121 11 -62 20 T55 22 T167 21 C171 114 99 109 40 122 Q-98 159 -159 21Z',ochre);
   for(const [x,y,r] of [[-117,32,12],[-82,83,17],[-70,47,6],[-39,68,10],[-5,35,19],[15,66,8],[9,100,15],[67,51,13],[92,19,6],[91,89,18],[127,65,8],[152,93,13],[-42,-13,9],[56,-21,6]]){
    const h=y+charge*(14+12*sin(x+p*3))+7*sin(p+x),cx=x+5*cos(p+y);
    oval(cx,h,r,r,light,3,clay);oval(cx-r*.24,h-r*.34,r*.43,r*.31,bone);
   }
  });
  if(pose)fx.heat(pose);
  c.restore();
  // Taper the forks before they can divide the liquid into separate cells.
  draw('M268 276 Q312 258 301 206 Q296 182 269 171 Q293 174 303 188 Q307 160 298 143 Q315 163 310 201 Q307 245 338 270 ',sand,3,earth);
  draw('M363 276 Q412 248 403 188 Q401 164 368 139 Q390 147 405 167 Q420 124 401 93 Q429 123 413 177 Q420 205 412 235 Q433 215 453 214 Q421 228 412 264 ',edge,3,earth);
  draw('M453 274 C492 239 491 173 465 134 Q490 154 493 186 L508 164 Q492 200 494 220 Q494 251 477 266 ',sand,3,earth);
  draw('M267 273 Q297 268 305 244 Q309 262 340 269 L309 281Z',sand);
  draw('M360 273 Q390 267 401 239 Q398 258 414 261 L401 280Z',sand);
  draw('M452 272 Q477 260 486 235 L476 273Z',sand);
  draw('M219 78 Q255 60 286 81 Q287 60 308 48 Q278 77 307 111 Q267 64 219 78Z',edge,3,earth);
  draw('M208 111 Q226 85 260 85 Q239 94 225 116 Q206 132 208 111Z',bone);
  oval(198,133,6,8,bone);
  draw('M254 64 Q302 24 366 42 Q314 42 285 59Z',bone);
  oval(324,78,18,8,bone);
  draw('M435 88 Q465 98 478 126 Q457 103 435 100Z',bone);
  local(388,44,.34,()=>{
   draw('M-27 13 Q-12 3 -14 -12 L13 -12 Q10 1 24 13 Q0 3 -27 13Z',sand,4,dark);
   oval(0,-11,19,10,edge,5);oval(0,-12,11,5,dark);
   if(pose)fx.vent(pose);
  });
 });
}
function face(p,pose){
 local(134,263,(pose?.nod??0)+.065*sin(2*p-.4),()=>{
  draw('M-56 4 C-60 -55 -8 -76 42 -57 C86 -40 74 34 36 49 Q-9 68 -49 35Z',earth,8);
  draw('M-53 2 C-55 -39 -16 -68 36 -54 Q74 -30 51 9 Q27 43 -46 30Z',edge);
  draw('M-44 -22 Q-18 -62 28 -52 Q-5 -47 -22 -23Z',bone);
  for(const near of [false,true])local(near?-9:-40,near?-43:-32,(pose?.antenna??0)+.12*sin(p+(near?0:1)),()=>{
   const h=(near?-61:-34)+8*sin(p-.8),d=`M0 0 Q-12 -50 -57 ${h}`;
   draw(d,null,12);draw(d,null,5,near?sand:earth);
   local(-57,h,-.2+.22*sin(p-1.3),()=>{
    draw('M10 -1 Q-6 -19 -26 0 Q-5 12 10 -1Z',near?edge:sand,5);
   });
   oval(0,0,7,5,sand,4);
  });
  if(pose){c.save();c.translate(0,-4);c.scale(1,1-pose.blink*.9);c.translate(0,4)}
  oval(17,-4,30,31,earth,5,dark);oval(15,-5,24,26,ink);
  oval(14,-4,19,20,amber);oval(9,-8,14,15,ink);oval(16,-14,6,6,bone);
  if(pose)c.restore();
  draw('M-12 18 Q8 38 42 21 Q20 63 -18 37Z',sand,5,dark);
  draw('M-6 28 Q13 38 26 31 Q11 45 -6 28Z',bone);
  oval(-41,24,25,17,earth,6);
  oval(-44,19,17,9,sand);
  for(const near of [false,true])local(near?-24:-58,30,(near?1:-1)*.11*sin(2*p),()=>{
   if(!near)c.scale(-1,1);
   draw('M-10 2 Q11 -8 12 11 Q12 30 -18 34 Q-4 19 -10 2Z',edge,6);
   draw('M-5 6 Q10 2 4 17 L-2 22Z',bone);
  });
 });
}
const leg=require('./leg.cjs');
function legs(p,far,bob,pose){
 for(let i=0;i<4;i++){
  const t=(p/T+2+i*.31+(far?.5:0))%1,u=Math.max(0,(t-.625)/.375);
  const dx=pose?(i<2?-1:1)*pose.stance+6*sin(3*i+(far?PI:0)):23*(u?cos(PI*u):2*t/.625-1), lift=pose?0:15*sin(PI*u)**2;
  const dir=i<2?-1:1, x=219+83*i-(far?40:0),y=287+bob;
  const toeY=(far?346:353)-lift;
  local(x,y,0,()=>{
   c.scale(dir,1);
   leg(c,dir*(dx+(i-1.5)*12)+10,toeY-25-y,far);
  });
 }
}
function body(p,bob,pose=null,fx=null){
 legs(p,true,bob,pose);
 local(0,bob,0,()=>{
  draw('M124 243 Q164 90 349 103 Q530 94 543 263 Q550 328 459 306 Q422 319 370 308 Q320 321 271 308 Q174 314 124 243Z',earth,9);
  if(pose){
   const q=pose.charge;
   local(335,290,-.11*q,()=>{
    c.scale(1-.105*q,1+.32*q);c.translate(-335,-290);sac(p,pose,fx);
   });
  }else sac(p);
  draw('M132 256 Q98 190 166 157 C232 123 287 258 232 295 Q172 330 132 256Z',earth,8);
  draw('M130 213 Q152 118 218 185 Q258 236 226 267 Q206 195 130 213Z',edge);
  draw('M149 184 Q181 146 207 181 Q176 168 149 184Z',bone);
  face(p,pose);
 });
 legs(p,false,bob,pose);
}
// Preserve the walk origin. Add 48 texels to each side and 128 above
// for the vent, flash and ember trails. The feet stay on the same floor.
function frame(i,pose=null){
 const cv=createCanvas(pose?2304:1728,pose?1920:1152);
 c=cv.getContext('2d');c.scale(3,3);c.lineJoin=c.lineCap='round';
 if(!pose)body(T*i/16,4*sin(T*i/8));
 else{
  c.translate(96,256);
  const fx=death.effects(c,draw,oval,local);
  if(pose.age<.11){
   c.save();c.globalAlpha=death.bodyOpacity(pose.age);
   body(pose.phase,pose.bob,pose,fx);c.restore();
  }
  if(pose.age>=0)fx.burst(pose.age);
 }
 return cv.toBuffer('image/png');
}

async function renderDeath(art){
 const frames=[],width=384,height=320;
 let index=0;
 for(const [name,count] of [['fuse',death.fuseFrames],['embers',death.emberFrames]]){
  // Copy RGBA rows directly so compositing cannot round translucent edges.
  const stride=width*4, sheet=Buffer.alloc(stride*count*height);
  for(let i=0;i<count;i++){
   const pose=death.pose(index++);
   const raw=frame(i,pose);
   const input=await sharp(raw).resize(width,height).png().toBuffer();
   const pixels=await sharp(input).raw().toBuffer();
   for(let y=0;y<height;y++)pixels.copy(sheet,(y*count+i)*stride,y*stride,(y+1)*stride);
   const cv=createCanvas(768,640),g=cv.getContext('2d');
   g.fillStyle='#1C1F29';g.fillRect(0,0,768,640);
   const k=death.shadowScale(pose.age);
   g.fillStyle='#0e1019';g.beginPath();g.ellipse(395,609,211*k,31*k,0,0,T);g.fill();
   // Downscaled from the full drawing, not enlarged from the game cell, so the
   // preview is as sharp as the walk's.
   g.drawImage(await loadImage(await sharp(raw).resize(768,640).png().toBuffer()),0,0);
   frames.push(cv.toBuffer('image/png'));
  }
  await sharp(sheet,{raw:{width:width*count,height,channels:4}}).png().toFile(path.join(art,name+'.png'));
 }
 // Hold the empty floor briefly between loops in the preview only.
 const pal=require('../gif_filter.cjs');
 execFileSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate',String(death.fps),
  '-i','pipe:0','-filter_complex',pal,'-loop','0','-final_delay','35',path.join(out,'death.gif')],
  {input:Buffer.concat(frames)});
}
async function main(){
 const cells=[];
 for(let i=0;i<16;i++){
 const raw=frame(i),file=String(i).padStart(2,'0')+'.png';
 const game=await sharp(raw).resize(288,192).png().toBuffer();
 cells.push({input:game,left:288*i,top:0});
 if(!i)await sharp(raw).resize(1152).toFile(path.join(out,'burstback.png'));
 const pose=await loadImage(await sharp(raw).resize(672).png().toBuffer());
 const cv=createCanvas(768,512),g=cv.getContext('2d');
 g.fillStyle='#1C1F29';g.fillRect(0,0,768,512);
 g.fillStyle='#11111b88';g.beginPath();g.ellipse(384,438,672*.409,672*.078,0,0,T);g.fill();
 g.drawImage(pose,48,438-448*.92,672,448);
 fs.writeFileSync(path.join(tmp,'walk'+file),cv.toBuffer('image/png'));
 }
 const art=path.resolve('art/enemies/burstback');
 fs.mkdirSync(art,{recursive:true});
 await renderDeath(art);
 await sharp({create:{width:4608,height:192,channels:4,background:'#00000000'}}).composite(cells).png().toFile(path.join(art,'walk.png'));
 execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',path.join(tmp,'walk%02d.png'),'-filter_complex',require('../gif_filter.cjs'),'-loop','0',path.join(out,'walk.gif')])
}
main().catch(e=>{console.error(e);process.exitCode=1});
