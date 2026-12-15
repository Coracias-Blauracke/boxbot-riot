// Run from the repository root with Node, @napi-rs/canvas and ffmpeg.
const {createCanvas, Path2D} = require('@napi-rs/canvas');
const fs = require('node:fs');
const {execFileSync} = require('node:child_process');
const ink='#181614', seam='#463F37', slate='#85827A', sand='#AA9471',
    clay='#70553E', rim='#C3AF8B', ivory='#D8CBAE', amber='#D4A34F';
const W=320, H=160, N=24, floor=147, scale=.3;
const work='.godot/archback';
fs.mkdirSync(work,{recursive:true});
const save=(canvas,file)=>fs.writeFileSync(file,canvas.toBuffer('image/png'));
let c;
function p(d,color,width=0,line=ink){
    const path=new Path2D(d);
    if(color){ c.fillStyle=color; c.fill(path); }
    if(width){ c.strokeStyle=line; c.lineWidth=width; c.stroke(path); }
}
function oval(x,y,w,h,color){
    c.fillStyle=color; c.beginPath(); c.ellipse(x,y,w,h,0,0,Math.PI*2); c.fill();
}
function at(x,y,a,s,draw){
    c.save(); c.translate(x,y); c.rotate(a); c.scale(s,s); draw(); c.restore();
}

// Each half of the spine has five fixed-length links. Solve for the bend
// from horizontal span so the supporting end stays put in world space.
const angles=[.25,1.22,1.47,1.32,.43];
const span=b=>angles.reduce((x,a)=>x+23*Math.cos(a*b),0);
const long=span(.115), short=span(1), stride=2*(long-short);
function spine(t){
    const fold=1-Math.abs(2*t-1);
    const half=long-fold*stride/2;
    let lo=.115,hi=1;
    for(let i=0;i<32;i++){
        const mid=(lo+hi)/2;
        if(span(mid)>half) lo=mid; else hi=mid;
    }
    const turns=angles.map(a=>-a*lo);
    turns.push(...turns.slice().reverse().map(a=>-a));
    let x=169-half,y=floor-21;
    const points=[{x,y,a:0}];
    turns.forEach((angle,i)=>{
        x+=23*Math.cos(angle); y+=23*Math.sin(angle);
        points.push({x,y,a:(angle+(turns[i+1]??-angle))/2});
    });
    return points;
}

