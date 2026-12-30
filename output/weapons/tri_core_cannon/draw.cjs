// Tri Core Cannon. Run from the project root; what it writes is in ../parts.cjs.
const {ink, steel, dark, orange, yellow, line, grip, disc, zap, flame, flake, S, B, bar, make} = require('../parts.cjs');

const X = 16, Y = -62, R = 49, THIRD = Math.PI*2/3, FROM = -2.62;
function drum(c) {
 disc(X,Y,62,'#38435a',6);
 [orange,'#6fcdf5',yellow].forEach((colour,i)=>{c.beginPath();c.moveTo(X,Y);c.arc(X,Y,R,FROM+i*THIRD,FROM+(i+1)*THIRD);c.closePath();c.fillStyle=colour;c.fill()});
 for(let i=0;i<3;i++)line(`M${X} ${Y}L${X+R*Math.cos(FROM+i*THIRD)} ${Y+R*Math.sin(FROM+i*THIRD)}`,6);
 c.beginPath();c.arc(X,Y,R,0,7);c.strokeStyle=ink;c.lineWidth=5;c.stroke();
 flame(X,Y-29,.85);flake(X+26,Y+14,1);zap(X-26,Y+15,1,'#fff6c0');disc(X,Y,9,steel,4);
}
function paint(c) {
 grip();S('M-64 -80L-30 -84L-30 -26L-64 -34Z',dark,-70,-40);bar(60,150,-56,44,'#59627a');B(144,-90,172,-22,'#a9563a',6);drum(c);
}
// The middle of the fist and where a shot leaves, in drawing pixels.
make(__dirname, paint, {hold:[-6,15], muzzle:[172,-54], hand:'trigger'});
