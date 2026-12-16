// Timed poses for draw.cjs. Release on frame 20 (zero-based).
const {Path2D}=require('@napi-rs/canvas');
const {shell_edge:H,bone:B,shell_sand:A,outline:I,shell_earth:E,shell_wet_earth:W,shell_clay:C}=require('../palettes/loess.cjs');
const {sin,cos,atan2}=Math,cl=x=>Math.min(1,Math.max(0,x)),ease=x=>cl(x)**2*(3-2*cl(x));
const clips=[{name:'hatch',frames:40,fps:20,release:20}];
function attackPose(clip,i){
 const t=i-clip.release,k=ease(i/16)*(.94+.07*cos(i*1.14)),s=ease((i-14)/7);
 return {t,k,s,shadow:1-ease(t/8)};
}
function drawAttack({c,path,oval,at,skin},i,{t,k,s}){
 let body;
 function thread(x,y,X,Y,bend,w){
  const m=(x+X)/2,n=(y+Y)/2+bend;
  path(`M${x} ${y-w} Q${m} ${n+w*.64} ${X} ${Y-w} L${X} ${Y+w} Q${m} ${n-w*.64} ${x} ${y+w}Z`,C,2.4,W)
 }
 function flap(t,j){
  const curl=sin(t*.5+j*3)*25,tip=52+19*cos(t*.46+j),a=15+curl;
  let d=`M-49 8 C-68 -15 -45 -45 -13 -37 C12 -31 9 -10 ${tip} ${a-20} Q${tip+17} ${a-16} ${tip-4} ${a-10} Q20 -7 33 12 C46 32 19 14 16 24 Q10 54 -14 33 Q-42 30 -49 8Z`;
  path(d,C,7);c.save();c.clip(new Path2D(d));
  path(`M-70 -60 H90 V${a-22} Q13 ${a-4} 9 2 C-6 28 -21 3 -32 23 L-56 26Z`,H);
  path(`M-59 -50 L40 -56 Q17 -29 62 ${a-22} Q25 ${a-14} -3 -1 Q-10 10 -22 6 Q-39 4 -48 14Z`,B);
  path('M-28 -44 Q-4 -28 -15 1 Q-14 -24 -41 -36Z',A);
  path('M-42 15 Q-17 30 -1 13 Q-15 38 -42 15',W);
  c.restore()
 }
 
  if(t<1){
   const gap=92*s,low=-58+252*s,mid=236+9*sin(i*.7),L=mid-gap,R=mid+gap;
   const tear=`M${L} -160 C${L+24} 12 ${mid-13-1.6*gap} ${low-90} ${mid-34*s} ${low-18} C${mid-8*s} ${low+4} ${mid+14*s} ${low+6} ${mid+30*s} ${low-14} C${mid+gap*1.35} ${low-53} ${R-30} 25 ${R+12} -160`;
   c.save();
   if(s>0)c.clip(new Path2D(tear+' H600 V270 H-170 V-160Z'));
   at(240,201,0,()=>at(-240,-201,0,()=>{body=skin(4+k*6,k)}),1+.07*k+.15*s,1-.24*s);
   if(s>0){
    c.save();c.translate(240,201);c.scale(1+.07*k+.15*s,1-.24*s);c.translate(-240,-201);c.clip(body);c.translate(240,201);c.scale(1/(1+.07*k+.15*s),1/(1-.24*s));c.translate(-240,-201);path(tear,null,63,C);path(tear,null,32,W);path(tear,null,15,I);c.restore()
   }
   c.restore();
     if(i>=17){
    let z=(i-16)/4;
    at(L-6,9+46*z,-.45*z,()=>{
     path('M-29 12 Q-24 -7 -12 -15 Q-2 -26 11 -23 Q29 -17 13 -7 Q3 -3 13 26 Q-3 19 -8 6 Q-9 -4 -29 12',B,5);
     path('M-6 -15 Q16 -26 16 -15 Q0 -11 8 15 Q-10 -1 -6 -15',C)
    },z)
    at(R+1,3+34*z,.25*z,()=>{
     path('M35 17 Q18 -23 2 -12 Q-5 -7 -14 -15 Q-20 -19 -20 -10 C-19 6 -1 -1 -7 33 Q-3 19 9 10 Q22 1 35 17',B,5);
     path('M-16 -9 Q7 3 2 -7 Q12 -3 -4 17 Q-2 2 -16 -9',C)
    },z)
   }
   if(i>=17&&i<=18)thread(L-2,10+34*s,R+5,9+22*s,12,10-i+16)
   if(i>=18&&i<=19)thread(L-3,56+25*s,R+6,47+22*s,26,10-(i-17)*3)
   if(i>=19)thread(L+9,100+33*s,R-3,91+20*s,20,11-(i-18)*3)
  }
  if(t>=1){
  const bits=[[90,126,-1,12,11,.17,1.31],[124,51,-1,9,24,-.24,.88],[170,173,-1,9,6,-.18,.79],[359,156,1,13,9,.21,1.19],[388,86,1,9,20,-.26,.98],[300,115,1,11,26,.29,.62],[274,182,1,13,5,-.34,.66],[200,75,-1,13,27,.34,.45]];
  bits.forEach(([x,y,dir,v,h,r,size],j)=>{
  const f=t,life=1-ease((f-7-j%4)/8),stretch=1+.38*cos(f*.65+j)*Math.exp(-f*.09);
  let xx=x+dir*v*(f-.018*f*f),yy=y-h*f+1.55*f*f,ground=202-38*size*life;
  let land=cl((yy-ground+14)/22);
  yy=Math.min(yy,ground)+land*21*life;
  if(life>0)at(xx,yy,r*f*(1-land*.97)+.3*sin(j)*(1-land),()=>flap(f,j),-dir*size*life*(stretch+.2*land),size*life*(1-.55*land)/stretch)
  })
  if(t<3)thread(143-7*t,147,327+8*t,155,35,7-2*t)
  }
  if(t>=-2)for(let j=0;j<31;j++){
  let n=(j*17%41)/41,g=(j*7%37)/37,dir=j%2?1:-1,f=t+2-j%6;
  if(f<0)continue;
  let vx=dir*(4+16*n),vy=-(8+23*g),x=240+dir*(13+j%5*11)+vx*f,y=45+90*n+vy*f+1.48*f*f;
  let a=(.32+.76*((j*13)%31)/31)*ease((204-y)/34)*ease((375-Math.abs(x-240))/49)*(1-ease((f-7)/9));
  if(a>.01)at(x,y,atan2(vy+2.96*f,vx),()=>{path('M-17 0 Q-8 -2 0 -7 C16 -13 18 10 2 7 Q-5 4 -17 0',j%3?C:H,2.6);oval(6,-3,3,1.7,B)},a*(1.55-.65*ease(f/9)),a)
  }
}
module.exports={clips,attackPose,drawAttack};
