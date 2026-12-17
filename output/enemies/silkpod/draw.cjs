// Silkpod. Run node output/enemies/silkpod/draw.cjs [preview_directory].
// Idle loops for 64 frames at 20 fps. Hatch plays once for 24 frames at
// 20 fps, releasing the separate creature on zero-based frame 12 (0.6 s).
// 240 x 150 cells, drawn at 120 x 75 world units (content/appearances/silkpod_*.tres).
const fs=require('node:fs'),path=require('node:path');
const {execFileSync}=require('node:child_process');
const {createCanvas,Path2D}=require('@napi-rs/canvas');
const root=path.resolve(__dirname,'..');
const filter=require(path.join(root,'gif_filter.cjs'));
const {outline:ink,shell_earth:earth,shell_wet_earth:dark,shell_edge:edge,shell_sand:sand,bone}=require(path.join(root,'palettes/loess.cjs'));
const {sin,cos,atan2,PI}=Math,tau=PI*2;
const out=process.argv[2] ? path.resolve(process.argv[2]) : __dirname;
const art=process.argv[2] ? out : path.resolve(__dirname,'../../../art/enemies/silkpod');
fs.mkdirSync(out,{recursive:true});
fs.mkdirSync(art,{recursive:true});
const frame=createCanvas(960,600);
let c=frame.getContext('2d');
c.scale(2,2);
c.lineCap=c.lineJoin='round';
// The egg was enlarged 2x in the game after it was drawn, so its sheets hold
// half the pixels per world unit the other species have - and a 64-frame idle
// cannot grow, being 15,360 px wide already. The LINEUP alone gets the idle
// again at twice the size, drawn by the same code on a canvas twice as dense,
// so the egg there is downscaled from more detail like its neighbours
// (output/enemies/lineup.cjs reads <sheet>_lineup.png when one exists).
const large=createCanvas(1920,1200), cl=large.getContext('2d');
cl.scale(4,4);
cl.lineCap=cl.lineJoin='round';
function paint(p, fill, width = 0, stroke = ink) {
  if (typeof p === 'string') p = new Path2D(p);
  if (fill) { c.fillStyle = fill; c.fill(p); }
  if (width) { c.lineWidth = width; c.strokeStyle = stroke; c.stroke(p); }
}
function oval(x, y, rx, ry, fill, width = 0, angle = 0) {
  const p = new Path2D();
  p.ellipse(x, y, rx, ry, angle, 0, tau);
  paint(p, fill, width);
}
function local(x, y, angle, draw) {
  c.save();
  c.translate(x, y);
  c.rotate(angle);
  draw();
  c.restore();
}

function along([a,b,d,e],t) {
  const u=1-t;
  return a.map((v,i)=>u*u*u*v+3*u*u*t*b[i]+3*u*t*t*d[i]+t*t*t*e[i]);
}

// A solid core with soft clumps of silk and short loops along its edge.
// The loops follow the local tangent and keep their positions as it bends.
function silk(points,width,clumps) {
  const [a,b,d,e]=points;
  const path = new Path2D(`M${a} C${b} ${d} ${e}`);
  c.save();
  c.translate(0,1.7);
  paint(path,null,width+2,earth);
  c.restore();
  paint(path,null,width,edge);
  c.save();
  c.translate(0,-.8);
  paint(path,null,width*.7,bone);
  c.restore();
  for (const [t,size] of clumps) {
    const [x,y]=along(points,t);
    const [px,py]=along(points,t+.005);
    local(x,y,atan2(py-y,px-x),()=>{
      c.scale(Math.abs(size),size);
      paint('M-16 0 Q-12 -5 -8 -4 Q-4 -9 2 -6 Q8 -7 11 -3 L17 0 Q9 3 6 3 Q0 7 -6 3 Q-12 3 -16 0Z',edge);
      paint('M-16 0 Q-10 -6 -7 -4 Q-3 -11 2 -6 Q7 -8 10 -2 L16 0 Q9 0 6 2 Q1 0 -3 2 Q-9 0 -16 0Z',bone);
      paint('M-17 0 Q-7 -13 7 -3 M-5 1 Q8 10 18 0',null,1.6,bone);
    });
  }
}

