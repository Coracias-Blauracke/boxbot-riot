// Broodweaver. node output/enemies/broodweaver/draw.cjs [preview_directory]
// Suggested frame: 129 x 124.5 world units, floor at y = 117, 144 units per loop at a suggested speed of 90.
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const filter = require('../gif_filter.cjs');
const { outline: ink, joints, shell_earth: earth, shell_wet_earth: dark,
  shell_sand: sand, shell_edge: edge, bone, eye } = require('../palettes/loess.cjs');
const { PI, sin, cos, hypot, atan2, acos } = Math;
const W = 344, H = 332, N = 32, tau = PI * 2;
const out = process.argv[2] ? path.resolve(process.argv[2]) : __dirname;
const art = process.argv[2] ? out : path.resolve(__dirname, '../../../art/enemies/broodweaver');
// Draw in a 640 x 664 coordinate system, supersampled for the sheet.
const frame = createCanvas(W * 3, H * 3);
const c = frame.getContext('2d');
c.scale(1.5, 1.5);
const lift = H*2-480;
c.translate(0,lift);
c.lineCap = c.lineJoin = 'round';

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

// Four compact pairs frame the cheek. All eight feet have their own
// tracks. Solve the knee between the shoulder and the moving ankle.
const legs = [
  // shoulder, toe, femur, tibia, phase
  [271,347,215,119,137, 0],
  [345,350,296,103,127, 9],
  [415,350,465,106,124, 2],
  [482,339,574,122,139,11]
];

const farLegs = [
  [332,350,256,120,136,0],
  [410,350,350,102,115,9],
  [354,350,411,104,121,2],
  [431,351,516,132,142,11]
];

// The shadow edge belongs to the stationary plate, not the turning thigh.
const hipShadow = 'M-37 -15 Q-16 36 33 -3 Q16 35 -4 30 Q-32 26 -37 -15Z';
const thighMask = new Path2D('M-240 -240 H240 V240 H-240Z ' + hipShadow);

function leg(index, far, frameIndex, rise, pull) {
  const [hip, base, foot, a, b, delay] = far ? farLegs[index] : legs[index];
  const x = hip + pull;
  const side = index < 2 ? -1 : 1;
  const phase = (16*frameIndex/N + delay + (far ? 8 : 0)) % 16;
  const swing = Math.max(0, phase - 10.5) / 5.5;
  const travel = phase <= 10.5 ? phase / 10.5 - .5 : .5*cos(PI*swing**1.45);
  const y = base + rise;
  const ax = foot + (far ? 25 : [29,32,32,42][index])*travel;
  const ay = 402 - (far ? 7 : 0) - [32,19,25,30][index]*sin(PI*swing)**1.5;
  const d = hypot(ax-x, ay-y);
  if (d <= Math.abs(b-a) || d >= a+b) throw new Error('Unreachable ankle at frame ' + frameIndex);
  const theta = atan2(ay-y, ax-x) - side*acos((a*a+d*d-b*b)/(2*a*d));
  const kx = x+a*cos(theta), ky = y+a*sin(theta);
  const shade = far ? joints : dark, mid = far ? dark : earth;
  const light = far ? earth : sand;
  c.save();
  if (!far) {
    c.translate(x,y);
    c.clip(thighMask,'evenodd');
    c.translate(-x,-y);
  }
  local(x, y, theta, () => {
    c.scale(a/130, side*(far ? .81 : 1));
    if (!far) {
      // Leave the hip end open so the thigh flows into the coxa.
      paint('M-10 -8 Q11 -24 40 -14 Q70 -8 132 -10 L132 8 C89 4 57 8 26 15 Q-2 24 -10 -8Z',dark);
      paint('M15 -17 Q23 -19 40 -14 Q70 -8 132 -10 L132 8 C89 4 57 8 26 15 Q15 18 6 16',null,7);
      paint('M-10 -19 Q1 -15 15 -14 Q26 -12 40 -10 L111 -7 Q60 -4 30 5 C7 11 4 20 -10 19 Q-23 0 -10 -19Z',earth);
      paint('M-6 -7 Q11 -16 43 -8 Q21 -9 14 -3 Q6 2 -6 -7Z M51 -6 L91 -6 L58 -3Z',sand);
      return;
    }
    paint('M-10 -12 C18 -31 42 -6 76 -9 Q110 -15 134 -10 L132 8 C89 4 54 11 22 17 Q-9 22 -10 -12Z', shade, 8);
    paint('M-5 -9 Q8 -21 38 -10 Q54 -4 117 -8 Q71 -4 37 5 Q6 14 -5 -9Z', mid);
    paint('M2 -10 Q11 -17 36 -9 L22 -8 L31 -4 Q12 1 2 -10Z M52 -3 L104 -7 L63 0Z', light);
  });
  c.restore();
  local(kx, ky, atan2(ay-ky,ax-kx), () => {
    c.scale(b/160, side*(far ? .8 : 1));
    const shin = 'M-12 0 C-11 -15 12 -18 38 -15 L59 -26 L54 -14 Q91 -11 109 -6 L120 -12 L117 -4 L162 -4 L162 6 Q104 1 65 8 Q27 17 6 13 Q-10 12 -12 0Z';
    paint(shin, shade, 7);
    paint('M-8 0 Q-3 -18 49 -11 L55 -19 L51 -10 Q98 -6 143 1 Q66 -4 37 6 Q2 17 -8 0Z', mid);
    paint('M-6 0 Q-4 -14 37 -11 L28 -6 L79 -6 Q31 -4 11 5 Q0 8 -6 0Z', light);
    if (!far) paint('M-4 -1 Q2 -10 23 -10 Q8 -6 4 1Z M58 -3 L94 -4 L68 -1Z', edge);
    paint('M0 13 Q11 9 23 10 Q11 13 8 18Z', ink);
  });
  local(ax, ay, side*.52*sin(PI*swing), () => {
    c.scale(side, 1);
    paint('M-8 0 Q-1 -13 8 -3 Q7 19 18 38 Q-7 26 -8 0Z', mid, 6);
    paint('M-3 -2 L5 -4 Q3 19 13 32 Q-1 17 -3 -2Z', far ? sand : edge);
  });
}

