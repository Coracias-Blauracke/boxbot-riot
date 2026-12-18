// Stiltfang. node output/enemies/stiltfang/draw.cjs [preview_directory]
// Sheet: 24 frames of 560 x 376 px at 20 fps; the lowest foot reaches y = 339.
const fs=require('node:fs');
const path=require('node:path');
const {execFileSync}=require('node:child_process');
const {createCanvas,Path2D}=require('@napi-rs/canvas');
const filter=require('../gif_filter.cjs');
const {shell_stone:stone,shell_sand:sand,shell_earth:earth,outline:ink,joints:joint,shell_edge:edge,bone,eye:amber,shell_wet_earth:dark}=require('../palettes/loess.cjs');
const {sin,cos,PI,atan2,hypot}=Math,T=2*PI;
let c;
function drawShape(d,f,w=0,s=ink){
 const a=new Path2D(d);if(f){c.fillStyle=f;c.fill(a)}if(w){c.strokeStyle=s;c.lineWidth=w;c.stroke(a)}
}
function pin(x,y,r,f){c.fillStyle=f;c.beginPath();c.arc(x,y,r,0,T);c.fill()}

function limb(i,side,t,bob,measure=false){
 const far=i%2, a=far?joint:earth,b=far?earth:sand,h=far?stone:bone;
 const [x,y,k,l]=[[238,321,182,46],[185,300,146,69],[131,321,112,96],[84,300,76,114]][i];
 const phase=(t+2+[0,.49,.58,.07][i]+(side<0?.5:0))%1,u=Math.max(0,(phase-.60)/.4);
 const dx=side*17*(u?cos(PI*u):phase/.3-1),lift=26*sin(PI*u)**2;
 c.save();c.scale(side,1);
 const ax=13,ay=77+i*5, X=x+dx-ax,Y=y-lift-ay-bob;
 const A=hypot(k-ax,l-ay),B=hypot(x-k,y-l),D=hypot(X,Y);
 const angle=atan2(Y,X)-Math.acos((A*A+D*D-B*B)/(2*A*D));
 const K=A*cos(angle),L=A*sin(angle);
 c.translate(ax,ay+bob);
 const mid=[-38,-27,-20,-9][i];
 const m=A*.44; if(measure){c.restore();return [ax+m*cos(angle)-mid*sin(angle),ay+m*sin(angle)+mid*cos(angle)]}
 // Tapered plates wrap over the flexor at the bend.
 c.save();c.rotate(angle);
 function plate(x,y,X,Y,upper){
  c.save();c.translate(x,y);c.rotate(atan2(Y-y,X-x));
  const len=hypot(X-x,Y-y),thick=[1,.89,.93,.8][i];
  function draw(d,f,w=0){
   let j=0;drawShape(d.replace(/-?\d+/g,v=>Number(v)*(j++%2?thick:len/100)),f,w)
  }
  if(upper){
   draw('M-6 -5 C13 -18 27 -8 48 -8 Q74 -8 92 -10 Q106 -10 102 4 C70 0 59 4 37 10 Q7 18 -6 6Z',a,4);
   draw('M-2 -3 Q9 -13 32 -7 Q50 -4 84 -8 C47 -4 39 5 16 6 L23 2 Q11 5 -2 -3',b);
   draw('M4 -5 Q15 -11 34 -6 L20 -6 L26 -4Z',far?earth:edge);
  }else{
   draw('M-6 6 C-13 -6 -5 -15 12 -15 C35 -15 66 -4 88 -8 L98 -12 Q107 -3 101 7 C85 1 61 2 44 6 L48 10 Q33 10 18 5 Q6 2 -6 6Z',a,4);
   draw('M-5 2 C-7 -16 17 -16 44 -10 Q64 -6 87 -6 C57 -3 40 -7 25 0 L31 -4 Q12 -6 -5 2',b);
   draw('M-3 -4 Q2 -17 32 -11 Q12 -11 7 -6 L10 -10Z',far?earth:edge);
   draw('M-5 6 Q4 -2 17 2 Q3 2 -1 8Z',ink);
  }
  c.restore()
 }
 if(far)plate(0,0,m,mid,true);
 plate(m,mid,A,0,false);
 c.restore();
 c.translate(K,L);c.rotate(atan2(K-X,Y-L));
 drawShape('M-13 -8 Q-1 -5 2 -11 L10 0 L1 15 Q-12 11 -13 -8Z',a,3.8);
 drawShape('M-10 -5 Q-7 0 1 -4 L-5 5Z',b);

 c.scale(1,B/250);
 drawShape('M-9 5 Q-2 7 3 -12 L13 3 L18 0 L19 18 Q32 42 35 71 L40 68 L38 87 Q47 161 0 250 Q18 183 12 141 L7 142 L11 124 Q9 100 3 82 L-2 86 L-1 67 Q-6 44 -16 28 L-10 23Z',a,4.3);
 drawShape('M-12 29 Q-6 28 -3 20 L8 33 Q44 109 10 220 Q25 155 17 111 Q12 76 -12 29',b);
 drawShape('M-11 30 Q3 44 10 68 L4 63 Q16 88 17 130 L14 127 L12 135 L13 121 Q11 95 3 77 L0 81 L1 66 Q-3 45 -11 30 M15 140 Q22 166 4 236 Q18 172 15 140',h);
 drawShape('M-6 10 Q1 8 4 -5 L11 10 L15 6 L17 21 L27 45 L12 31 L1 17 L-10 24Z',b,2.4);
 drawShape('M1 9 L4 1 L11 18 L5 13 L0 16Z',far?earth:edge);
 c.restore()
}
// Join both near limbs in one continuous contour across the neck.
function root(i,t,bob){
 const [a,b]=limb(i,-1,t,bob,true),[x,y]=limb(i,1,t,bob,true);
 c.save();c.translate(0,bob);
 if(i===2){
 drawShape(`M${-a} ${b-10} C${12-a} ${b-11} -39 73 -30 77 Q0 89 30 77 C39 73 ${x-12} ${y-11} ${x} ${y-10} l2 14 C${x-16} ${y} 36 96 24 99 Q8 103 0 113 Q-8 103 -24 99 C-36 96 ${16-a} ${b} ${-a-2} ${b+4}Z`,earth,4);
 drawShape(`M${4-a} ${b-7} C-34 ${b-8} -23 94 0 94 C23 94 34 ${y-8} ${x-4} ${y-7} Q${x-16} ${y-4} 30 94 L20 100 L22 96 L0 108 L-22 96 L-20 100 L-30 94 Q${16-a} ${b-4} ${4-a} ${b-7}Z`,sand);
 }else{
 drawShape(`M${1-a} ${b-10} C${31-a} ${b-4} -24 73 0 73 C24 73 ${x-31} ${y-4} ${x-1} ${y-10} l3 14 C${x-27} ${y+7} 35 89 17 92 Q6 94 0 102 Q-6 94 -17 92 C-35 89 ${27-a} ${b+7} ${-a-2} ${b+4}Z`,earth,4);
 drawShape(`M${5-a} ${b-7} C${30-a} ${b-2} -25 75 0 75 C25 75 ${x-30} ${y-2} ${x-5} ${y-7} C${x-26} ${y+6} 37 74 25 79 L30 78 Q9 82 0 94 Q-9 82 -30 78 L-25 79 C-37 74 ${26-a} ${b+6} ${5-a} ${b-7}Z`,sand);
 drawShape('M-15 72 Q0 77 15 72 Q7 76 5 81 L4 78 Q1 81 0 86 Q-1 81 -4 78 L-5 81 Q-7 76 -15 72Z',earth);
 drawShape('M-22 87 Q-8 88 0 96 Q8 88 22 87 Q9 90 0 98 Q-9 90 -22 87Z',dark);
 for(const [w,h,s] of [[a,b,-1],[x,y,1]]){
 c.save();c.scale(s,1);
 drawShape(`M11 74 Q25 69 ${w-27} ${h+13} Q33 69 21 73 L25 70Z`,edge);
 c.restore();
 }
 }
 c.restore()
}
function head(p){
 const dx=-5+3*sin(p-.8),dy=207+2*sin(2*p-1),r=.038*sin(p);
 c.save();c.translate(dx,dy);c.rotate(r);
 // Transform the fixed upper anchor into the moving head's coordinates.
 const x=-dx*cos(r)+(90-dy)*sin(r),y=dx*sin(r)+(90-dy)*cos(r);
 drawShape(`M${x-23} ${y} C${x-10} ${y+29} -9 -54 -24 -44 C-43 -34 -53 -26 -51 -3 Q-50 14 -39 21 Q-24 34 9 26 C36 21 53 5 47 -18 Q43 -33 27 -41 C13 -48 ${x+11} ${y+32} ${x+23} ${y}Z`,earth,5);
 drawShape(`M${x-18} ${y+5} C${x-8} ${y+28} -9 -52 -20 -45 Q-46 -29 -48 -11 Q-43 -15 -33 -5 C-9 -28 25 -15 39 -8 Q41 -27 22 -39 C9 -50 12 -75 ${x+14} ${y+17} Q${x+2} ${y+35} ${x-18} ${y+5}Z`,sand);
 drawShape('M-42 -19 Q-36 -32 -19 -42 Q-7 -50 -7 -69 Q-3 -47 -15 -38 L-10 -39 Q-26 -34 -42 -19',edge);
 drawShape('M10 -64 Q13 -39 25 -34 Q16 -36 10 -44 Q14 -32 24 -28 Q4 -31 10 -64',earth);
 drawShape('M-48 5 Q-40 13 -27 8 C-8 20 25 11 37 -6 Q34 15 12 20 L18 15 Q-9 30 -39 19Z',dark);
 drawShape('M-26 5 C-17 -12 7 -12 28 -21 C18 -11 24 11 -3 15 Q-20 18 -26 5Z M-51 -10 Q-44 -9 -36 6 Q-47 20 -51 -10Z',ink);
 drawShape('M-21 5 Q-14 -4 15 -12 Q12 8 -3 10 Q-15 13 -21 5Z M-48 -4 L-40 6 Q-46 10 -48 -4',amber);
 drawShape('M-4 -6 Q2 0 -5 10 Q-11 3 -4 -6 M-46 0 L-43 4 L-44 8Z',ink);pin(1,-2,2.4,bone);
 drawShape('M-17 17 Q14 20 23 -4 Q27 -10 39 -10 Q29 -7 26 3 L33 0 Q21 21 -17 17Z',sand);
 drawShape('M-28 -3 Q-17 -18 13 -19 Q-16 -14 -28 -3',edge);
 c.restore()
}
const count=24, width=560, height=360, topMargin=16;
const out=process.argv[2]?path.resolve(process.argv[2]):__dirname;
const art=process.argv[2]?out:path.resolve(__dirname,'../../../art/enemies/stiltfang');

