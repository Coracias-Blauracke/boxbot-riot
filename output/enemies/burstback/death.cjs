// Embers death animation. Only the fuse follows the configured delay.
const {sin,cos,PI}=Math,T=2*PI;
const fps=20, fuseFrames=12, emberFrames=14;
const clamp=x=>Math.max(0,Math.min(1,x)),S=x=>clamp(x)**2*(3-2*clamp(x));
const red='#e54e21',orange='#ff8b29',gold='#ffd063',hot='#fff3ba';

function pose(frame){
 const t=Math.min(frame/fuseFrames,1),elapsed=Math.min(frame,fuseFrames)/fps;
 const brace=S(t*5),beat=sin(elapsed*28)*t;
 return {
  t,phase:elapsed*9,age:(frame-fuseFrames)/fps,
  charge:S(t*.96)+.08*beat,
  blink:S(t*6)*(1-S((t-.21)*6))+.84*S((t-.72)*4),
  bob:brace*10+beat*6,stance:brace*10,
  nod:.22*brace-.48*S((t-.42)*2),
  antenna:.45*brace+.14*beat-.78*S((t-.52)*2.6)
 };
}

// Use the walk renderer's context for the fluid, vent and flash.
function effects(c,draw,oval,local){
function glow(x,y,r,alpha){
 c.save();c.globalAlpha*=clamp(alpha);
 const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,'#ffec82');g.addColorStop(.42,'#ff7829');g.addColorStop(1,'#ff391400');
 oval(x,y,r,r,g);c.restore();
}
function heat({charge,t}){
 c.save();c.globalAlpha*=clamp(charge)*.63;c.fillStyle=red;c.fillRect(100,30,500,290);c.restore();
 glow(384,151-90*t,170,charge);
}
function drop(x,y,r,rot=0){
 local(x,y,rot,()=>{
  c.scale(r/10,r/10);
  draw('M0 19 C-2 10 -12 5 -10 -4 Q-9 -14 0 -14 Q11 -14 10 -2 Q9 6 0 19Z',orange,2.4,red);
  oval(-2,-5,4,6,hot);
 });
}
function jet(x,y,h,w,r){
 local(x,y,r,()=>{
  c.scale(w/50,h/150);
  draw('M-11 0 Q-10 -52 -55 -88 Q-19 -72 -17 -103 L-20 -143 Q-1 -106 2 -71 Q22 -88 32 -135 Q48 -88 27 -61 L52 -74 Q18 -38 12 0Z',red);
  draw('M-8 0 Q-8 -52 -30 -72 Q-7 -61 -13 -108 Q0 -88 2 -49 Q20 -62 31 -101 Q29 -66 12 -46 L29 -51 Q8 -25 7 0Z',gold);
  draw('M-4 0 L-8 -51 1 -29 14 -56 4 0Z',hot)
 });
}
function vent({t}){
 if(t<.22)return;
 const q=S((t-.22)*2);
 glow(0,-12,60,q);oval(0,-12,11,5,gold);
 for(let i=0;i<3;i++){
  const a=(t-.23-i*.23)/.33;
  if(a>0&&a<1)drop(9*a,-15-96*a+26*a*a,(6+i*3)*sin(PI*a),.05);
 }
 if(t>.68)jet(0,-12,95*S((t-.68)*3.1),29*q,-.2);
}
function splash(x,y,r,turn,n,amount){
 local(x,y,turn,()=>{
  const pt=(i,d)=>[cos(T*i/n)*d,sin(T*i/n)*d];
  function shape(k,f){
   let path='M'+pt(-.5,r*k*.55).join(' ');
   for(let i=0;i<n;i++){
    const len=r*k*(1+.18*sin(9*i+1)+.09*cos(i*27));
    path+=' Q'+pt(i-.19,len*.43).join(' ')+' '+pt(i,len*amount).join(' ')+
          ' Q'+pt(i+.17,len*.45).join(' ')+' '+pt(i+.5,r*k*.55).join(' ');
   }
   draw(path+'Z',f)
  }
  shape(1,red);shape(.83,orange);shape(.66,gold);shape(.51,hot);
 })
}

function burst(a){
 const k=1-clamp(a/.27);
 if(k>0)local(320,148,0,()=>{
  c.scale(1,.68);
  glow(0,0,315,k);
  const length=161+102*sin((1-k)*PI*.86);
  splash(0,0,length*Math.sqrt(k),-.21,11,1.32);
 });
 // Stable per-ember samples keep each trajectory continuous across frames.
 const count=51;
 for(let i=0;i<count;i++){
  const rand=j=>{const h=sin((i+1)*137.81+j*173.21)*43758.5453;return h-Math.floor(h)};
  const u=a-.105*rand(4),life=.56*(.76+.35*rand(1));
  if(u<0||u>=life)continue;
  const q=u/life,dir=T*i/count-.21+.12*rand(2);
  const reach=282*(.35+.75*rand(6)),gravity=155;
  const distance=63+(reach-63)*(1-(1-q)**3);
  const x=320+cos(dir)*distance,y=142+.68*sin(dir)*distance+gravity*q*q-gravity*.93*q;
  const fade=(1-S((q-.46)/.54))*S((352-y)/36);
  if(fade<.005)continue;
  local(x,y,Math.atan2(.68*sin(dir),cos(dir)),()=>{
   const r=(3+rand(3)*6)*fade;
   glow(0,0,3*r,.57);
   oval(0,0,r*(2.5-1.6*q),r,orange);
   oval(1,0,r*(1.9-1.3*q),r*.65,q>.62?gold:hot);
  });
 }
}
return {heat,vent,burst};
}
module.exports={fps,fuseFrames,emberFrames,pose,effects,bodyOpacity:age=>1-S(age/.11),shadowScale:age=>1-S(age/.34)};
