// Every drawn weapon in the robot's hand, into lineup.png. Run from the project
// root; it reads what each family's draw.cjs left in art/weapons/.
const fs=require('node:fs'),path=require('node:path');
const {loadImage}=require('@napi-rs/canvas');
const {preview}=require('./parts.cjs');

async function main(){
 const held=[];
 for(const id of fs.readdirSync('art/weapons').sort()){
  const art=path.join('art/weapons',id);
  held.push({id,picture:await loadImage(path.join(art,'weapon.png')),
   layout:JSON.parse(fs.readFileSync(path.join(art,'layout.json'),'utf8'))});
 }
 await preview(held,12,path.join(__dirname,'lineup.png'));
}
main().catch(e=>{console.error(e);process.exitCode=1});