function render(n,preview){
 const t=n/count,p=t*T,bob=4*sin(2*p);
 const pad=preview?0:topMargin;
 const canvas=createCanvas(840,540+pad*1.5);
 c=canvas.getContext('2d');
 c.scale(1.5,1.5);
 c.translate(width/2,pad);
 c.lineJoin=c.lineCap='round';
 if(preview){
  c.fillStyle='#1C1F29';
  c.fillRect(-width/2,0,width,height);
  c.fillStyle='#11131b';
  c.beginPath();
  c.ellipse(0,311,262,23,0,0,T);
  c.fill();
 }
 for(const i of [3,1])for(const side of [-1,1])limb(i,side,t,bob);
 c.save();c.translate(0,bob);head(p);c.restore();
 for(const i of [2,0]){
  root(i,t,bob);
  for(const side of [-1,1])limb(i,side,t,bob);
 }
 return canvas;
}

fs.mkdirSync(out,{recursive:true});
fs.mkdirSync(art,{recursive:true});
const sheet=createCanvas(width*count,height+topMargin);
const g=sheet.getContext('2d'),frames=[];
for(let n=0;n<count;n++){
 const pose=render(n,false);
 if(n===0)fs.writeFileSync(path.join(out,'stiltfang.png'),pose.toBuffer('image/png'));
 g.drawImage(pose,n*width,0,width,height+topMargin);
 frames.push(render(n,true).data());
}
fs.writeFileSync(path.join(art,'walk.png'),sheet.toBuffer('image/png'));
execFileSync('ffmpeg',[
 '-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgba','-s','840x540',
 '-r','20','-i','-','-vf',filter,'-loop','0',path.join(out,'walk.gif')
],{input:Buffer.concat(frames)});
