// Burstback's curved leg, used by the walk and the death clips.
// Local coordinates face right, with the hip at the origin.
const {Path2D}=require('@napi-rs/canvas');
const {outline:ink,joints:joint,shell_earth:earth,shell_sand:sand,
 shell_edge:edge,shell_wet_earth:dark,bone}=require('../palettes/loess.cjs');

module.exports=function leg(c,ax,ay,far=false){
 const distance=Math.hypot(ax,ay);
 const thigh=38,shin=37;
 if(distance>=thigh+shin || distance<=Math.abs(thigh-shin))throw Error('Burstback leg out of reach');
 const bend=Math.acos((distance**2+thigh**2-shin**2)/(2*distance*thigh));
 const angle=Math.atan2(ay,ax)-bend;
 const kx=thigh*Math.cos(angle),ky=thigh*Math.sin(angle);
 function paint(d,fill,width=0){
  const path=new Path2D(d);
  if(fill){c.fillStyle=fill;c.fill(path)}
  if(width){c.strokeStyle=ink;c.lineWidth=width;c.stroke(path)}
 }
 // A single outline surrounds the whole limb. Only the inside fold
 // separates the shin from the softer, wider thigh.
 for(const outline of [true,false]){
  const w=outline?5.5:0;
  c.save();c.rotate(angle);
  paint('M-9 -10 Q1 -19 16 -9 Q25 -3 39 -6 L41 4 C21 7 9 23 -4 12 Q-18 0 -9 -10Z',far?joint:earth,w);
  if(!outline){
   paint('M-7 -8 Q1 -15 13 -6 Q22 0 32 -2 Q7 15 -2 6Z',far?earth:sand);
   paint('M-5 -9 Q4 -11 14 -3 L3 -4Z M9 6 L25 0 16 6Z',far?sand:edge);
  }
  c.restore();
  c.save();c.translate(ax,ay);
  paint('M-6 -4 Q-4 9 8 14 L10 25 Q20 10 5 -4Z',far?earth:edge,w);
  if(!outline)paint('M1 1 Q13 6 12 18 L9 11Z',far?joint:bone);
  c.restore();
  c.save();c.translate(kx,ky);c.rotate(Math.atan2(ay-ky,ax-kx));
  const inside='M39 5 Q29 3 24 6 L28 11 Q18 10 8 6 Q4 5 0 5';
  paint(inside+' C-11 5 -8 -9 4 -11 Q20 -16 39 -5Z',far?earth:sand,w);
  if(!outline){
   paint('M-5 2 Q-4 -12 18 -9 L31 -5 Q9 -7 2 2Z',far?sand:edge);
   if(!far)paint('M-3 -3 Q1 -10 13 -9 L4 -6Z',bone);
   paint('M6 3 Q18 -5 34 1 L19 3 22 7Z',far?dark:earth);
   paint(inside,null,3.5);
  }
  c.restore();
 }
};
