// Scuttleback. Run from the project root using the enemy art guide toolchain.
const fs=require('node:fs'),path=require('node:path'),sharp=require('sharp');
const {createCanvas,Path2D,loadImage}=require('@napi-rs/canvas');
const {execFileSync}=require('node:child_process');
const out=__dirname, tmp=path.resolve('.godot/scuttleback');
fs.mkdirSync(tmp,{recursive:true});
const {shell_stone:stone,shell_sand:sand,shell_earth:earth,outline:ink,joints:joint,shell_edge:edge,bone,eye:amber}=require('../palettes/loess.cjs');
const {sin,cos,PI,atan2,hypot}=Math,T=2*PI;
let c;
function shape(d,f,w=0,s=ink){
 const a=new Path2D(d);if(f){c.fillStyle=f;c.fill(a)}if(w){c.strokeStyle=s;c.lineWidth=w;c.stroke(a)}
}
function at(x,y,r,fn){c.save();c.translate(x,y);c.rotate(r);c.translate(-x,-y);fn();c.restore()}
function pin(x,y,r,f){c.fillStyle=f;c.beginPath();c.arc(x,y,r,0,T);c.fill()}
function segment(a,b,w,far,spike){
 const [x,y]=a,dx=b[0]-x,dy=b[1]-y,L=hypot(dx,dy);
 c.save();c.translate(x,y);c.rotate(atan2(dy,dx));c.scale(L/50,w/10);
 shape('M-3 -5 Q6 -13 20 -9 L49 -4 L52 3 L41 6 L17 10 Q1 11 -3 4Z',far?joint:earth,4.6);
 if(spike)shape('M17 -8 L15 -16 L30 -6Z',far?joint:earth,3);
 shape('M0 -4 Q7 -11 18 -7 L42 -3 L37 1 L7 2Z',far?earth:sand);
 if(!far)shape('M4 -4 L12 -7 L23 -5 L8 -2Z',edge);
 c.restore()
}
function leg(i,far,p,bob){
 // Alternating tripods with a small delay along each side.
 const t=(p/T+2+(far?.5:0)-[0,.43,.88][i])%1, u=Math.max(0,(t-.56)/.44);
 const dx=(u?cos(PI*u):2*t/.56-1)*[20,18,23][i],lift=15*sin(PI*u)**2;
 const a=[[178,150],[250,151],[293,149]][i];a[1]+=bob;
 const x=(far?[104,211,329]:[155,269,399])[i]+dx,y=(far?204:216)-lift;
 const b=[x,y-8],k=[(far?[101,183,300]:[138,226,345])[i]+dx*.68,[174,172,171][i]+bob*.6-lift*.29];
 segment(a,k,11,far,false);segment(k,b,8,far,true);pin(...k,7,ink);pin(...k,4,far?earth:sand);
 at(x,y-8,(i===2?-.4:.4)*sin(PI*u),()=>{
 const f=i===2?1:-1;c.save();c.translate(x,y-8);c.scale(f,1);
 shape('M-5 -4 L5 -4 L10 3 Q23 2 24 11 Q15 6 8 10 L-3 5Z',far?earth:sand,4);c.restore()})
}
function wing(p){
 at(210,123,.061*sin(p-1.3)+.014*sin(2*p),()=>{
 shape('M363 143 Q425 135 454 103 Q448 130 423 149 Q459 150 481 136 Q463 165 390 163Z',earth,6);
 shape('M419 155 L463 145 Q447 155 419 157Z',sand);
 shape('M179 117 Q223 81 330 103 L429 140 Q410 184 308 182 Q199 186 179 143Z',joint,7);
 for(let i=0;i<4;i++){c.save();c.translate(256+i*40,145-i*i*.9);shape('M0 -9 L42 0 Q50 21 24 34 L5 34 Z',earth,4);shape('M10 15 L37 12 L31 19 L12 23Z',sand);c.restore()}
 shape('M173 102 Q211 59 301 78 Q377 91 432 144 Q398 165 304 160 Q227 157 176 129Z',earth,8);
 shape('M188 101 Q239 65 306 84 Q370 98 419 141 Q320 158 235 129Z',sand);
 shape('M236 87 Q311 64 400 130 L325 101 L268 99Z',edge);
 shape('M214 87 Q245 64 336 96 Q290 131 212 120Z',stone,5);
 shape('M223 86 Q266 71 320 96 L279 90 L241 105Z',edge);
 shape('M265 123 Q320 122 382 139 L329 132Z',earth);
 shape('M319 110 L369 127 L333 118Z',earth);
 })
}
function feeler(x,y,p,far){
 let a=x,b=y;
 for(let j=1;j<=11;j++){
 const t=j/11,X=x+(far?74:158)*t*t+34*t,Y=y-(far?157:110)*t+(far?80:60)*t*t+9*t*t*sin(p-t*2.3)+5*t*sin(2*p-t);
 const d='M'+a+' '+b+'L'+X+' '+Y;
 shape(d,null,11-7*t);shape(d,null,Math.max(.7,6.4-5*t),far?earth:sand);
 if(j%2===0)pin(X,Y,3.8-2.7*t,ink);a=X;b=Y
 }
}
function front(p){
 at(147,131,.09*sin(p+.5)+.028*sin(2*p),()=>{
 feeler(74,114,p+.94,true);
 shape('M58 144 Q99 120 135 122 L140 159 Q115 185 72 172Z',joint,7);
 at(64,160,.23*sin(p),()=>{shape('M75 151 Q28 148 42 190 Q43 171 70 171Z',sand,6);shape('M43 171 Q43 160 60 158 L50 165Z',bone)});
 shape('M57 155 Q43 123 82 96 Q128 68 159 110 Q172 143 128 161 L94 172Z',earth,7);
 shape('M56 142 Q58 97 117 94 Q148 93 151 123 L118 139 L80 159Z',sand);
 shape('M65 124 Q76 99 108 99 L86 110Z',edge);
 shape('M79 134 Q109 108 142 110 L128 141 Q106 166 82 145Z',ink,4);
 shape('M87 134 L130 116 Q124 144 103 146 Q91 146 87 134Z',amber);
 pin(100,132,7,ink);pin(96,129,3,bone);
 shape('M76 130 L104 111 L143 104 Q120 110 86 136Z',edge,4);
 shape('M53 151 Q61 134 76 147 L93 161 L72 174 L54 168Z',earth,6);
 shape('M57 151 L68 147 L80 158 L64 156Z',sand);
 at(92,162,-.27*sin(p),()=>{shape('M86 158 Q101 148 110 163 Q107 190 63 192 Q86 181 86 158Z',sand,6);shape('M94 163 L102 162 Q100 178 79 185 Q91 176 94 163Z',bone)});
 at(91,106,-.073-.065*sin(p+.5),()=>feeler(91,106,p,false));
 })
}
function frame(i){
 const p=T*i/16,bob=-10+3*sin(2*p),cv=createCanvas(1536,720);c=cv.getContext('2d');c.scale(3,3);c.lineJoin=c.lineCap='round';
 for(let j=2;j>=0;j--)leg(j,true,p,bob);
 c.save();c.translate(0,bob);
 shape('M117 129 Q186 99 278 122 L316 171 Q215 193 130 159Z',joint,7);wing(p);c.restore();
 for(let j=2;j>=0;j--)leg(j,false,p,bob);
 c.save();c.translate(0,bob);
 at(177,115,.04*sin(2*p-.6),()=>{
 shape('M105 99 Q145 62 208 67 Q230 72 231 110 L212 145 Q163 158 135 139Z',earth,8);
 shape('M117 97 Q148 69 203 71 Q225 78 222 101 Q199 128 172 134 L142 119Z',sand);
 shape('M129 94 Q151 72 204 76 L170 91 L156 89Z',edge);
 shape('M151 86 L171 79 L185 79 L160 85Z',bone);
 shape('M177 134 L202 119 L217 98 L211 127Z',stone);
 });front(p);c.restore();return cv.toBuffer('image/png')
}
async function main(){
 const cells=[];
 for(let i=0;i<16;i++){
 const raw=frame(i),file=String(i).padStart(2,'0')+'.png';
 const game=await sharp(raw).resize(256,120).png().toBuffer();
 cells.push({input:game,left:256*i,top:0});
 if(!i)await sharp(raw).resize(1024).toFile(path.join(out,'scuttleback.png'));
 const pose=await loadImage(await sharp(raw).resize(672).png().toBuffer());
 const cv=createCanvas(768,416),g=cv.getContext('2d');
 g.fillStyle='#423e50';g.fillRect(0,0,768,416);
 g.fillStyle='#11111b88';g.beginPath();g.ellipse(384,329,672*.409,672*.078,0,0,T);g.fill();
 g.drawImage(pose,48,329-315*.92,672,315);
 fs.writeFileSync(path.join(tmp,'walk'+file),cv.toBuffer('image/png'));
 }
 const art=path.resolve('art/enemies/scuttleback');
 fs.mkdirSync(art,{recursive:true});
 await sharp({create:{width:4096,height:120,channels:4,background:'#00000000'}}).composite(cells).png().toFile(path.join(art,'walk.png'));
 execFileSync('ffmpeg',['-loglevel','error','-y','-framerate','20','-i',path.join(tmp,'walk%02d.png'),'-filter_complex','split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none','-loop','0',path.join(out,'walk.gif')])
}
main().catch(e=>{console.error(e);process.exitCode=1});
