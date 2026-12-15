// Run from the project root using the toolchain in docs/ENEMY_ART_GUIDE.md.
// Each piece is written as its own file; the order only sets the preview layout.
const {createCanvas,Path2D,loadImage}=require('@napi-rs/canvas'),sharp=require('sharp'),fs=require('fs');
const {shell_sand:s,shell_earth:e,outline:k,joints:j,shell_edge:r,bone:b,eye:a,shell_light_sand:l,shell_ochre:o,shell_clay:t,shell_wet_earth:d}=require('../palettes/loess.cjs');
const dir='art/enemies/burstback/fragments',out='output/enemies/burstback';
fs.mkdirSync(dir,{recursive:true});
let c;
function p(x,f,w=6,h=k){let z=new Path2D(x);if(f){c.fillStyle=f;c.fill(z)}if(w){c.lineWidth=w;c.strokeStyle=h;c.stroke(z)}}
function q(x,y,u,v,f,w=0,h=k,R=0){c.beginPath();c.ellipse(x,y,u,v,R,0,Math.PI*2);c.fillStyle=f;c.fill();if(w){c.lineWidth=w;c.strokeStyle=h;c.stroke()}}
const pieces={
vent(){
p('M13 68 Q45 63 48 32 L92 45 Q75 74 111 99 L77 94 68 111 54 92 33 97 38 78Z',e);
p('M26 68 Q51 62 52 38 L82 48 Q74 67 91 89 L74 84 64 95 56 78 44 83 46 71Z',s,0);
p('M41 66 Q56 61 57 42 L71 49 57 68Z',r,0);
q(71,37,33,19,r,6,k,.32);q(71,37,21,10,d,3,e,.32);q(73,40,16,6,k,0,k,.32);
p('M45 29 Q54 15 79 25 Q55 23 51 35Z',b,0)
},
leg(){
p('M17 51 L24 23 33 31 45 15 48 31 Q75 20 97 48 L80 78 Q53 51 17 51Z',e);
p('M28 45 L37 36 42 39 Q68 27 89 47 L75 52 Q57 40 28 45Z',s,0);
p('M79 51 Q110 57 93 98 L77 114 75 97 57 105 67 78Z',e);
p('M77 68 L94 65 Q92 85 81 98 L78 85 68 91Z',s,0);
q(82,55,23,22,s,6);q(77,49,13,10,r);q(74,47,7,5,b)
},
antenna(){
p('M93 100 Q87 48 45 42',null,17);p('M93 100 Q87 48 45 42',null,7,s);
p('M14 48 Q25 8 63 35 Q57 60 14 48Z',s);
p('M22 44 Q36 20 57 37 Q36 32 22 44Z',b,0);
p('M71 106 L81 89 99 84 111 95 99 96 95 111 86 103Z',e,5);
q(90,89,13,8,r,4,k,-.25)
},
vein(){
p('M11 68 Q31 47 29 20 L53 30 65 15 75 36 105 31 97 54 115 68 Q86 76 74 109 L59 96 35 108 41 82Z',t);
p('M19 66 L36 40 56 50 72 38 97 40 91 55 106 66 66 78 48 74Z',o,0);
q(79,56,11,11,l,3,t);q(76,53,5,4,b);
p('M36 107 Q65 64 36 33 Q58 43 62 56 Q68 45 89 41 Q66 52 66 83 L78 96 74 109 59 96Z',r,4,d);
p('M48 93 L59 65 60 83Z',b,0)
},
fang(){
p('M26 48 L20 33 39 34 49 15 62 24 83 16 81 35 103 41 83 63 47 65Z',e);
p('M34 45 L51 34 63 37 74 29 72 43Z',s,0);
p('M30 50 Q55 29 89 43 Q111 94 26 113 Q62 79 30 50Z',s);
p('M39 52 Q59 37 81 46 Q92 81 43 102 Q66 73 39 52Z',r,0);
p('M46 51 Q64 43 74 50 Q81 66 63 82 Q69 60 46 51Z',b,0)
},
eye_plate(){
p('M20 88 Q1 35 56 20 L90 13 83 32 113 40 96 54 110 79 86 80 82 109 62 98 37 110Z',e);
p('M19 74 Q17 31 66 24 L78 22 72 37 98 42 81 52 42 90Z',r,0);
q(56,64,39,39,d,4,e);q(55,64,33,34,k);q(54,63,26,27,a);q(48,58,20,21,k);q(59,50,8,8,b)
},
collar(){
p('M12 80 Q15 27 66 18 Q106 15 116 66 L96 55 94 79 79 72 Q49 73 43 111 L32 93 15 100 24 80Z',e);
p('M17 74 Q35 5 92 33 L105 53 89 45 87 65 Q46 54 34 87Z',s,0);
p('M20 69 Q42 13 85 34 Q50 34 34 76Z',r,0);
p('M33 53 Q51 26 75 33 Q54 36 46 49Z',b,0);
p('M59 67 L70 47 69 60 83 57 73 69Z',d,0)
},
bladder(){
p('M14 65 Q22 22 72 14 L65 35 95 25 89 48 114 53 95 72 Q94 110 59 111 Q18 106 14 65Z',t);
p('M18 64 Q31 25 65 21 L58 42 88 34 82 50 60 69Z',l,0);
p('M18 64 Q42 44 65 57 Q87 66 103 55 L88 74 Q70 105 37 88Z',o,4,d);
p('M21 65 Q41 49 67 60 Q82 68 98 60 Q81 75 57 66 Q40 59 21 70Z',l,0);
q(52,82,15,15,l,3,t);q(48,77,6,5,b);q(79,79,6,6,l);
p('M24 52 Q34 32 54 30 L38 46Z',b,0)
},
foot(){
p('M49 73 Q42 54 59 19 L69 33 82 15 86 35 108 26 96 67 75 88Z',e);
p('M54 62 L61 34 71 44 80 31 83 49 94 42 81 72Z',s,0);
q(69,68,25,20,e,5);q(65,62,15,10,s);
p('M17 108 Q24 75 53 63 Q84 63 83 93 L59 103Z',s);
p('M23 102 Q41 66 58 69 Q76 71 76 89 L51 89Z',r,0);
p('M36 88 Q47 68 66 76 L51 81Z',b,0)
},
hide(){
p('M13 58 L28 57 25 32 43 44 53 17 Q55 51 78 51 L105 42 98 63 115 73 91 79 99 103 74 91 65 112 Q61 77 35 78 L17 90 24 71Z',e);
p('M20 59 L36 62 32 44 46 55 52 34 Q62 61 87 54 L99 49 89 66 103 71 82 73 92 94 73 83 67 97 Q54 66 33 73Z',s,0);
p('M38 52 Q60 73 91 57 L81 69 Q57 76 38 52Z',r,0);
p('M58 67 L80 65 71 70Z',b,0)
}};
async function main(){
 const size=128;
 const cv=createCanvas(900,408),g=cv.getContext('2d');
 g.fillStyle='#1C1F29';g.fillRect(0,0,900,408);
 let i=0;
 for(const [name,fn] of Object.entries(pieces)){
  const raw=createCanvas(512,512);
  c=raw.getContext('2d');c.scale(4,4);c.lineJoin=c.lineCap='round';fn();
  const input=await sharp(raw.toBuffer('image/png')).resize(size).png().toBuffer();
  fs.writeFileSync(dir+'/'+name+'.png',input);
  const im=await loadImage(input),x=i%5*180+90,y=Math.floor(i/5)*192+12;
  g.drawImage(im,x-64,y,128,128);
  g.fillStyle=b;g.textAlign='center';g.font='16px Consolas';g.fillText(name,x,y+152);
  i++;
 }
 fs.writeFileSync(out+'/fragments_preview.png',cv.toBuffer('image/png'));
}
main().catch(error=>{console.error(error);process.exitCode=1});
