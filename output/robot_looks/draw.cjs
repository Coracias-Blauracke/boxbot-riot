// Run from the project root: node output/robot_looks/draw.cjs [look]
// Writes a look's pictures and its content/appearances/<look>.tres, so that a layer is
// always placed where it was drawn. A look is a file beside this one.
const { createCanvas } = require('@napi-rs/canvas');
const fs = require('node:fs');
const path = require('node:path');
const { FRAME, PIXELS_PER_UNIT, TORSO, HEAD, frameScale, enterFrame, shell } =
    require('../robot_base/shell.cjs');
const { PLACES, save, layer } = require('../robot_base/layer.cjs');

const SHARED = ['draw.cjs', 'paint.cjs'];
const scale = frameScale(PIXELS_PER_UNIT);

function box(file, part, look) {
    const canvas = createCanvas(Math.round(FRAME.width * scale), Math.round(FRAME.height * scale));
    const ctx = canvas.getContext('2d');
    ctx.translate(FRAME.width * scale / 2, FRAME.height * scale / 2);
    enterFrame(ctx, scale);
    shell(ctx, ...part, look);
    save(file, canvas);
}

const color = hex => `Color(${[1, 3, 5].map(i => +(parseInt(hex.slice(i, i + 2), 16) / 255).toFixed(4))}, 1)`
    .replaceAll(',', ', ').replaceAll('  ', ' ');

function build(name) {
    const look = require(`./${name}.cjs`);
    const own = `art/robots/${name}`;
    box(`${own}/body.png`, TORSO, look.torso);
    box(`${own}/head.png`, HEAD, look.head);
    const layers = look.layers.map(({ slot, place, paint }) => {
        const file = `art/robots/cosmetics/${slot}/${name}.png`;
        return { slot, place: PLACES.indexOf(place), file, ...layer(file, paint) };
    });
    const base = fs.readFileSync('content/appearances/robot_base.tres', 'utf8');
    const [head, body] = base.split('[resource]\n');
    fs.writeFileSync(`content/appearances/${name}.tres`, [
        head.replace('art/robots/base/body.png', `${own}/body.png`)
            .replace('art/robots/base/head.png', `${own}/head.png`).trimEnd(),
        '[ext_resource type="Script" path="res://core/data/appearance_layer.gd" id="layer"]',
        ...layers.map(({ slot, file }) => `[ext_resource type="Texture2D" path="res://${file}" id="${slot}"]`),
        '',
        ...layers.flatMap(({ slot, place, offset, height }) => [
            `[sub_resource type="Resource" id="${slot}"]`,
            'script = ExtResource("layer")',
            `picture = ExtResource("${slot}")`,
            `slot = &"${slot}"`,
            `place = ${place}`,
            `offset = Vector2(${offset.join(', ')})`,
            `height = ${height.toFixed(1)}`,
            '',
        ]),
        '[resource]',
        body.trimEnd(),
        `foot_tint = ${color(look.feet)}`,
        `hand_tint = ${color(look.hands)}`,
        `layers = Array[ExtResource("layer")]([${layers.map(({ slot }) => `SubResource("${slot}")`).join(', ')}])`,
        '',
    ].join('\n'));
    console.log(name, layers.map(({ slot, offset, height }) => `${slot} ${offset} h${height}`).join(' | '));
}

const looks = process.argv[2] ? [process.argv[2]] : fs.readdirSync(__dirname)
    .filter(file => file.endsWith('.cjs') && !SHARED.includes(file)).map(file => path.parse(file).name);
looks.forEach(build);
