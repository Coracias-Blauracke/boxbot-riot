// What bought items look like on the robot. Run from the project root:
// node output/robot_items/draw.cjs [build]
// Writes art/robots/items/ and content/item_looks/, which the items name in `worn`. A build
// is a file beside this one.
const fs = require('node:fs');
const path = require('node:path');
const { PLACES, PLAYS, layer } = require('../robot_base/layer.cjs');

const SHARED = ['draw.cjs', 'parts.cjs'];
const builds = process.argv[2] ? [process.argv[2]] : fs.readdirSync(__dirname)
    .filter(file => file.endsWith('.cjs') && !SHARED.includes(file)).map(file => path.parse(file).name);

fs.mkdirSync('content/item_looks', { recursive: true });
for (const [item, layers] of builds.flatMap(build => Object.entries(require(`./${build}.cjs`)))) {
    for (const { slot, place, paint, from_copy, head_lift, frames, frames_per_second, plays } of layers) {
        const name = `${item}_${slot}`;
        const picture = `art/robots/items/${name}.png`;
        const { offset, height } = layer(picture, paint, { place, frames });
        fs.writeFileSync(`content/item_looks/${name}.tres`, [
            '[gd_resource type="Resource" script_class="AppearanceLayer" format=3]',
            '',
            '[ext_resource type="Script" path="res://core/data/appearance_layer.gd" id="1_layer"]',
            `[ext_resource type="Texture2D" path="res://${picture}" id="2_picture"]`,
            '',
            '[resource]',
            'script = ExtResource("1_layer")',
            'picture = ExtResource("2_picture")',
            ...(frames ? [`frames = ${frames}`, `frames_per_second = ${frames_per_second.toFixed(1)}`] : []),
            ...(plays ? [`plays = ${PLAYS.indexOf(plays)}`] : []),
            `slot = &"${slot}"`,
            `place = ${PLACES.indexOf(place)}`,
            `offset = Vector2(${offset.join(', ')})`,
            `height = ${height.toFixed(1)}`,
            ...(head_lift ? [`head_lift = ${head_lift.toFixed(1)}`] : []),
            ...(from_copy ? [`from_copy = ${from_copy}`] : []),
            '',
        ].join('\n'));
        console.log(name, offset.join(' '), height);
    }
}
