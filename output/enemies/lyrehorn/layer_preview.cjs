// Reference compositor. Read only the exported sheets and placement data.
const fs = require('node:fs');
const path = require('node:path');
const {execFileSync} = require('node:child_process');
const {createCanvas,loadImage} = require('@napi-rs/canvas');
const filter = require('../gif_filter.cjs');
// The game's orb: horn_orb.tres's tint, and the rim Projectile darkens it to.
const orb = '#e0291f', rim = '#65120e';

module.exports = async function preview(art) {
    const data = JSON.parse(fs.readFileSync(path.join(art,'layers.json'),'utf8'));
    const sheets = data.sheets;
    for(const s of Object.values(sheets)) {
        s.image = await loadImage(path.join(art,s.file));
        if(s.image.width!==s.width*s.frames || s.image.height!==s.height) throw Error(s.file);
    }
    function layer(g,s,index,origin) {
        g.save();
        g.translate(origin.x,origin.y);
        g.rotate(origin.angle||0);
        g.drawImage(s.image,index*s.width,0,s.width,s.height,0,0,s.width,s.height);
        g.restore();
    }
    function render(name,count,showAttack) {
        const frames=[];
        let release;
        for(let i=0;i<count;i++) {
            const w=i%sheets.body_walk.frames, a=i-8;
            const active=showAttack && a>=0 && a<sheets.head_attack.frames;
            const cv=createCanvas(736,488),g=cv.getContext('2d');
            g.fillStyle='#1C1F29';
            g.fillRect(0,0,736,488);
            g.translate(232,64);
            g.scale(1.55,1.55);
            g.translate(-36,-32);
            g.fillStyle='#0000004d';
            g.beginPath();
            g.ellipse(data.shadow.x,data.shadow.y,data.shadow.rx,data.shadow.ry,0,0,Math.PI*2);
            g.fill();
            const mount=data.attack_mount_by_walk_frame[w];
            if(active) layer(g,sheets.head_attack,a,mount);
            else layer(g,sheets.head_idle,w,data.idle_origin);
            layer(g,sheets.body_walk,w,data.body_origin);
            // Simulate the game's projectile only in the review GIF.
            if(active && a<=data.release_frame+6) {
                const pt=data.attack_orb[a], r=mount.angle;
                const current={x:mount.x+pt.x*Math.cos(r)-pt.y*Math.sin(r),
                               y:mount.y+pt.x*Math.sin(r)+pt.y*Math.cos(r)};
                if(a===data.release_frame) release=current;
                const source=release||current;
                const t=Math.min(1,a/data.release_frame);
                const d=Math.max(0,a-data.release_frame)*420/data.attack_fps/data.units_per_pixel;
                g.beginPath();
                g.arc(source.x-d*.982,source.y+d*.189,14/data.units_per_pixel*(1-.85*(1-t)**2),0,2*Math.PI);
                g.fillStyle=orb;g.fill();
                g.lineWidth=2/data.units_per_pixel;g.strokeStyle=rim;g.stroke();
            }
            frames.push(cv.toBuffer('image/png'));
        }
        execFileSync('ffmpeg',['-v','error','-y','-framerate',String(data.attack_fps),
            '-f','image2pipe','-c:v','png','-i','pipe:0','-filter_complex',filter,
            '-loop','0',path.join(__dirname,name+'.gif')],{input:Buffer.concat(frames)});
    }
    render('layered_walk',sheets.body_walk.frames,false);
    render('walking_attack',64,true);
};