// The lower rim stays still. The lid closes along its curve, clipping
// the iris and its reflection together rather than flattening the eyeball.
function sleepyEye(x,y,side,scale,blink) {
  local(x,y,0,()=>{
    c.scale(side*scale,1);
    const socket='M-24 0 C-24 -30 22 -33 29 -1 C27 24 -13 32 -24 0Z';
    paint(socket,dark,5);
    c.save();
    c.clip(new Path2D(socket));
    paint('M-28 0 Q0 -24 34 -3 L31 28 L-29 26Z',ink);
    const gaze = side<0 ? 5 : -8;
    oval(side<0 ? 2 : -3,1,20,18,eye);
    oval(gaze,7,9,13,ink);
    oval(gaze-3*side,side<0 ? 8 : 5,3.8,3.8,bone);
    const rim=`M-25 ${-6+6*blink} C-7 ${-5+34*blink} 12 ${6+22*blink} 31 ${5-6*blink}`;
    paint(rim+' L33 -32 L-30 -32Z',earth);
    paint(rim,null,5,ink);
    local(0,5*blink,0,()=>{
      paint('M-21 -10 Q-3 -31 24 -3 Q3 -11 -21 -10Z',sand);
      paint('M-14 -14 Q-4 -21 9 -13 Q-1 -16 -14 -14Z',edge);
    });
    c.restore();
    paint(socket,null,4);
  });
}

