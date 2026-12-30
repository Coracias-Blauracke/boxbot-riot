// What every weapon drawing shares: the colours and pieces they are built from,
// and make(), which writes one weapon. One folder a family, as output/enemies/
// has one a species. Run from the project root, with the toolchain in
// docs/art_guide.md:
//
//   node output/weapons/<family>/draw.cjs
//
// It writes, for that family alone:
//   art/weapons/<family>/weapon.png    the picture the game draws
//   art/weapons/<family>/layout.json   its length, where it is gripped, how, and
//                                      where a shot leaves, in world units
//   art/weapons/<family>/machine.png, gun.png and their .json   for a family that
//                                      sets a machine down
//   output/weapons/<family>/<family>.png   a preview, held by the robot
//
// Then --import and tools/build_weapons.gd, which gives the family its look.
// lineup.cjs puts them all in one picture. After changing a piece HERE, run
// every draw.cjs again.
//
// A weapon is drawn at PX pixels a world unit, barrel to the right, with 0,0
// about where the grip meets the body. A blade lies along y=0 with the fist at
// 0,0, its edge on the underside and its muzzle at the tip. What circles its
// holder, and a machine, have their middle at 0,0.
//
// Its COLOUR says what it is - nothing is white by default, because the white
// robot is only a base every character's own look is made from. No triggers: a
// fist never reaches one.
const fs=require('node:fs'),path=require('node:path');
const {createCanvas,Path2D,loadImage}=require('@napi-rs/canvas');
const PX=4,HAND=17;
const ink='#17181c',plate='#e6e9f2',shade='#a4abba',steel='#737b8b',dark='#474d5a',deep='#2c3039';
let c;
const P=d=>new Path2D(d);
const line=(d,w,s=ink)=>{c.strokeStyle=s;c.lineWidth=w;c.stroke(P(d))};
const fill=(d,f)=>{c.fillStyle=f;c.fill(P(d))};
// A part: flat colour, a light band along its top, a shadow along its bottom, then the outline.
function part(d,f,hi,hy,lo,ly,w=6){const p=P(d);c.fillStyle=f;c.fill(p);c.save();c.clip(p);
 if(hi){c.fillStyle=hi;c.fillRect(-400,-400,1000,400+hy)} if(lo){c.fillStyle=lo;c.fillRect(-400,ly,1000,400)}
 c.restore();c.strokeStyle=ink;c.lineWidth=w;c.stroke(p)}
const box=(x,y,X,Y,k=5)=>`M${x+k} ${y}L${X-k} ${y}L${X} ${y+k}L${X} ${Y-k}L${X-k} ${Y}L${x+k} ${Y}L${x} ${Y-k}L${x} ${y+k}Z`;
function rivet(x,y,r=3.6){c.beginPath();c.arc(x,y,r+1.6,0,7);c.fillStyle=ink;c.fill();c.beginPath();c.arc(x,y,r-.6,0,7);c.fillStyle=shade;c.fill()}
function disc(x,y,r,f,w=5){c.beginPath();c.arc(x,y,r,0,7);c.fillStyle=f;c.fill();if(w){c.strokeStyle=ink;c.lineWidth=w;c.stroke()}}
const grip=(f=dark)=>part('M-20 -30L22 -30L16 46L-28 46L-32 38Z',f,null,0,deep,34);

// --- the shorter vocabulary most families are written in. Shapes shade
// themselves: a lighter band on top and a darker one below, mixed from one colour.
const wood='#a5683c',brass='#e3ab3f',copper='#cf7a4b',red='#d8463c',blue='#3d7fd0',green='#5f9a45',
 orange='#ee7a26',yellow='#f4c22f',purple='#7a5bc0',pink='#e76aa0',teal='#2fa79c',ice='#a9e2f7',cream='#e9dcb8',olive='#77804a';
