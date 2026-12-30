// Grub. Run from the project root with the toolchain in docs/art_guide.md.
const fs = require('node:fs'), files = require('node:path');
const {execFileSync} = require('node:child_process');
const {createCanvas, Path2D, loadImage} = require('@napi-rs/canvas');
const sharp = require('sharp');
const {shell_sand:A,shell_earth:E,outline:I,shell_edge:H,bone:B}=require('../palettes/loess.cjs');
const {sin,cos,PI}=Math,T=2*PI;
const {clips,attackPose,drawAttack}=require('./attack.cjs');
let c;
function path(d,f,w=0,s=I){let p=new Path2D(d);if(f){c.fillStyle=f;c.fill(p)}if(w){c.lineWidth=w;c.strokeStyle=s;c.stroke(p)}}
function oval(x,y,a,b,f,w=0){c.beginPath();c.ellipse(x,y,a,b,0,0,T);c.fillStyle=f;c.fill();if(w){c.lineWidth=w;c.strokeStyle=I;c.stroke()}}
function at(x,y,r,fn,s=1,h=s){c.save();c.translate(x,y);c.rotate(r);c.scale(s,h);fn();c.restore()}
// Two pairs of kicks at fixed points, each with a small elastic rebound.
function kicks(p){
 const bell=(u,v,r)=>Math.exp(-(((u-v)/r)**2));
 const puff=(a,n)=>((1+cos(p-a))*.5)**n;
 const kick=a=>puff(a,100)-.23*puff(a+.33,60);
 const front=kick(.96)+.62*kick(1.59),rear=kick(4.17),echo=.74*kick(4.59);
 const pressure=u=>front*bell(u,.29,.135)+rear*bell(u,.645,.128)+echo*bell(u,.55,.16);
 const bulge=u=>.23+.14*bell(u,.35,.29)+.85*pressure(u);
 const x=u=>94+315*u+sin(PI*u)*(8*front*Math.tanh((u-.29)*12)+9*(rear+echo)*Math.tanh((u-.63)*12));
 const y=u=>68+76*u*u-31*bulge(u)-10*sin(PI*u)-(16*pressure(u)+3*sin(2*p));
 const b=u=>201-1.8*bulge(u)*sin(PI*u);
 return {x,y,b,bulge};
}
// Two breaths of unequal depth. The underside stays on the floor.
function breath(p){
 const bell=(u,v,r)=>Math.exp(-(((u-v)/r)**2));
 const air=(1-cos(2*p-.48*sin(2*p)))*.5*(.86+.14*cos(p-1.6));
 const bulge=u=>.23+.14*bell(u,.35,.29)+.46*air*bell(u,.44,.47);
 const x=u=>94+315*u-9*air*sin(PI*u)*sin(2*PI*u);
 const y=u=>68+76*u*u-31*bulge(u)-10*sin(PI*u)-air*(13+10*sin(PI*u));
 const b=u=>201-1.8*bulge(u)*sin(PI*u);
 return {x,y,b,bulge};
}
// Folds E1.5: gather the skin towards the middle with both ends planted.
function folds(p){
 const bell=(u,v,r)=>Math.exp(-(((u-v)/r)**2));
 const settle=.5-.5*cos(p+.24*sin(p));
 const softness=sin(2*p-.48)*.5;
 const bulge=u=>.26+.2*bell(u,.35,.29)+.24*settle*bell(u,.47,.25);
 const x=u=>94+315*u+sin(PI*u)*(22*settle*sin(T*u));
 const y=u=>65+76*u*u-31*bulge(u)-10*sin(PI*u)+(8*settle*cos(T*u)-3*softness);
 const b=u=>201-1.8*bulge(u)*sin(PI*u);
 return {x,y,b,bulge};
}
function crawl(i,k){
 const p=T*i/24;

 const wave=u=>p+T*.82*u, bulge=u=>((1+cos(wave(u)))/2)**2;
 const x=u=>94+315*u+14*cos(p)*(1-2*u)-9*sin(wave(u));
 const y=u=>74+76*u*u-31*bulge(u)-7*sin(PI*u)-k*(100*sin(PI*u)**.9+22);
 const b=u=>201-(12-10*k)*bulge(u)*sin(PI*u);
 return {x,y,b,bulge};
}
function skin(i,k,pose=crawl(i,k)){
 const {x,y,b,bulge}=pose;
 const folds=[0,.155,.31,.465,.615,.755,.88,1];
 let d='M'+x(0)+' '+y(0);
 for(let j=1;j<folds.length;j++){
  const u=folds[j-1],v=folds[j],m=(u+v)/2;
  d+=' Q'+x(m)+' '+(2*y(m)-(y(u)+y(v))/2-10)+' '+x(v)+' '+y(v)
 }
 const r=x(1),l=x(0);
 d+=' C'+(r+51)+' '+(y(1)+15)+' '+(r+43)+' 201 '+r+' 201';
 for(let j=folds.length-2;j>=0;j--){
  const u=folds[j],v=folds[j+1];
  d+=' Q'+x((u+v)/2)+' '+(b((u+v)/2)+6)+' '+x(u)+' '+b(u)
 }
 d+=' C'+(l-50)+' 201 '+(l-65)+' 175 '+(l-53)+' 137 Q'+(l-42)+' '+(y(0)+10)+' '+l+' '+y(0)+'Z';
 const body=new Path2D(d);path(d,B);c.save();c.clip(body);
 function band(offset,color){
 let z='M0 235 L0 '+(160-offset);
 for(let j=-20;j<=160;j++){
 let u=j/128;
 z+=' L'+x(u)+' '+(b(u)-offset-15*(1-u)+3.5*sin(u*PI*12)-7*bulge(u))
 }
 path(z+' L500 240Z',color)
 }
 band(30,H);band(13,A);band(1,E);
 for(let u of folds.slice(0,-1)){
 let X=x(u),Y=y(u),a=bulge(u),len=(b(u)-Y)*(.56+.19*a),w=12+7*a;
 at(X,Y,0,()=>{
 path('M-3 -3 Q'+(w+11)+' '+(.37*len)+' 6 '+len+' Q'+(w-4)+' '+(.38*len)+' -16 -3Z',H);
 path('M-2 -2 Q'+(w+5)+' '+(.34*len)+' 9 '+(.81*len)+' Q'+(w-2)+' '+(.34*len)+' -6 0Z',E);
 });
 at(X+5,b(u)+4,0,()=>path('M-11 0 Q4 -8 10 -32 Q11 -8 5 0Z',E),1-u*.5)
 }
 at(l-54,140,0,()=>path('M-5 25 Q10 46 41 36 Q13 55 0 47Z',A));

 c.restore();path(d,null,9);return body
}
function frame(i,attack,idle){
 const cv=createCanvas(1536,960);
 c=cv.getContext('2d');c.scale(2,2);c.lineJoin=c.lineCap='round';
 // The belly rests on the same floor in all clips (92% of the frame).
 c.translate(144,237);
 if(attack)drawAttack({c,path,oval,at,skin},i,attack);
 else skin(i,0,idle);
 return cv.toBuffer('image/png');
}
async function render(clip){
 const frames=[], cells=[];
 // Fit each idle in a single row of 8:5 cells within the texture limit.
 const idle=clip.pose, width=idle?8*Math.floor(16384/(8*clip.frames)):384, height=width*5/8;
 const art=files.resolve('art/enemies/grub');
 fs.mkdirSync(art,{recursive:true});
 for(let i=0;i<clip.frames;i++){
  const attack=clip.release!==undefined?attackPose(clip,i):null;
  const raw=frame(i,attack,idle?.(T*i/clip.frames));
  if(clip.name==='idle' && !i)fs.writeFileSync(files.join(__dirname,'grub.png'),raw);
  const input=await sharp(raw).resize(width,height).png().toBuffer();
  cells.push({input,top:0,left:i*width});
  const cv=createCanvas(768,480),g=cv.getContext('2d');
  g.fillStyle='#1C1F29'; g.fillRect(0,0,768,480);
  const radius=idle?188:attack?189+17*attack.k:185-10*cos(T*i/24);
  g.globalAlpha=attack?attack.shadow:1; g.fillStyle='#10121b'; g.beginPath(); g.ellipse(384,442,radius,19,0,0,T); g.fill();g.globalAlpha=1;
  g.drawImage(await loadImage(await sharp(raw).resize(768).png().toBuffer()),0,0);
  frames.push(cv.toBuffer('image/png'));
 }
 await sharp({create:{width:clip.frames*width,height,channels:4,background:'#00000000'}})
  .composite(cells).png().toFile(files.join(art,clip.name+'.png'));
 const pal=require('../gif_filter.cjs');
 execFileSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate',String(clip.fps),'-i','pipe:0','-filter_complex',pal,'-loop','0',clip.name+'.gif'],{cwd:__dirname,input:Buffer.concat(frames)});
}
async function main(){
 for(const clip of [
  {name:'walk',frames:24,fps:12},
  {name:'idle',frames:80,fps:20,pose:kicks},
  {name:'idle2',frames:80,fps:20,pose:breath},
  {name:'idle3',frames:120,fps:20,pose:folds},
  ...clips
 ])await render(clip);
}
main().catch(e=>{console.error(e);process.exitCode=1});