function face(t) {
  local(146,359+3*sin(2*t-.7),-.13+.045*sin(2*t-.4),()=>{
    c.scale(1.09,1.05);
    const blink=Math.max(0,cos(t-2.36))**28;
    // Low folds along the crown share one outline with the temple.
    const head='M-70 -1 Q-70 -23 -60 -35 Q-61 -49 -46 -50 Q-43 -66 -28 -62 C-24 -75 -9 -78 -1 -68 Q15 -78 24 -63 Q39 -65 44 -52 Q63 -46 71 -20 L62 -21 Q74 6 50 31 L57 35 Q30 53 -10 46 Q-68 44 -70 -1Z';
    paint(head,dark,9);
    paint('M-66 1 Q-65 -23 -56 -33 Q-57 -46 -44 -46 Q-41 -60 -27 -58 Q-17 -75 -3 -64 Q13 -72 22 -59 Q37 -60 41 -48 Q55 -43 63 -25 L43 -31 Q59 -14 53 3 Q46 35 -6 38 Q-59 35 -66 1Z',earth);
    // The folds sweep down the dome and flatten just above the brow.
    paint('M-55 -32 Q-54 -46 -44 -46 Q-49 -38 -55 -32Z',sand);
    paint('M-46 -31 C-44 -42 -46 -58 -29 -59 C-37 -54 -34 -39 -43 -31 Q-47 -27 -46 -31Z',sand);
    paint('M-30 -57 C-33 -48 -30 -38 -42 -30 C-33 -41 -37 -50 -30 -57Z',dark);
    paint('M-29 -36 C-23 -46 -33 -66 -15 -70 Q-7 -71 -4 -64 C-20 -68 -12 -44 -25 -35 Q-32 -30 -29 -36Z',sand);
    paint('M-25 -30 C-8 -41 -17 -62 -4 -63 C-11 -54 -6 -37 -25 -30Z',dark);
    paint('M-4 -41 C2 -48 -4 -64 10 -66 Q16 -66 20 -60 C7 -66 12 -46 0 -40 Q-6 -36 -4 -41Z',sand);
    paint('M1 -36 C13 -43 9 -58 19 -59 Q15 -39 1 -36Z',dark);
    paint('M19 -37 C27 -44 21 -58 33 -57 Q37 -56 40 -51 C30 -56 33 -40 19 -37Z',sand);
    paint('M-42 -44 Q-41 -56 -33 -57 Q-38 -53 -42 -44Z M-24 -53 Q-24 -68 -12 -68 Q-20 -66 -24 -53Z M3 -55 Q4 -64 12 -64 Q7 -63 3 -55Z',edge);
    paint('M-11 -24 Q16 -43 42 -20 Q24 -29 14 -25 Q36 -25 44 -7 Q22 -24 -11 -17Z',sand);
    // Two separate sockets leave a broad, softly shaded bridge.
    paint('M-38 -21 Q-24 -34 -8 -20 Q-17 -8 -12 7 Q-9 22 8 28 Q-11 38 -39 26 Q-28 1 -38 -21Z',earth);
    sleepyEye(-46,1,-1,.61,blink);
    sleepyEye(10,1,1,1,blink);
    paint('M-58 17 Q-49 27 -34 22 Q-48 38 -58 17Z',sand);
    paint('M-9 24 Q27 34 47 -5 Q49 12 33 23 L42 21 Q20 42 -9 33Z',sand,3.5,dark);
    paint('M3 29 Q21 30 35 17 Q26 31 3 29Z',edge);
    // Each chelicera has a rounded base and a separate inward hook.
    for (const side of [-1,1]) {
      local(-25+side*22, 38, side*.09*sin(2*t+.6), () => {
        c.scale(side*(side < 0 ? .84 : 1), .75);
        paint('M-11 0 Q32 -3 13 32 Q6 42 -10 50 Q1 30 -11 15Z', earth, 7);
        paint('M-5 10 L13 9 Q17 22 -4 42 Q3 26 -5 10Z', bone);
        paint('M-18 6 Q-25 -14 -5 -18 Q16 -23 23 1 Q25 15 13 19 Q7 5 -18 6Z', earth, 6);
        paint('M-15 2 Q-19 -13 -3 -14 Q11 -16 16 1 Q4 -7 -15 2Z', sand);
        paint('M-13 -4 Q-10 -14 1 -11Z', edge);
      });
    }
  });
}

// Use the same curve to locate knots and loose fibres in every pose.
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

// A case and its silk share the same rigid transform. Attachment coordinates
// refer to the unposed drawing, so each tip stays on one patch of the shell.
function pose(x,y,rx,ry,angle,index,dx,dy,turn) {
  function pin(px,py) {
    return [x+dx+(px-x)*cos(turn)-(py-y)*sin(turn),
            y+dy+(px-x)*sin(turn)+(py-y)*cos(turn)];
  }
  pin.draw = () => sac(x+dx,y+dy,rx,ry,angle+turn,index);
  pin.center = [x+dx,y+dy];
  return pin;
}

// Pivot the bottom row around fixed contact points on the abdomen.
function seated(x,y,rx,ry,angle,index,turn) {
  const height = ry-6;
  return pose(x,y,rx,ry,angle,index,height*sin(turn),height*(1-cos(turn)),turn);
}

// Run loose silk behind the cluster. Only the spans in open air are visible.
function thread(a,b,sag,width) {
  const x = (a[0]+b[0])/2, y = (a[1]+b[1])/2+sag*2;
  const path = `M${a} Q${x} ${y} ${b}`;
  paint(path,null,width+3,ink);
  paint(path,null,width,edge);
}

