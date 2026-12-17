// Timed poses for draw.cjs. Frame indices are zero-based at 20 fps.
// Spine order in the drawing is upper, lower, middle.
const clips = [
 {name:'volley', frames:26, shots:[16,16,16]},
 {name:'burst', frames:36, shots:[21,26,16]}
];
function smooth(x){
 const u=Math.max(0,Math.min(1,x));
 return u*u*(3-2*u);
}
function attackPose(clip,frame){
 const last=Math.max(...clip.shots);
 const age=frame-last;
 const progress=Math.min(1,frame/16);
 const charge=smooth(frame/3)*(1-smooth((frame-15)/2));
 const kick=age>=0?age:(frame>=16?(frame-16)%5:-1);
 const pulse=kick<0?0:1-smooth(kick/3);
 const swell=.29*smooth((frame-9)/7)*(1-smooth(age/3))*(1-.45*pulse);
 const brace=smooth(frame/11)*(1-smooth((age+1)/2))
             -.53*smooth(age/1.5)*(1-smooth((age-1.5)/4.5))
             -(age<0 ? .65*pulse : 0);
 const spines=clip.shots.map(shot=>{
  const heat=shot===16?smooth((frame-6)/9):smooth((frame-shot+5)/4);
  return frame<shot?{length:1,heat}:{length:smooth((age-2)/7),heat:0};
 });
 return {progress,charge,brace,swell,spines,flash:pulse,
         flashY:!pulse || clip.name==='volley' ? 0 : [-23,23,0][clip.shots.indexOf(frame-kick)]};
}

function deform([x,y],height,pose){
 const neck=smooth((240-height)/135);
 const torso=Math.min(1,Math.max(0,(320-height)/95));
 return [x+pose.brace*(54*neck+7*torso)-pose.swell*6*neck,
         y+pose.brace*(20*torso+8*neck)+(height-84)*pose.swell*smooth((158-height)/54)];
}

function glow(c,x,y,r,alpha){
 if(alpha<=0)return;
 c.save();
 c.globalAlpha=alpha;
 const g=c.createRadialGradient(x,y,0,x,y,r);
 g.addColorStop(0,'#ffb74aff');
 g.addColorStop(.28,'#ff4329ed');
 g.addColorStop(1,'#ff281000');
 c.fillStyle=g;
 c.fillRect(x-r,y-r,2*r,2*r);
 c.restore();
}
function impulse(c,x,y,start,pose,radius){
 const u=pose.progress-start;
 const alpha=pose.charge*(radius===22
  ? smooth((u+.13)/.16)*(1-.68*smooth((u-.07)/.26))
  : Math.exp(-((u/.12)**2)));
 if(alpha<.001)return;
 glow(c,x,y,radius*2.35,alpha);
 c.save();
 c.globalAlpha=alpha;
 c.fillStyle='#ff4924';
 c.beginPath(); c.arc(x,y,radius*.76,0,2*Math.PI); c.fill();
 c.fillStyle='#fff0aa';
 c.beginPath(); c.arc(x-radius*.12,y-radius*.14,radius*.45,0,2*Math.PI); c.fill();
 c.restore();
}

module.exports={clips,attackPose,deform,glow,impulse};