const mix=(a,b,k)=>'#'+[1,3,5].map(i=>Math.round(parseInt(a.slice(i,i+2),16)*(1-k)+parseInt(b.slice(i,i+2),16)*k).toString(16).padStart(2,'0')).join('');
const light=(f,k=.34)=>mix(f,'#ffffff',k),dim=(f,k=.36)=>mix(f,'#141628',k);
// any outline, light above hy and dark below ly
const S=(d,f,hy=null,ly=0,w=6)=>part(d,f,hy===null?null:light(f),hy,hy===null?null:dim(f),ly,w);
// a box, and a bar: the same laid along y, h thick
const B=(x,y,X,Y,f=steel,k=5,w=6)=>S(box(x,y,X,Y,k),f,y+(Y-y)*.3,Y-(Y-y)*.3,w);
const bar=(x,X,y,h,f=steel,k=4)=>B(x,y-h/2,X,y+h/2,f,k);
// a ball, cut in hard facets the way the creatures' shells are
function C(x,y,r,f,w=6){const p=(...a)=>pts(a.map(([k,t])=>[x+k*r*Math.cos(t),y+k*r*Math.sin(t)]));
 disc(x,y,r,f,0);c.save();c.beginPath();c.arc(x,y,r,0,7);c.clip();
 fill(p([1.2,.1],[.5,.5],[.45,2.3],[1.2,2.9],[1.6,2],[1.6,1]),dim(f));fill(p([1,-2.9],[.95,-2.2],[.9,-1.4],[.3,-1.7],[.4,-2.7]),light(f));
 c.restore();c.beginPath();c.arc(x,y,r,0,7);c.strokeStyle=ink;c.lineWidth=w;c.stroke()}
// a hose, a cable, a bent tube
function H(d,w,f){line(d,w+11);line(d,w,f);c.save();c.translate(0,-w*.22);line(d,w*.28,light(f,.4));c.restore()}
const R=(...at)=>{for(let i=0;i<at.length;i+=2)rivet(at[i],at[i+1])};
// n slots across a surface
const V=(x,y,n,step,h,w=5)=>{for(let i=0;i<n;i++)line(`M${x+i*step} ${y}L${x+i*step} ${y+h}`,w)};
const pts=a=>'M'+a.map(p=>p.map(v=>v.toFixed(1)).join(' ')).join('L')+'Z';
const round=(x,y,n,at)=>Array.from({length:n},(_,i)=>{const [r,t]=at(i);return [x+r*Math.cos(t),y+r*Math.sin(t)]});
function saw(x,y,r,n,f='#c9d0da',hub=steel){const o=[];for(let i=0;i<n;i++){const t=i*2*Math.PI/n;o.push([x+r*Math.cos(t),y+r*Math.sin(t)],[x+r*.8*Math.cos(t+.12),y+r*.8*Math.sin(t+.12)])}
 S(pts(o),f,y-r*.35,y+r*.4);disc(x,y,r*.46,dim(f,.18),4);C(x,y,r*.2,hub,4)}
