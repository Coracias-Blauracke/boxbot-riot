// Run from the project root with the enemy art guide toolchain.
const fs = require('node:fs');
const path = require('node:path');
const sharp = require('sharp');
const {createCanvas} = require('@napi-rs/canvas');
const {body,head,release} = require('./poses.cjs');
const preview = require('./layer_preview.cjs');
const art = path.resolve(__dirname,'../../../art/enemies/lyrehorn');
const walkFrames = 16, attackFrames = 35;

// Reject a crop before writing any file. Keep a transparent gutter at each edge.
async function pack(name,frames) {
    const cells = [];
    const width = frames[0].width/4, height = frames[0].height/4;
    for (const [index,cv] of frames.entries()) {
        const input = await sharp(cv.toBuffer('image/png')).resize(width,height).png().toBuffer();
        const pixels = await sharp(input).ensureAlpha().raw().toBuffer();
        for (let y=0;y<height;y++) for(let x=0;x<width;x++) {
            if (Math.min(x,y,width-1-x,height-1-y)<2 && pixels[4*(y*width+x)+3]>8)
                throw Error(name+' frame '+index+' touches edge at '+x+','+y);
        }
        cells.push({input,left:index*width,top:0});
    }
    const png = await sharp({create:{width:width*frames.length,height,channels:4,background:'#00000000'}})
        .composite(cells).png().toBuffer();
    return {name,png,info:{file:name+'.png',width,height,frames:frames.length}};
}

async function generate() {
    const walk = Array.from({length:walkFrames},(_,i)=>head(i));
    const attack = Array.from({length:attackFrames},(_,i)=>head(i,true));
    const sheets = [
        await pack('body_walk',walk.map((_,i)=>body(i))),
        await pack('head_idle',walk.map(f=>f.cv)),
        await pack('head_attack',attack.map(f=>f.cv))
    ];
    const data = {
        faces_left:true, units_per_pixel:104/256, cycle_length:128,
        actor:{x:160,y:160+15.68/(104/256)},
        // The ground shadow under the feet: centre and radii, in pixels.
        shadow:{x:207,y:267,rx:125,ry:21},
        sheets:Object.fromEntries(sheets.map(s=>[s.name,s.info])),
        body_origin:{x:116,y:48}, idle_origin:{x:0,y:0},
        attack_fps:20, release_frame:release,
        attack_mount_by_walk_frame:walk.map(f=>f.mount),
        idle_orb:walk.map(f=>f.anchor), attack_orb:attack.map(f=>f.anchor)
    };
    // The full drawing: walk frame 0, head on body, at four times the sheets.
    const full=createCanvas(340*4,288*4),g=full.getContext('2d');
    g.drawImage(walk[0].cv,0,0);
    g.drawImage(body(0),116*4,48*4);
    // Untrimmed: the lineup places it by the same cells the game does.
    fs.writeFileSync(path.join(__dirname,'lyrehorn.png'),full.toBuffer('image/png'));
    fs.mkdirSync(art,{recursive:true});
    for(const sheet of sheets) fs.writeFileSync(path.join(art,sheet.info.file),sheet.png);
    fs.writeFileSync(path.join(art,'layers.json'),JSON.stringify(data,
        (_,v)=>typeof v==='number'?Number(v.toFixed(7)):v,2)+'\n');
    await preview(art);
}
generate().catch(error=>{console.error(error);process.exitCode=1;});
