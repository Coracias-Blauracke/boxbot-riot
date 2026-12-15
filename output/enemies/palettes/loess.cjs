// Keep the sheet and the drawing tools on the same named swatches.
const fs = require('node:fs');
const path = require('node:path');
const palette = {};
for (const line of fs.readFileSync(path.join(__dirname, 'loess.gpl'), 'utf8').split(/\r?\n/)) {
    if (!/^\s*\d/.test(line)) continue;
    const [r, g, b, name] = line.trim().split(/\s+/);
    palette[name] = '#' + Buffer.from([+r, +g, +b]).toString('hex').toUpperCase();
}
module.exports = palette;

if (require.main === module) {
    const canvas = require('@napi-rs/canvas').createCanvas(1200, 892);
    const c = canvas.getContext('2d');
    const paper = '#F0EADC', muted = '#C5BFB4';
    function label(x, y, value, font, color = paper, align = 'left') {
        c.textAlign = align;
        c.fillStyle = color;
        c.font = font;
        c.fillText(value, x, y);
    }
    c.fillStyle = '#1C1F29';
    c.fillRect(0, 0, canvas.width, canvas.height);
    label(48, 47, 'BOXBOT RIOT    /    ENEMY PALETTE', '17px Consolas', palette.shell_light_sand);
    label(1152, 47, '01    /    BASE GAME', '17px Consolas', muted, 'right');
    label(46, 110, 'Loess nest', 'bold 52px Segoe UI');
    function row(y, title, note, keys, names) {
        label(48, y, title, 'bold 25px Segoe UI');
        label(1152, y, note, '18px Segoe UI', muted, 'right');
        const step = 1120 / keys.length;
        keys.forEach((key, i) => {
            const x = 48 + step * i;
            c.beginPath();
            c.roundRect(x, y + 22, step - 16, 100, 10);
            c.fillStyle = palette[key];
            c.fill();
            c.strokeStyle = '#ffffff30';
            c.stroke();
            label(x, y + 152, names[i], 'bold 19px Segoe UI');
            label(x, y + 178, palette[key], '17px Consolas', muted);
        });
    }
    row(175, 'Shell', 'Choose one dominant tone for each species',
        ['bone','shell_light_sand','shell_sand','shell_ochre','shell_clay'],
        ['Bone','Light sand','Sandstone','Ochre','Clay']);
    row(415, 'Dark shell and shadow', 'Keep the silhouette clear against the arena',
        ['shell_stone','shell_basalt','shell_earth','shell_wet_earth'],
        ['Stone','Basalt','Umber','Wet earth']);
    row(655, 'Line and detail', 'Amber for eyes only   /   Porcelain reserved for Shieldbrow',
        ['outline','joints','shell_edge','eye','porcelain'],
        ['Outline','Joints','Shell edge','Amber','Porcelain']);
    fs.writeFileSync(path.join(__dirname, 'loess.png'), canvas.toBuffer('image/png'));
}