function gear(x,y,r,n,f=brass,hub=dark){const s=Math.PI/n/2;S(pts(round(x,y,n*4,i=>[i%4<2?r:r*.78,(i>>2)*2*Math.PI/n+[-1.0,1.0,1.45,2.55][i%4]*s])),f,y-r*.35,y+r*.4);disc(x,y,r*.4,dim(f,.25),4);disc(x,y,r*.2,hub,4)}
const star=(x,y,r,f,n=5,k=.45,w=4)=>{const p=pts(round(x,y,n*2,i=>[i%2?r*k:r,i*Math.PI/n-Math.PI/2]));fill(p,f);if(w)line(p,w)};
// glass with something in it, `full` 0 to 1
function tank(x,y,X,Y,f,full=.7,k=10){const d=box(x,y,X,Y,k),l=Y-(Y-y)*full;c.save();c.clip(P(d));c.fillStyle='#c4d8e0';c.fillRect(x,y,X-x,Y-y);c.fillStyle=f;c.fillRect(x,l,X-x,Y-l);c.fillStyle=light(f,.45);c.fillRect(x,l,X-x,5);c.fillStyle=dim(f,.25);c.fillRect(x,Y-(Y-y)*.18,X-x,Y);c.restore();line(d,6);line(`M${x+9} ${y+12}L${x+9} ${Y-14}`,5,'#ffffff')}
function coil(x,X,y,h,n,f=copper){const s=(X-x)/n;for(let i=0;i<n;i++)B(x+i*s,y-h/2,x+(i+1)*s-1,y+h/2,f,Math.min(6,s/3),5)}
// signs a weapon is told by
const sign=(d,x,y,s,f,w=4)=>{c.save();c.translate(x,y);c.scale(s,s);c.lineJoin='round';line(d,w*2/s);fill(d,f);c.restore()};
const zap=(x,y,s,f='#ffe45c')=>sign('M3 -14L-9 3L-1 3L-4 14L9 -4L1 -4Z',x,y,s,f);
const flame=(x,y,s,f='#ff9a2e')=>{sign('M0 -16C8 -7 11 -2 10 5C9 12 4 14 0 14C-5 14 -10 11 -10 4C-10 0 -7 -3 -6 -7C-3 -5 -2 -4 -2 -2C1 -6 1 -11 0 -16Z',x,y,s,f);c.save();c.translate(x,y+s*5);c.scale(s*.45,s*.45);fill('M0 -16C8 -7 11 -2 10 5C9 12 4 14 0 14C-5 14 -10 11 -10 4C-10 -2 -3 -6 0 -16Z','#ffe98a');c.restore()};
const drop=(x,y,s,f)=>{sign('M0 -14C7 -4 9 0 9 5C9 11 5 14 0 14C-5 14 -9 11 -9 5C-9 0 -7 -4 0 -14Z',x,y,s,f);disc(x-3*s,y+5*s,2.4*s,'#ffffff',0)};
const flake=(x,y,s,f='#ffffff')=>{for(const [w,k] of [[5.5,ink],[2.6,f]])for(let i=0;i<3;i++){const a=i*Math.PI/3,u=Math.cos(a)*12*s,v=Math.sin(a)*12*s;line(`M${x-u} ${y-v}L${x+u} ${y+v}`,w*s*.8,k)}};
const bug=(x,y,s,f=ink)=>{for(const k of [-1,1])line(`M${x} ${y-5*s}L${x+k*9*s} ${y-9*s}M${x} ${y}L${x+k*11*s} ${y}M${x} ${y+5*s}L${x+k*9*s} ${y+10*s}`,2.4*s,f);disc(x,y+2*s,6*s,f,0);disc(x,y-7*s,3.6*s,f,0)};
// a wooden or wrapped handle along y=0
function haft(x,X,f=wood,h=20,wrap=null){bar(x,X,0,h,f);if(wrap)for(let i=-24;i<=24;i+=12)line(`M${i-4} ${h/2-3}L${i+4} ${-h/2+3}`,6,wrap)}
const stock=(x,y,f,l=90)=>S(`M${x} ${y-16}L${x-l*.45} ${y-10}L${x-l} ${y-14}L${x-l} ${y+44}L${x-l*.72} ${y+40}L${x-l*.4} ${y+22}L${x} ${y+22}Z`,f,y-4,y+22);

