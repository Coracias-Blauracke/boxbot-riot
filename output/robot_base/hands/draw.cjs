// The base robot's two other hands, beside the fist it is drawn with: a finger
// along the barrel and an open palm. Run from the project root:
//
//   node output/robot_base/hands/draw.cjs
//
// It writes art/robots/base/hand_trigger.png and hand_support.png, 32 x 24
// world units each. THE MIDDLE OF THE CANVAS IS WHERE THE GRIP GOES, so the
// empty border is part of the picture and is not trimmed.
const fs=require('node:fs'),path=require('node:path');
const {createCanvas,Path2D}=require('@napi-rs/canvas');
const PX=6;
const ink='#16181e',white='#e6e9f2',shadow='#a4abba',steel='#656c7c';
let g;
function shape(d,color,width=.85){const p=new Path2D(d);g.fillStyle=color;g.fill(p);if(width){g.strokeStyle=ink;g.lineWidth=width;g.lineJoin='round';g.stroke(p)}}
function finger(x,y,w,h,r){g.beginPath();g.roundRect(x,y,w,h,r);g.fillStyle=white;g.fill();g.lineWidth=.85;g.strokeStyle=ink;g.stroke()}

function trigger(){
 g.translate(0,-1);g.scale(1,1.08);
 shape('M-8 -2L-5 -6L1 -6L5 -3L4 5L1 7L-6 6L-8 3Z',shadow);
 shape('M-7 -2L-4 -5L1 -5L3 -3L2 4L-5 4L-7 2Z',white,0);
 finger(1,-2,5.6,3.7,1.25);finger(.6,1.5,5.2,3.6,1.25);finger(.4,-5.7,9,3.8,1.35);
 shape('M-8 0L-5 2L-5 5L-8 3Z',steel,.55);
}
function support(){
 g.translate(0,-11.45);
 shape('M-12 9L-8 8L-4 14L-9 17L-12 15Z',steel);
 shape('M-10 10L-7 7L4 7L10 6L12 7L11 10L5 12L1 15L-6 15Z',shadow);
 shape('M-9 10L-6 7L3 7L12 6L13 7L12 9L3 10L0 13L-6 13Z',white,.8);
 shape('M-10 10L-8 7L-4 5L-1 5L0 7L-3 9L-5 11Z',white,.8);
 shape('M4 10L10 9',steel,.6);
}
for(const [name,draw] of [['trigger',trigger],['support',support]]){
 const canvas=createCanvas(32*PX,24*PX);
 g=canvas.getContext('2d');g.scale(PX,PX);g.translate(16,12);
 draw();
 fs.writeFileSync(path.resolve(`art/robots/base/hand_${name}.png`),canvas.toBuffer('image/png'));
}