function clutch(t) {
  const beat=2*t;
  const top=pose(349,-54,92,98,.12,0,
    30*sin(t-.87)+6*sin(beat-1.6),10+13*sin(beat-2.35),.14*sin(t-1));
  const fore=pose(235,61,115,110,.31,1,
    10*sin(t-.6)-6*cos(t),9*sin(beat-.8)-4*sin(t),-.07*sin(beat-.7));
  const aft=pose(431,65,113,111,-.29,2,
    10*sin(t-.6)+7*cos(t-.4),10*sin(beat-1.2)+4*sin(t),.08*sin(beat-1));
  const tail=seated(500,228,91,112,-.21,3,.064*sin(beat-.8));
  const chin=seated(160,227,90,111,.19,4,.063*sin(t-.35));
  const mid=seated(326,213,109,122,.16,5,.099*sin(t+.4)+.023*sin(beat));

  c.beginPath();
  for (const p of [top,aft,tail,mid,chin,fore]) c.lineTo(...p.center);
  c.fillStyle=dark;
  c.fill();
  thread(fore(153,-2),top(319,-125),7,3);
  thread(fore(149,22),top(301,-117),10,2);
  thread(top(406,-112),aft(491,-12),9,3);
  thread(top(414,-92),aft(504,3),11,2);
  thread(chin(81,182),fore(135,45),4,3);
  thread(tail(576,190),aft(530,36),-3,3);
  top.draw();
  tail.draw();
  chin.draw();
  fore.draw();
  aft.draw();
  const crown=[top(302,-119),top(380,-106),aft(391,35),aft(482,82)];
  silk(crown,8,[[.27,.81],[.52,1.22],[.79,-.9]]);
  const front=[chin(99,266),chin(142,140),fore(275,137),fore(297,-2)];
  const rear=[tail(540,237),tail(440,203),aft(413,155),along(crown,.52)];
  silk(front,8,[[.26,1],[.57,-1.2],[.86,.8]]);
  silk(rear,8,[[.22,.81],[.53,-1.13],[.93,1]]);
  const bridge=[along(front,.69),fore(309,49),aft(357,66),along(rear,.81)];
  silk(bridge,6,[[.2,-1],[.77,.91]]);
  silk([along(front,.59),fore(301,86),aft(344,91),along(rear,.67)],3,[[.56,.84]]);
  mid.draw();
  silk([along(front,.52),mid(248,210),mid(359,241),mid(402,282)],8,
    [[.19,.86],[.48,-1.13],[.95,.87]]);
  silk([along(rear,.25),tail(465,226),tail(524,288),tail(574,246)],6,
    [[.31,-.92],[.65,.85]]);
}

function draw(i) {
  const t = tau*i/N;
  // Sink into the planted legs, then wrench the body forward in a short push.
  const push = ((1+cos(2*t-.5))/2)**3;
  const rise = 6 - 19*push + 2*sin(t);
  const pull = 8*sin(2*t-.2) - 3*sin(4*t-.4);
  c.clearRect(0,-lift,W*2,H*2);
  for (let j=0;j<4;j++) leg(j,true,i,rise+18,pull);
  local(pull,rise,0, () => {
    c.translate(0,18);
    paint('M119 331 Q156 260 301 263 L539 267 C571 372 477 412 364 396 Q205 404 119 331Z',dark,9);
    // Each belly plate supports one leg, sharing its colour at the joint.
    for (const [x,y] of legs) {
      local(x,y,0,()=>{
        paint('M-42 -38 Q-42 32 0 34 Q40 31 39 -38Z',earth,7);
        paint(hipShadow,dark);
      });
    }
    c.translate(0,-11);
    clutch(t);
  });
  local(pull+3*sin(2*t-.5),rise+3*cos(2*t),0, () => face(t));
  // The inner legs pass in front of the outer pair on recovery.
  for (const j of [0,3,1,2]) leg(j,false,i,rise+18,pull);
}

fs.mkdirSync(out, { recursive: true });
fs.mkdirSync(art, { recursive: true });
const sheet = createCanvas(W*N, H);
const preview = createCanvas(W*2, H*2);
const p = preview.getContext('2d');
p.scale(2, 2);
const frames = [];
for (let i=0; i<N; i++) {
  draw(i);
  if (!i) fs.writeFileSync(path.join(out, 'broodweaver.png'), frame.toBuffer('image/png'));
  sheet.getContext('2d').drawImage(frame, i*W, 0, W, H);
  p.fillStyle = '#1C1F29';
  p.fillRect(0, 0, W, H);
  p.fillStyle = 'rgba(0,0,0,.4)';
  p.beginPath();
  p.ellipse(172, 219+lift/2, 143, 15, 0, 0, tau);
  p.fill();
  p.drawImage(frame, 0, 0, W, H);
  frames.push(preview.toBuffer('image/png'));
}
fs.writeFileSync(path.join(art, 'walk.png'), sheet.toBuffer('image/png'));
execFileSync('ffmpeg', ['-loglevel','error','-y','-f','image2pipe','-framerate','20',
  '-vcodec','png','-i','pipe:0','-filter_complex',filter,'-loop','0',path.join(out,'walk.gif')],
  { input: Buffer.concat(frames) });
