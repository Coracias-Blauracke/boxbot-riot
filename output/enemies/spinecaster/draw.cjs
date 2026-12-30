// Spinecaster. Run from the project root with the toolchain in docs/art_guide.md.
const fs = require('node:fs'), path = require('node:path');
const {execFileSync} = require('node:child_process');
const {createCanvas, Path2D, loadImage} = require('@napi-rs/canvas');
const sharp = require('sharp');
const {outline:ink, joints:joint, shell_earth:earth, shell_sand:sand,
 shell_edge:edge, shell_stone:stone, shell_wet_earth:dark, bone, eye,
 shell_clay:clay, shell_light_sand:lightSand} = require('../palettes/loess.cjs');
const {PI, sin, cos} = Math, tau = PI*2;
const {clips,attackPose,deform,glow,impulse}=require('./attack.cjs');
let c, attack;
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


function blister(x,y,r){
 at(x,y,0,r/20,()=>{
  oval(0,0,20,22,earth,4);
  oval(1,-3,17,17,sand);
  oval(-2,-6,12,12,lightSand);
  oval(-6,-11,5,4,bone);
  if(attack)impulse(c,0,0,x<0 ? .76 : r>10 ? .13 : .31,attack,22);
 });
}
function bell(t){
 paint('M-91 -46 Q-64 -14 -29 -24 Q-4 -28 4 -5 Q-17 -15 -33 -3 Q-59 -1 -84 32Z',clay);
 paint('M-90 -42 Q-61 -14 -28 -23 L-5 -13 Q-28 -18 -36 -8 L-63 -10Z',sand);
 paint('M-73 -32 Q-57 -13 -50 -15 L-59 -24 L-49 -17 L-40 -13 L-48 -26Z M-68 23 L-50 5 L-56 18 L-40 5 L-49 19Z',dark);
 blister(-28,-7,6);
 oval(-99,0,19,55,clay,5);
 oval(-101,0,13,46,dark,3);
 oval(-98,0,9,38,ink);
 // Clip the roots to the inside of the curved near lip.
 const lip='M-99 -55 C-77 -42 -77 42 -99 55';
 c.save();
 c.clip(new Path2D(lip+' L-300 85 L-300 -85Z'));
 const spikes=[[-23,97,.16],[23,104,-.19],[0,148,-.025]];
 for(const [index,[y,l,a]] of spikes.entries()){
  const spike=attack?.spines[index];
  if(spike && !spike.length)continue;
  at(-88,y,a+.014*sin(2*t+y),1,()=>{
   c.scale(l/148*(spike?.length ?? 1),y===0?1:.86);
   const shape='M19 -10 C-13 -16 -82 -9 -148 0 C-87 1 -18 18 19 10Z';
   paint(shape,earth,4);
   paint('M15 -8 C-18 -14 -83 -6 -133 0 C-79 -1 -26 9 15 4Z',edge);
   paint('M12 -8 C-16 -12 -83 -5 -121 -1 Q-53 -5 -16 -2 Q8 -2 12 -8Z',bone);
   paint('M-18 -10 Q-9 -4 -16 8 L14 10 L16 -10Z',dark);
   paint('M-29 -9 Q-12 -6 -21 5 Q-8 8 3 2 L7 -8Z',sand);
   if(spike?.heat){
    c.clip(new Path2D(shape));
    const x=15-200*spike.heat;
    const g=c.createLinearGradient(x,0,x+40,0);
    g.addColorStop(0,'#ff281300'); g.addColorStop(1,'#ff3623');
    c.fillStyle=g; c.fillRect(-155,-15,180,30);
    c.globalAlpha=Math.min(1,spike.heat*1.6);
    paint('M-144 0 Q-50 -13 0 -7 L-5 -2Z',spike.heat>.91?'#fffbd9':'#ffb054');
   }
  });
 }
 c.restore();
 if(attack){
  const heat=Math.max(...attack.spines.map(s=>s.heat));
  glow(c,-99,0,54,.55*heat);
  glow(c,-107,attack.flashY,attack.flashY ? 43 : 64,attack.flash);
 }
 paint(lip+' C-56 37 -66 -39 -99 -55Z',clay,4);
 paint('M-91 -46 Q-72 -21 -81 27 Q-66 -15 -91 -46Z',edge);
}
// The weight shift travels from the eye to the hindquarters. Let the
// upper neck lag behind the shoulder and carry the bell as a rigid unit.
function pose(x,y,t){
 const point=idle(x,y,t);
 return attack?deform(point,y,attack):point;
}
function idle(x,y,t){
 if(y<=105 || (x<=210 && y<150))return [x+9*sin(t-1.1),y+4*cos(2*t-1.3)];
 const phase=(x-180)*.012;
 const lift=-5+7*cos(2*t-phase)+5*sin(t-phase);
 const sway=6*sin(t-.45*phase);
 if(y<225){
  const u=(225-y)/120;
  return [x+6*sin(t-.45-u*.65)+6*sin(t+.4)*sin(PI*u)+3*u*sin(t-1.1),
          y+(1-u)*lift+u*4*cos(2*t-1.3)];
 }
 return [x+sway+(y-270)*.055*sin(2*t-phase),y+lift+Math.max(0,y-282)*.13*sin(2*t-phase-.9)];
}
function body(t){
 function skin(path,color,width){
  paint(path.replace(/([0-9]+) ([0-9]+)/g,(_,x,y)=>pose(+x,+y,t).join(' ')),color,width);
 }
 // One continuous silhouette from the belly through both bends of the neck.
 skin('M134 277 Q144 225 198 231 C239 218 245 201 235 175 C224 142 288 117 244 107 Q207 100 172 139 L172 29 Q206 63 240 56 C291 45 314 91 292 130 C278 150 268 155 273 175 Q278 219 322 231 Q352 242 352 283 Q349 297 354 302 Q339 311 323 305 Q298 319 255 308 Q207 325 180 311 L141 326 L150 311 L99 315 Q131 303 134 277Z',earth,5);
 skin('M143 280 Q149 240 201 237 Q255 221 239 174 C228 144 285 124 258 104 Q247 96 229 95 C261 82 275 99 274 116 C272 132 254 145 261 172 Q266 215 316 235 L332 250 Q306 239 294 261 Q271 287 261 292 Q235 274 210 297 L149 303Z',sand);
 skin('M209 238 Q250 216 242 180 Q258 214 227 242Z M270 212 L265 193 L290 232Z M301 278 Q329 301 343 302 L323 299Z',edge);
 skin('M240 160 Q246 148 265 131 L255 147Z M244 174 L255 180 L253 204Z',edge);
 skin('M236 164 Q248 176 271 165 Q260 184 238 174Z M256 136 Q273 146 281 132 Q272 141 256 136Z',clay);
 skin('M236 164 Q248 176 271 165 Q256 181 236 164Z M254 138 Q270 145 281 135 Q270 151 254 138Z M251 209 Q260 205 272 212 L262 204Z',dark);
 skin('M231 64 Q276 48 291 86 Q275 73 254 78Z',sand);
 skin('M237 62 Q268 55 281 73 L259 65Z',edge);
 skin('M242 88 C269 83 283 102 278 122 Q291 91 260 86Z M258 130 Q267 119 259 112 Q261 121 248 139Z',dark);
 skin('M284 86 Q299 92 291 115 L287 103Z',clay);
 skin('M224 248 Q239 265 230 281 L247 266 L264 271 L252 284 Q284 269 291 249 Q265 261 224 248Z M275 303 L297 278 Q303 303 325 305 L306 308 L298 296Z',earth);
 if(attack){
  for(const [x,y,start] of [[253,192,.4],[252,159,.49],[276,127,.58],[275,90,.67]]){
   impulse(c,...pose(x,y,t),start,attack,16);
  }
 }
 blister(...pose(246,235,t),13);blister(...pose(274,223,t),6);
 at(...pose(271,84,t),0,1,()=>{if(attack)c.scale(1,1+attack.swell);bell(t)});
 // Socket, iris and lids share the same deformation as the surrounding skin.
 skin('M135 286 Q147 244 182 239 Q218 237 247 278 Q228 273 220 290 Q199 314 150 299 L123 309Z',earth);
 skin('M140 267 Q156 222 201 237 Q222 244 239 265 Q207 240 180 246 Q157 248 140 267Z',edge);
 skin('M142 275 C159 232 207 231 231 272 Q182 325 142 275Z',ink,4);
 skin('M155 272 C155 237 209 235 210 270 C210 306 155 305 155 272Z',eye,3);
 skin('M160 264 Q169 242 193 250 L176 255Z',lightSand);
 skin('M174 253 Q184 272 174 290 Q164 273 174 253Z',ink);
 skin('M174 258 C174 251 183 251 183 258 C183 265 174 265 174 258Z',bone);
 skin('M132 299 Q152 285 164 294 Q194 309 236 268 Q217 304 178 307 L147 320 L158 304Z',sand);
 skin('M146 288 Q181 316 230 273 Q194 324 146 288Z',dark);
 skin('M166 300 Q193 310 224 286 Q198 313 166 300Z',edge);
}
const legs=[[184,275,109,316,68,64,-1],[304,268,367,318,62,55,1],[282,280,231,326,53,49,-1],[327,277,405,326,67,61,1]];
function leg(i,j,t){
 const [root,hip,rest,floor,l,m,side]=legs[j],far=j<2,[x,y]=pose(root,hip,t);
 const p=(i+[8,0,0,8][j])%16,v=Math.max(0,(p-10)/6),stride=p<=10?p/5-1:cos(PI*v);
 const tx=rest+side*(attack?.brace ?? 0)*7+(j===2?11:j===1?8:13)*stride,ty=floor-23*sin(PI*v)**2,ax=tx-16*side,ay=ty-49;
 const dx=ax-x,dy=ay-y,d=Math.hypot(dx,dy),u=(l*l-m*m+d*d)/(2*d),r=Math.sqrt(l*l-u*u);
 if(!isFinite(r))throw Error('Leg '+j+' out of reach at frame '+i);
 const kx=x+(dx*u+side*dy*r)/d,ky=y+(dy*u-side*dx*r)/d;
 // The soft thigh grows out of a fold in the flank. Leave the root open.
 const base=far?dark:earth,light=far?earth:sand,glint=far?sand:edge;
 function segment(x,y,X,Y,draw){
  at(x,y,Math.atan2(Y-y,X-x),1,()=>{
   c.scale(Math.hypot(Y-y,X-x)/70,side*(far ? .86 : 1));
   draw();
  });
 }
 segment(x,y,kx,ky,()=>{
  const thigh='M-10 -12 C4 -9 5 -24 27 -17 Q51 -9 69 -11 Q83 -10 78 7 C57 4 43 12 23 16 Q-25 20 -10 -12';
  paint(thigh,base);
  paint('M-7 -13 Q11 -24 27 -15 Q51 -7 68 -9 Q45 -3 32 4 Q-8 16 -12 6 Q-15 -4 -7 -13Z',light);
  paint('M-3 -8 Q11 -22 31 -12 Q13 -13 7 -5 Q-4 0 -3 -8Z',glint);
  paint('M-13 13 Q9 15 31 5 Q12 20 -13 13Z',dark);
  paint('M-6 -6 Q2 -23 27 -17 Q51 -9 69 -11 L69 -6 Q50 -6 27 -13 Q7 -19 -6 -6Z M76 7 C57 4 43 12 23 16 Q4 21 -8 11 Q9 18 23 12 Q50 2 76 3Z',ink);
 });
 at(ax,ay,0,1,()=>{
  c.scale(side,1);
  paint('M-9 5 C-9 -13 5 -13 10 -1 Q23 19 16 49 Q13 22 -9 5Z',base,4);
  paint('M-4 5 Q0 -10 8 2 Q17 17 16 33 Q12 15 -4 5Z',glint);
 });
 segment(kx,ky,ax,ay,()=>{
  paint('M-10 4 C-18 -13 0 -21 19 -16 C42 -10 53 -5 68 -9 Q82 -6 74 6 Q64 14 48 9 C23 3 4 20 -10 4Z',base,4.5);
  paint('M-8 3 Q-12 -17 13 -14 C32 -13 48 -2 64 -6 Q52 3 38 1 Q13 -3 -8 3Z',light);
  paint('M-6 -3 Q-2 -17 21 -11 Q5 -11 -6 -3Z M43 2 Q60 3 68 -4 Q64 7 43 2Z',glint);
  paint('M-4 6 Q10 -1 28 3 Q4 3 -4 6Z',dark);
 });
}
function frame(i){
 const cv=createCanvas(1440,1080);
 c=cv.getContext('2d');c.scale(3,3);c.lineJoin=c.lineCap='round';
 const t=tau*i/16;
 for(let j=0;j<2;j++)leg(i,j,t);
 body(t);
 for(let j=2;j<4;j++)leg(i,j,t);
 return cv.toBuffer('image/png');
}
async function render(clip){
 const frames=[], cells=[];
 const art=path.resolve('art/enemies/spinecaster');
 fs.mkdirSync(art,{recursive:true});
 for(let i=0;i<clip.frames;i++){
  attack=clip.shots?attackPose(clip,i):null;
  const raw=frame(attack?0:i);
  if(!attack && !i)fs.writeFileSync(path.join(__dirname,'spinecaster.png'),raw);
  const input=await sharp(raw).resize(360,270).png().toBuffer();
  cells.push({input,top:0,left:i*360});
  const cv=createCanvas(720,540),g=cv.getContext('2d');
  g.fillStyle='#1C1F29'; g.fillRect(0,0,720,540);
  g.fillStyle='#10121b'; g.beginPath(); g.ellipse(368,474,300,36,0,0,tau); g.fill();
  g.drawImage(await loadImage(await sharp(raw).resize(720).png().toBuffer()),0,0);
  frames.push(cv.toBuffer('image/png'));
 }
 await sharp({create:{width:clip.frames*360,height:270,channels:4,background:'#00000000'}})
  .composite(cells).png().toFile(path.join(art,clip.name+'.png'));
 const pal=require('../gif_filter.cjs');
 execFileSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate','20','-i','pipe:0','-filter_complex',pal,'-loop','0',clip.name+'.gif'],{cwd:__dirname,input:Buffer.concat(frames)});
}
async function main(){
 for(const clip of [{name:'walk',frames:16},...clips])await render(clip);
}
main().catch(e=>{console.error(e);process.exitCode=1});
