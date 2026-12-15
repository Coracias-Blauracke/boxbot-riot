// Reaperclaw. Run from the project root with the toolchain in ENEMY_ART_GUIDE.md.
const fs=require('node:fs'),path=require('node:path'),sharp=require('sharp');
const {createCanvas,Path2D,loadImage}=require('@napi-rs/canvas');
const {execFileSync}=require('node:child_process');
const out=__dirname, tmp=path.resolve('.godot/reaperclaw');
fs.mkdirSync(tmp,{recursive:true});
const {shell_stone:stone,shell_sand:sand,shell_earth:earth,outline:ink,joints:joint,shell_edge:edge,bone,
 eye:amber,shell_wet_earth:dark}=require('../palettes/loess.cjs');
const {sin,cos,PI}=Math,T=2*PI;
let c;
const width=432, height=544, floor=height*.92;
const tips=[[],[]];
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
// The broad dorsal shields taper into a curl. Each ring moves as one
// rigid piece, with the wave travelling down from the thorax.
const rings=[
 // centre, tilt, size
 [323,279,-.37,1],
 [349,320,-.18,.98],
 [354,360,.11,.90],
 [338,396,.40,.77],
 [319,427,.39,.61],
 [311,454,.04,.48],
 [318,475,-.62,.37],
 [334,484,-1.23,.29],
 [352,485,-1.68,.23],
 [368,479,-2.16,.18],
];
function abdomen(p){
 const pose=rings.map(([x,y,a,s],i)=>{
  const wave=p-i*.34;
  return [x+(i<2?5:11)*sin(wave),y+(i<6?5:1.6)*sin(2*wave),a+.075*sin(wave-.5),s];
 });
 // A flexible underside keeps the gaps closed as adjacent plates rotate.
 for(let i=1;i<pose.length;i++){
  const [x,y]=pose[i-1], [u,v,,s]=pose[i];
  draw(`M${x} ${y} L${u} ${v}`,null,66*s);
 }
 const [tx,ty]=pose.at(-1);
 local(tx,ty,-.2+.22*cos(p-3),()=>{
  draw('M-9 -6 Q14 -10 19 -33 Q27 -4 3 8Z',earth,5);
  draw('M0 -3 L17 -22 L12 -8Z',sand);
 });
 for(let i=pose.length-1;i>=0;i--){
  const [x,y,a,s]=pose[i];
  local(x,y,a,()=>{
   c.scale(s,s);
   // Ventral chevrons nest beneath the larger spined flank plates.
   draw('M-57 -32 Q-9 -60 42 -35 Q70 2 38 32 L-4 42 L-34 51 L-54 25 L-69 29 L-60 8Z',dark,8);
   draw('M-57 -23 Q-21 -10 8 -30 L19 12 Q-15 29 -33 46 L-53 20 L-62 22Z',earth,5);
   draw('M-55 -9 Q-32 6 -4 -10 L-35 22Z',sand);
   draw('M-52 15 L-35 30 L-14 17 L-33 40Z',dark);
   draw('M-10 -25 Q13 -52 47 -35 L76 -45 L61 -21 Q78 1 70 30 L47 22 L24 43 Q-8 39 -16 8Z',earth,7);
   draw('M-12 0 Q1 24 24 23 L48 8 L67 21 L47 17 L23 38 Q-6 28 -12 0Z',dark);
   draw('M-6 -22 Q16 -48 44 -30 L64 -37 L42 -20 Q19 -30 -6 -10Z',sand);
   if(i<6){
    draw('M11 1 L47 -15 L31 10Z',dark,4);
    draw('M13 0 L44 -13 L26 2Z',edge);
   }
  });
 }
}
function thorax(){
 draw('M246 107 Q285 62 305 173 Q310 223 329 254 L281 274Z',joint,9);
 for(let i=2;i>=0;i--)local(267+i*10,157+i*44,-.22,()=>{
  draw('M-40 -21 Q-4 -46 32 -17 L48 -30 L37 -4 L44 25 L14 17 Q-23 17 -36 40Z',earth,7);
  draw('M-28 25 Q-15 -10 23 -6 L37 18 Q-3 3 -28 25Z',dark);
  draw('M-25 3 Q-24 -20 11 -23Z',sand);
  draw('M-16 14 Q-4 0 23 -1 L29 10 Q7 4 -16 14Z',ink);
  draw('M4 -9 L22 -22 L17 -11Z',dark,3);
  draw('M23 -19 L42 -25 L32 -13Z',sand);
 });
 draw('M198 128 Q199 79 257 79 L285 56 L282 84 Q300 85 308 95 Q327 90 348 65 Q343 101 323 118 L344 123 L329 133 L346 171 Q310 150 285 165 Q237 184 198 128Z',earth,9);
 draw('M218 111 Q225 83 260 84 L278 68 L272 92 Q292 91 305 102 Q269 97 269 125Z',sand);
 draw('M237 132 Q270 157 299 143 L312 123 L330 157 Q305 147 281 162Z',dark);
 draw('M273 108 Q315 108 337 82 L318 114 L301 111Z',sand);
 draw('M270 140 Q298 154 320 133 L325 146 Q303 142 288 155Z',ink);
 draw('M276 127 Q298 127 315 107 L306 131Z',dark,4);
}
function head(p){
 local(217,118,.05*sin(2*p-.6),()=>{
  for(const near of [false,true]){
   local(near?-44:-65,-30,near?0:-.34,()=>{
    if(!near)c.scale(.77,.74);
    const antenna='M0 0 Q15 -53 '+(86+8*sin(p))+' '+(-54+9*sin(p-.8));
    draw(antenna,null,9);draw(antenna,null,3,near?sand:earth);
   });
  }
  draw('M-80 2 Q-88 -24 -61 -36 L-58 -53 L-42 -40 Q-15 -57 17 -38 L45 -55 L36 -23 Q52 23 -4 42 L-59 39Z',earth,8);
  draw('M-74 -9 Q-66 -32 -44 -33 Q-12 -49 13 -34 Q-29 -31 -52 -12Z',sand);
  draw('M-72 -7 L-46 -25 L-49 -14 L-19 -27 L-34 -11Z',dark);
  draw('M-78 0 Q-38 -19 6 -20 L-49 -6Z',edge);
  draw('M16 -32 L38 -46 L23 -25Z',sand);
  draw('M-74 7 L22 -21 Q32 17 -13 32 L-61 25Z',joint,5);
  draw('M-58 6 Q-25 -5 10 -16 Q-7 32 -39 22 Q-50 20 -58 6Z',amber,6);
  oval(-33,8,7,9,ink);oval(-36,4,3,3,bone);
  draw('M-71 11 Q-69 36 -39 31 Q0 32 19 10 Q5 43 -43 45 L-64 39Z',dark,5);
  draw('M-34 34 Q-8 33 8 24 L-4 35 L-28 40Z',sand);
  draw('M-65 17 L-42 32 L-68 45 L-80 31Z',earth,5);
  local(-48,41,.14*sin(2*p+.5),()=>{
   draw('M0 -7 Q9 18 -33 29 Q-10 12 -23 0Z',edge,6);
   draw('M-3 -3 Q-2 11 -18 19 L-13 6Z',earth);
  });
  draw('M-70 31 Q-99 31 -93 61 Q-86 45 -68 48Z',edge,6);
 });
}
function arm(p,far){
 const q=p+(far?PI:0),swing=.08*sin(q);
 const face=far?dark:earth,rim=far?earth:sand;
 local(far?236:284,far?171:177,swing,()=>{
  const ex=far?-83:-26,ey=far?96:105;
  local(0,0,Math.atan2(ey,ex),()=>{
   if(far)c.scale(1.17,1);
   draw('M-11 -15 L33 -17 L24 -30 L57 -15 L101 -11 L120 3 L98 15 L27 17 L-9 12Z',face,8);
   draw('M-2 -10 L84 -8 L24 4Z',rim);
   draw('M25 14 L99 -1 L104 8Z',far?joint:dark);
  });
  oval(0,0,23,22,face,7);
  draw('M-19 0 Q-11 -21 19 -28 L12 -11 L20 1 L4 14Z',face,5);
  draw('M-12 -3 L12 -20 L2 -4Z',rim);
  oval(3,3,5,5,far?joint:dark);
  local(ex,ey,-swing+.065*cos(q),()=>{
   draw('M14 2 L26 19 L0 15 Q-27 21 -36 -13 L-55 -13 L-43 -27 L-64 -46 L-76 -82 L-48 -94 L-15 -39 L-12 -59 L0 -26Z',face,8);
   draw('M-47 -40 L-31 -26 L-37 -45Z',far?joint:dark,3);
   draw('M-58 -69 Q-29 -54 -8 -2 L-28 -18Z',rim);
   draw('M-32 -11 Q-7 4 9 -3 Q-7 22 -32 -11Z',far?joint:dark);
   local(-63,-84,.085*sin(q-.9)-.065*cos(q),()=>{
    c.scale(1,far?1.12:1.15);
    const m=c.getTransform();
    tips[Number(far)].push((-23*m.b+207*m.d+m.f)/3);
    // Concave cutting edge and two backward-facing teeth.
    draw('M18 7 Q-22 41 -25 73 L-11 91 L-30 88 L-35 119 L-24 140 L-39 134 Q-42 167 -23 207 Q-86 146 -73 68 L-84 73 L-62 31 L-68 12 L-46 10 L-32 -17 L-24 -6 L15 -29Z',far?earth:stone,8);
    draw('M6 4 Q-34 40 -29 74 L-20 85 L-34 82 L-40 120 L-33 132 L-43 127 Q-47 156 -33 190 Q-93 72 6 4Z',far?sand:edge);
    draw('M-65 117 Q-77 50 -30 11 Q-57 50 -65 117Z',face);
    draw('M-64 70 Q-54 27 -21 13 Q-49 37 -64 70Z',far?sand:edge);
    draw('M-68 86 L-57 71 L-63 95Z M-67 104 L-59 94 L-61 111Z',far?joint:dark);
    draw('M-50 132 Q-49 160 -35 188 Q-54 162 -50 132Z',face);
    draw('M-46 32 L-37 1 L-32 -9 L-26 0 L8 -20 L-1 6 L-19 10Z',face,5);
    draw('M-35 11 L-5 -9 L-17 5Z',far?sand:edge);
   });
  });
 });
}
function frame(i){
 const cv=createCanvas(width*3,height*3);c=cv.getContext('2d');c.scale(3,3);c.translate(28,0);c.scale(.885,1);
 c.lineJoin=c.lineCap='round';
 const p=T*i/16;
 abdomen(p);
 local(304+4*sin(p),255+5*sin(2*p),.032*sin(p-.5),()=>{
  c.translate(-304,-255);
  arm(p,true);thorax();head(p);arm(p,false);
 });
 return cv.toBuffer('image/png');
}
async function main(){
 const cells=[];
 for(let i=0;i<16;i++){
 const raw=frame(i),file=String(i).padStart(2,'0')+'.png';
 const game=await sharp(raw).resize(width*.75,height*.75).png().toBuffer();
 cells.push({input:game,left:width*.75*i,top:0});
 if(!i)await sharp(raw).resize(width*3).toFile(path.join(out,'reaperclaw.png'));
 const pose=await loadImage(await sharp(raw).resize(width).png().toBuffer());
 const cv=createCanvas(768,608),g=cv.getContext('2d');
 g.fillStyle='#1C1F29';g.fillRect(0,0,768,608);
 g.fillStyle='#11111b88';g.beginPath();g.ellipse(384,534,width*.409,width*.078,0,0,T);g.fill();
 g.drawImage(pose,(768-width)/2,534-floor,width,height);
 fs.writeFileSync(path.join(tmp,'walk'+file),cv.toBuffer('image/png'));
 }
 for(const side of tips){
  const gap=floor-Math.max(...side)-5; // Allow for the outline.
  console.log('Minimum tip clearance in drawing pixels:',gap.toFixed(1));
  if(gap<40)throw Error('Scythe too close to the floor');
 }
 const art=path.resolve('art/enemies/reaperclaw');
 fs.mkdirSync(art,{recursive:true});
 await sharp({create:{width:cells.length*width*.75,height:height*.75,channels:4,background:'#00000000'}}).composite(cells).png().toFile(path.join(art,'walk.png'));
 execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',path.join(tmp,'walk%02d.png'),'-filter_complex','split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none','-loop','0',path.join(out,'walk.gif')])
}
main().catch(e=>{console.error(e);process.exitCode=1});