// Overlapping turns of silk. The lower edge falls into shadow while
// the upper fibres catch the light on the convex face of each cocoon.
function coil(path,width) {
  const p = new Path2D(path);
  paint(p,null,width+2,earth);
  paint(p,null,width,edge);
  c.save();
  c.translate(0,-width*.19);
  paint(p,null,width*.55,bone);
  c.restore();
}

function sac(x,y,rx,ry,angle,pattern) {
  local(x,y,angle, () => {
    c.scale(rx/80,ry/85);
    const hull = 'M-79 9 C-82 -35 -42 -84 -3 -85 C39 -88 78 -48 80 0 C83 48 53 84 1 85 C-46 86 -76 59 -79 9Z';
    paint(hull,earth);
    c.save();
    c.clip(new Path2D(hull));
    oval(-7,-16,82,86,sand);
    oval(-11,-28,77,76,edge);
    oval(-15,-41,61,55,bone);
    paint('M-65 -32 Q-43 -72 -5 -74 Q-44 -60 -65 -12Z M-34 -8 Q-9 2 31 -21 Q12 1 -34 -8Z',edge);
    paint('M-44 13 Q-33 8 -25 18 L-11 13 L-17 23 Q-5 41 12 38 Q-29 54 -44 13Z',sand);
    paint('M-54 -34 Q-28 -78 19 -68 Q-12 -67 -19 -57 L-16 -62 Q-40 -51 -54 -34Z M-44 -5 Q-26 -21 -7 -12 Q-24 -16 -44 -5Z M20 -45 Q42 -41 47 -22 L36 -32 L38 -28Z',edge);
    oval(-36,-30,10,4,edge,0,-.55);
    oval(-22,-37,4,2.4,edge);
    paint('M-61 20 Q-14 68 55 18 Q43 47 10 54 Q-34 61 -61 20Z',sand);
    // Stagger the seam and the turns, keeping the light above the pile.
    local(0,0,[.18,-.21,.48,-.49,-.8,-.19][pattern], () => {
      if (pattern===1 || pattern===3 || pattern===5) c.scale(-1,1);
      paint('M-88 30 Q-14 85 88 17 Q10 107 -88 30Z',earth);
      paint('M-76 51 Q-3 100 79 42 Q9 114 -76 51Z',sand);
      paint('M-78 -29 Q-24 -82 75 -32 Q10 -94 -78 -29Z',sand);
      if (pattern!==3 && pattern!==5) {
        paint('M-60 2 Q-32 19 -9 16 Q-26 20 -29 30 Q-40 24 -58 19Z',earth);
        paint('M-46 12 Q-35 20 -25 19 Q-36 21 -36 26Z',dark);
      }
      coil('M-98 -12 Q-12 -92 92 -22',pattern===1 ? 7 : 3);
      if (pattern===0 || pattern===2 || pattern===4) {
        coil('M-83 -63 Q-22 -8 91 -27',4);
        coil('M-62 -85 C-76 6 -33 51 84 54',14);
        coil('M-51 -88 C-68 1 -16 47 92 44',4);
      } else {
        coil('M-80 -79 C-35 -64 -41 38 75 54',10);
        coil('M-72 -91 C-26 -45 -23 27 81 45',3);
      }
      if (pattern===1 || pattern===4) {
        coil('M57 -92 Q-41 -19 -61 78',7);
        coil('M69 -83 Q-29 -22 -59 87',3);
      } else if (pattern!==5) {
        coil('M-98 -53 C-26 -53 45 -6 94 32',6);
      }
      if (pattern===5) {
        coil('M-94 -54 C16 -69 27 -3 90 -7',6);
        coil('M-86 12 Q-14 -59 87 -35',9);
      }
      coil('M-84 16 Q15 96 94 -3',6);
      coil('M-88 7 Q4 85 92 -16',4);
      coil('M-95 40 C-4 40 61 -6 58 -89',pattern===3 ? 8 : 13);
      coil('M-92 32 C-22 37 59 -16 49 -89',3);
      silk([[-89,39],[-13,39],[62,-3],[57,-88]],4,
        [[.26+.04*pattern,.92],[.67+.025*pattern,-.88]]);
      silk([[-82,10],[-33,56],[39,54],[93,-14]],3,[[.54,-.74]]);
    });
    c.fillStyle=earth;
    c.globalAlpha=.38;
    c.fill(new Path2D('M-90 1 Q-11 110 88 4 L88 96 L-90 96Z'));
    c.restore();
    paint(hull,null,5.8);
  });
}


