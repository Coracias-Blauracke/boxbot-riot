// Node 24. Read simulator JSON, or the last sample of each wave of a human trace.
// Run once per comparable cohort. Deliberately never certifies a build as balanced.
const fs = require('node:fs');
const path = require('node:path');
const files = process.argv.slice(2).flatMap(p => fs.statSync(p).isDirectory()
  ? fs.readdirSync(p).filter(f => /\.jsonl?$/.test(f)).map(f => path.join(p, f)) : [p]);
if (!files.length) throw Error('Supply simulation JSON files, a trace or a simulation folder');
const median = xs => {
  const values = xs.filter(Number.isFinite).sort((a,b) => a-b);
  if (!values.length) return '-';
  const i = values.length >> 1;
  return Number(((values[i] + values[(values.length - 1) >> 1]) / 2).toFixed(2));
};
const groups = new Map();
for (const file of files) {
  const raw = fs.readFileSync(file, 'utf8').trim();
  let run;
  if (file.endsWith('.jsonl')) {
    const byWave = new Map();
    for (const line of raw.split('\n')) {
      const row = JSON.parse(line).summary;
      byWave.set(row.wave, row);
    }
    run = {style:'human', per_wave:[...byWave.values()]};
  } else run = JSON.parse(raw);
  if (!run.per_wave?.length) throw Error('No wave data in ' + file);
  const first = run.per_wave[0];
  const key = [run.replay ? 'replay' : run.style, run.shopping || '', run.bench || 'campaign', run.scenario || '',
    run.planned || '', first.wave, first.weapons.join('+'), JSON.stringify(first.inventory || {})].join(' ');
  if (!groups.has(key)) groups.set(key, []);
  groups.get(key).push(run);
}
for (const [label, runs] of groups) {
  console.log(label.trim(), 'runs', runs.length);
  const table = [];
  const waves = [...new Set(runs.flatMap(r => r.per_wave.map(w => w.wave)))].sort((a,b) => a-b);
  for (const wave of waves) {
    const rows = runs.flatMap(r => r.per_wave.filter(w => w.wave === wave));
    const metric = key => median(rows.map(r => r[key]));
    const low = metric('low_pct');
    const limit = wave === 1 ? 25 : wave <= 3 ? 20 : wave <= 10 ? 15 : wave <= 15 ? 12 : 10;
    const bench = runs[0].bench;
    table.push({wave, reached:rows.length, rack:median(rows.map(r => r.weapons.length)),
      p50:metric('p50'), p90:metric('p90'), nearby:metric('near'), low, hurt:metric('hurt'),
      kills:metric('kills'), scrap:metric('earned'), overkill:metric('overkill_pct'),
      oneShotPct:median(rows.filter(r => r.kills > 0).map(r => 100 * r.one_shots / r.kills)),
      targets:metric('targets_per_connecting_shot'), t80:metric('t80'),
      flag:low === '-' ? 'SHORT' : !bench && low > limit ? 'SPARSE' :
        bench === 'flow' && metric('kills') < runs[0].planned * 0.95 ? 'BACKLOG' : ''});
  }
  console.table(table);
  const finished = runs.filter(r => r.complete);
  if (finished.length) console.log('Completed runs', finished.length, 'wins', finished.filter(r => r.won).length);
  if (runs.length < 30) console.log('Small sample. Treat as a smoke test.');
}
console.log('Human review required.');