function ring(){
    p('M-16 0 Q-16 -23 -2 -23 Q12 -24 15 -7 L12 10 Q7 22 -6 20 Q-16 16 -16 0Z',clay,3.8);
    p('M-13 6 Q-9 16 6 13 L0 18 Q-12 20 -13 6',seam);
    p('M-16 2 Q-19 -14 -10 -21 Q-1 -29 13 -21 L10 -17 Q18 -9 14 2 L17 5 Q6 5 -2 14 L-10 11Z',sand,3);
    p('M-15 -4 Q-16 -25 9 -21 Q3 -12 7 -8 Q-6 -9 -15 -4',slate);
    p('M-13 -12 Q-9 -23 4 -21 L-6 -18Z',rim);
    p('M10 -16 Q18 -4 5 0 L-4 9 Q14 1 14 3 L12 -1 Q16 -9 10 -16',clay);
    p('M-14 -1 Q-5 -7 5 -6 L-5 -3Z',rim);
    p('M-10 3 Q-7 -1 0 0 L-4 6 Q-8 7 -10 3',seam,1.6);
    p('M-7 2 L-3 1 L-6 4Z',rim);
}
function tail(){
    p('M-14 -17 Q0 -22 15 -13 Q23 -9 30 -13 Q28 -5 22 -2 L27 1 Q23 19 6 20 L-11 20Z',clay,4);
    p('M-7 11 Q14 14 24 2 Q17 17 2 17Z',seam);
    p('M-8 -17 Q6 -21 16 -12 L27 -11 Q20 -1 9 2 L-3 11Z',sand,2.5);
    p('M-7 -15 Q4 -20 16 -10 L22 -10 Q13 -4 -1 -4Z',slate);
    p('M0 -16 Q6 -17 14 -11 L5 -13Z',rim);
}
function head(gape){
    // Lower lip hinges behind the cheek.
    at(0,12,-gape,1,()=>{
        p('M7 -6 Q-6 2 -16 4 L-24 0 L-23 6 L-34 7 Q-27 15 -8 14 L7 10Z',clay,3.6);
        p('M-31 8 L-21 7 L-22 3 L-16 6 L-6 4 Q-13 12 -26 11Z',ivory);
    });
    p('M-17 -13 Q-33 -12 -36 2 L-30 12 L-28 4 L-19 10 L-19 3 L-12 6 L-8 -9Z',ivory,3);
    p('M-33 0 Q-29 -11 -19 -10 L-20 -5Z',sand);
    p('M-25 -5 Q-24 -25 -3 -28 Q21 -30 25 -8 L29 6 L22 8 Q19 20 7 24 L-3 15 L-5 8 L-18 4Z',clay,4);
    p('M-23 -9 L15 -18 Q13 3 -6 4 L-19 2Z',ink);
    p('M-20 -6 L3 -11 Q-2 2 -14 0Z',amber);
    oval(-12,-5,2.5,4.6,ink); oval(-16,-5,1.4,1.2,ivory);
    oval(4,-3,2.8,2.8,amber); oval(1,1,1.4,1.4,amber);
    p('M-28 -6 Q-24 -29 0 -31 L17 -34 L13 -27 Q22 -24 25 -14 L13 -16 Q3 -13 -3 -9 L-16 -8 L-24 -3Z',slate,3.8);
    p('M-26 -7 Q-18 -20 -6 -20 L-10 -16 Q0 -15 12 -21 L-4 -11 L-18 -10 L-24 -6Z',sand);
    p('M-21 -18 Q-12 -30 7 -29 L-8 -25Z',rim);
    p('M-9 7 Q8 6 15 -10 L24 -5 L21 1 L25 4 L12 10 L7 20 L2 10Z',sand,2.8);
    p('M-3 7 L13 1 L19 -6 L17 2 L10 7 L7 15 L4 8Z',clay);
    p('M2 5 L14 -7 L11 0Z',rim);
}
function render(i){
    const frame=createCanvas(W*4,H*4);
    c=frame.getContext('2d'); c.scale(4,4); c.lineJoin=c.lineCap='round';
    const t=i/N, pts=spine(t), swing=Math.sin(t*Math.PI*2);
    const front=pts[0], rear=pts[10];
    const lift=4*Math.max(0,-swing);
    rear.y-=4*Math.max(0,swing);
    front.y-=lift;
    const line=pts.map(({x,y},j)=>(j?'L':'M')+x+' '+y).join(' ');
    p(line,null,39); p(line,null,33,seam);
    at(rear.x,rear.y,0,1,tail);
    for(let j=9;j>=1;j--){
        const {x,y,a}=pts[j];
        at(x,y,a,[0,1,.96,.91,.9,.91,.9,.88,.84,.83][j],ring);
    }
    at(front.x-11,front.y-7,0,1,()=>head(.055+.14*Math.max(0,swing)));
    return frame;
}
const frames=Array.from({length:N},(_,i)=>render(i));
save(frames[N/2],__dirname+'/archback.png');
const sheet=createCanvas(W*N,H);
const ctx=sheet.getContext('2d');
ctx.imageSmoothingQuality='high';
frames.forEach((frame,i)=>ctx.drawImage(frame,i*W,0,W,H));
save(sheet,'art/enemies/archback/crawl.png');
console.log('Cycle',stride*scale);

function preview(i,mirror){
    const pic=createCanvas(768,416);
    c=pic.getContext('2d');
    c.fillStyle='#413E50'; c.fillRect(0,0,768,416);
    c.translate(384,208); c.scale(mirror?-2.4:2.4,2.4);
    oval(0,67.2,W*.42,W*.42*.22,'#0000004d');
    // Ground dashes scroll by one stride per loop.
    c.fillStyle='#85827A';
    for(let k=-4;k<=4;k++) c.fillRect((k/3+i/N)*stride-2,76,4,1.5);
    c.drawImage(frames[i],-W/2,-H/2,W,H);
    return pic;
}
function gif(name,count){
    execFileSync('ffmpeg',['-y','-loglevel','error','-framerate','20','-i',work+'/'+name+'%02d.png',
        '-frames:v',String(count),'-filter_complex','split[a][b];[a]palettegen[p];[b][p]paletteuse=dither=none',
        '-loop','0',__dirname+'/'+name+'.gif']);
}
function previews(){
    const check=createCanvas(960,12*130);
    const test=check.getContext('2d');
    for(let i=0;i<N;i++){
        const num=String(i).padStart(2,'0')+'.png';
        save(preview(i,false),work+'/crawl'+num);
        for(let side=0;side<2;side++) test.drawImage(preview(i,side===1),i%4*240,Math.floor(i/4)*130+side*780,240,130);
    }
    save(check,work+'/check.png');
    gif('crawl',N);
}
previews();