const ease=x=>{x=Math.max(0,Math.min(x,1));return x*x*(3-2*x)};
const pulse=(i,start,end)=>i<=start||i>=end?0:sin(PI*(i-start)/(end-start))**2;
const seam='M-10 -105 Q-3 -69 12 -52 L-3 -47 Q-12 -32 2 -20 L-11 -9 Q-5 8 11 15 L2 22 Q-6 34 8 47 L-3 52 Q-11 71 4 100';
function shell(){
  sac(0,0,81,86,0,5);
  silk([[-75,28],[-39,63],[53,46],[72,-27]],5,[[.28,.94],[.73,-1]]);
}
function rest(i){
  const a=pulse(i,12,23), b=pulse(i,21,29), k=pulse(i,42,55);
  const stretch=.026*sin(tau*i/32)+.096*a+.065*b-.068*k;
  const sway=-.11*a+.15*b-.095*pulse(i,28,35)+.076*k-.038*pulse(i,54,61);
  return {stretch,sway,open:0,split:0,opacity:1};
}
function hatch(i){
  const push=ease(i/12), open=ease((i-12)/9);
  return {stretch:push*(.21+.047*sin(i*1.72))*(1-open),
    sway:push*.085*sin(1.05*i)*(1-ease((i-11)/4)),
    open,split:.55*ease((i-13)/9)+.45*ease((i-21)/12),
    opacity:1-ease((i-25)/14)};
}
function husk(p){
  const {stretch,sway,open,split,opacity}=p;
  if(opacity<=0)return;
  p.ends=[];
  for(const side of [-1,1]){
    c.save();
    const angle=(.26*open+.48*split)*(1+.08*side);
    c.translate(240+side*(131+side*4)*split,266);
    c.scale(1,1-.28*split);
    c.translate(0,-86);
    c.rotate(side*angle);
    c.transform(1-stretch*.66,0,sway,1+stretch,0,-86*stretch);
    c.translate(-86*sway,0);
    const m=c.getTransform();
    p.ends.push((x,y)=>[(m.a*x+m.c*y+m.e)/2,(m.b*x+m.d*y+m.f)/2]);
    if(open>0) {
      c.clip(new Path2D(seam+' H'+side*150+' V-105Z'));
      shell();
      c.clip(new Path2D('M-80 8 C-80 -42 -37 -86 0 -86 C48 -86 81 -39 81 0 C81 56 48 86 0 86 C-49 86 -80 53 -80 8Z'));
      paint(seam,null,Math.min(31,open*73),dark);
      paint(seam,null,Math.min(20,open*55),edge);
      paint(seam,null,Math.min(10,open*32),ink);
    } else shell();
    c.restore();
    if(!open)break;
  }
}
// Attach the strands to the torn edges in shell coordinates.
function webs(p,i){
  if(i<14 || i>29)return;
  const [left,right]=p.ends;
  for(const [a,b,tear,part,w] of [
    [[-9,-57],[23,-40],18,.38,4],
    [[-13,-28],[20,-51],19,.67,2.4],
    [[-28,-5],[18,10],21,.55,5],
    [[-19,4],[16,38],23,.32,2.7],
    [[-9,43],[22,16],22,.66,3.8],
    [[-19,55],[12,64],24,.52,3.1]]){
    const age=i-tear;
    if(age>=5)continue;
    const A=left(...a),B=right(...b);
    const draw=(d,width)=>{
      paint(d,null,width+1.4,earth);
      paint(d,null,width,bone);
    };
    if(age<0){
      const bend=4+20*(1-ease((i-14)/(tear-14)));
      draw(`M${A} Q${(A[0]+B[0])/2} ${(A[1]+B[1])/2+bend} ${B}`,w*(1-.38*p.open));
    }else{
      const k=(age+1)/6;
      for(const [u,v,f] of [[A,B,part],[B,A,1-part]]){
        const dx=(v[0]-u[0])*f*(1-k)**3;
        const dy=(v[1]-u[1])*f*(1-k)**3;
        const lift=sin(PI*k)*(10+w*2.7);
        draw(`M${u} Q${u[0]+dx*.35} ${u[1]-lift} ${u[0]+dx} ${u[1]+dy-lift*.58}`,w*(1-k));
      }
    }
  }
}
function fibres(p,i){
  for(let j=0;j<14;j++){
    const age=i-18-(j*5%7)*.55;
    if(age<0)continue;
    const side=j%2?1:-1;
    const x=240+side*(13+j*23%29+age*(3.3+j*11%9));
    const y=149+j*13%65-age*(9+j*7%12)+1.04*age*age;
    const s=1-ease((age-7)/9);
    if(x<12||x>468||y>263||s<=0)continue;
    local(x,y,j+age*.34*side,()=>{
      c.scale(s,s);
      paint('M-7 0 Q-1 -8 8 -2 Q2 -2 -1 4Z',j%3?bone:sand,1.8,earth);
    });
  }
}
function render(name,n){
  const sheet=createCanvas(240*n,150),g=sheet.getContext('2d');
  const preview=createCanvas(480,300),p=preview.getContext('2d'),frames=[];
  const lineup=name==='idle' ? createCanvas(480*n,300) : null, lg=lineup&&lineup.getContext('2d');
  for(let i=0;i<n;i++){
    const h=name==='hatch';
    // Preserve the opening pose at release and clear the stage by frame 23.
    const time=i<=12 ? i*20/12 : 20+(i-12)*19/11;
    const pose=h?hatch(time):rest(i);
    c.clearRect(0,0,480,300);
    husk(pose);
    if(h)webs(pose,time);
    p.fillStyle='#1C1F29';p.fillRect(0,0,480,300);
    p.fillStyle=`rgba(0,0,0,${.4*pose.opacity})`;
    p.beginPath();
    for(const side of [-1,1]){
      const x=240+side*(pose.split*(132+side*4)+19*pose.open);
      const r=85-21*pose.open;
      p.moveTo(x+r,268);
      p.ellipse(x,268,r,13,0,0,tau);
      if(!pose.split)break;
    }
    p.fill();
    // Fade the landed shell as a single layer. Debris has its own lifetime.
    g.globalAlpha=p.globalAlpha=pose.opacity;
    g.drawImage(frame,i*240,0,240,150);
    p.drawImage(frame,0,0,480,300);
    g.globalAlpha=p.globalAlpha=1;
    if(h && time>=16){
      c.clearRect(0,0,480,300);
      fibres(pose,time);
      g.drawImage(frame,i*240,0,240,150);
      p.drawImage(frame,0,0,480,300);
    }
    frames.push(preview.toBuffer('image/png'));
    if(lineup){
      const own=c;
      c=cl;
      c.clearRect(0,0,480,300);
      husk(pose);
      c=own;
      lg.globalAlpha=pose.opacity;
      lg.drawImage(large,i*480,0,480,300);
      lg.globalAlpha=1;
      if(!i)fs.writeFileSync(path.join(out,'silkpod.png'),large.toBuffer('image/png'));
    }
  }
  fs.writeFileSync(path.join(art,name+'.png'),sheet.toBuffer('image/png'));
  if(lineup)fs.writeFileSync(path.join(out,name+'_lineup.png'),lineup.toBuffer('image/png'));
  execFileSync('ffmpeg',['-loglevel','error','-y','-f','image2pipe','-framerate','20','-vcodec','png','-i','pipe:0','-filter_complex',filter,'-loop','0',path.join(out,name+'.gif')],{input:Buffer.concat(frames)});
}
render('idle',64);
render('hatch',24);