// The picture trimmed to what is drawn, with two clear pixels round it.
// How a hand takes it: a finger along the barrel, a fist round a handle lying the
// way the weapon points, a palm under a load, a fist round something upright, or
// no hand - a glove IS one, a drone flies, and what circles its holder is not held.
// The same words as WeaponLook.Hold.
const HANDS=['trigger','handle','support','side','none'];
function render(paint,{hold,muzzle,hand='none',hand_at=hold}){
 if(!HANDS.includes(hand))throw Error(`no such hand: ${hand}`);
 const W=1200,H=800,X=500,Y=450,cv=createCanvas(W,H);
 c=cv.getContext('2d');c.translate(X,Y);c.lineJoin=c.lineCap='round';paint(c);
 const d=c.getImageData(0,0,W,H).data;let l=W,t=H,r=0,b=0;
 for(let y=0;y<H;y++)for(let x=0;x<W;x++)if(d[(y*W+x)*4+3]){l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y)}
 l-=2;t-=2;r+=3;b+=3;
 const picture=createCanvas(r-l,b-t);picture.getContext('2d').drawImage(cv,-l,-t);
 // A point a hair off the drawing is pulled onto it; one further off is a mistake.
 const onto=(v,far)=>{const w=Math.min(Math.max(v,1),far-1);if(Math.abs(w-v)>16)throw Error(`a point is ${Math.abs(w-v)} px off the drawing`);return w/PX};
 const at=([x,y])=>[onto(x+X-l,r-l),onto(y+Y-t,b-t)];
 return {picture,layout:{length:(r-l)/PX,grip:at(hold),muzzle:at(muzzle),hand,hand_at:[(hand_at[0]-hold[0])/PX,(hand_at[1]-hold[1])/PX]}};
}
// Robots holding weapons, `cols` to a row: [{id,picture,layout}].
async function preview(held,cols,file){
 const [body,head,foot,fist,trigger,support]=await Promise.all(['body','head','foot','hand_back','hand_trigger','hand_support'].map(n=>loadImage(`art/robots/base/${n}.png`)));
 const Z=3,cw=500,ch=300,cv=createCanvas(cw*cols,ch*Math.ceil(held.length/cols)),g=cv.getContext('2d');
 g.fillStyle='#1c1f29';g.fillRect(0,0,cv.width,cv.height);
 held.forEach(({id,picture,layout},i)=>{
  const x=cw*(i%cols),y=ch*Math.floor(i/cols);
  g.save();g.translate(x+90,y+150);g.scale(Z,Z);
  const fh=22*foot.height/foot.width,bw=60*body.width/body.height,fw=HAND*fist.width/fist.height;
  for(const s of [-11,11]){g.save();g.translate(s,28);g.scale(-1,1);g.drawImage(foot,-11,-fh/2,22,fh);g.restore()}
  for(const layer of [body,head])g.drawImage(layer,-bw/2,-44,bw,60);
  g.translate(40,0);
  g.drawImage(picture,-layout.grip[0],-layout.grip[1],layout.length,picture.height/PX);
  g.translate(...layout.hand_at);
  if(layout.hand==='handle')g.rotate(Math.PI/2);
  const palm={trigger,support}[layout.hand];
  if(palm)g.drawImage(palm,-16,-12,32,24);
  else if(layout.hand!=='none')g.drawImage(fist,-fw/2,-HAND/2,fw,HAND);
  g.restore();
  g.fillStyle='#cfd6e2';g.font='600 20px "Segoe UI"';g.fillText(id,x+30,y+280);
 });
 fs.writeFileSync(file,cv.toBuffer('image/png'));
}
// The points, in drawing pixels: `hold` is the grip, `muzzle` where a shot leaves,
// `hand` how it is held and `hand_at` where that hand goes when not on the grip.
// `more` is for a family that puts a MACHINE down: {machine:[paint,points]} is
// how it stands on the floor, {gun:[paint,points]} what turns on top of it.
async function make(folder,paint,points,more={}){
 const id=path.basename(folder),art=path.resolve('art/weapons',id);
 fs.mkdirSync(art,{recursive:true});
 const write=(name,layout,{picture,layout:found})=>{
  fs.writeFileSync(path.join(art,name+'.png'),picture.toBuffer('image/png'));
  fs.writeFileSync(path.join(art,layout+'.json'),JSON.stringify(found)+'\n');
 };
 const held=render(paint,points);
 write('weapon','layout',held);
 for(const [name,[draw,at]] of Object.entries(more))write(name,name,render(draw,at));
 await preview([{id,...held}],1,path.join(folder,id+'.png'));
}
module.exports={ink,plate,shade,steel,dark,deep,wood,brass,copper,red,blue,green,orange,yellow,purple,pink,teal,ice,cream,olive,
 P,line,fill,part,box,rivet,disc,grip,light,dim,S,B,bar,C,H,R,V,pts,round,saw,gear,star,tank,coil,zap,flame,drop,flake,bug,haft,stock,make,preview};
