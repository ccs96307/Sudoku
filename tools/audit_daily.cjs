'use strict';

// Independent acceptance oracle: no generated JS or app code. Replays
// techniques with ordinary sets instead of the shipping bitmask classifier.
const assert = require('node:assert/strict');
const readline = require('node:readline');

const digits = [1, 2, 3, 4, 5, 6, 7, 8, 9];
const cells = Array.from({length: 81}, (_, i) => i);
const row = (i) => Math.floor(i / 9);
const column = (i) => i % 9;
const block = (i) => Math.floor(i / 27) * 3 + Math.floor(column(i) / 3);
const groups = [row, column, block].flatMap((group) =>
  digits.map((d) => cells.filter((i) => group(i) === d - 1)));
const peers = cells.map((i) => cells.filter((j) => j !== i &&
    (row(i) === row(j) || column(i) === column(j) || block(i) === block(j))));
const overlaps = groups.map((unit) => groups.filter((other) =>
  unit.filter((i) => other.includes(i)).length === 3));

function candidateSets(grid) {
  return cells.map((i) => {
    if (grid[i]) return new Set();
    const values = new Set(digits);
    for (const j of peers[i]) values.delete(grid[j]);
    return values;
  });
}

function rate(grid, answer) {
  const candidates = candidateSets(grid);
  let tier = 0;
  let left = grid.filter((d) => !d).length;
  function place(i, value) {
    assert.equal(answer[i], value, 'Unsound placement');
    candidates[i].clear();
    left--;
    for (const j of peers[i]) candidates[j].delete(value);
  }

  while (left > 0) {
    const start = left;
    for (const i of cells) {
      if (candidates[i].size === 1) place(i, [...candidates[i]][0]);
    }
    if (left < start) continue;
    tier = Math.max(tier, 1);
    for (const unit of groups) {
      for (const d of digits) {
        const choices = unit.filter((i) => candidates[i].has(d));
        if (choices.length === 1) place(choices[0], d);
      }
    }
    if (left < start) continue;
    tier = 2;
    let changed = false;
    for (const [g, unit] of groups.entries()) {
      for (const d of digits) {
        const choices = unit.filter((i) => candidates[i].has(d));
        if (!choices.length) continue;
        for (const target of overlaps[g]) {
          if (!choices.every((i) => target.includes(i))) continue;
          for (const i of target) {
            if (!unit.includes(i) && candidates[i].delete(d)) changed = true;
          }
        }
      }
      for (const i of unit) {
        if (candidates[i].size !== 2) continue;
        const [a, b] = candidates[i];
        const pair = unit.filter((j) => candidates[j].size === 2 &&
            candidates[j].has(a) && candidates[j].has(b));
        if (pair.length !== 2) continue;
        for (const j of unit) {
          if (pair.includes(j)) continue;
          if (candidates[j].delete(a)) changed = true;
          if (candidates[j].delete(b)) changed = true;
        }
      }
    }
    if (!changed) return 'expert';
  }
  return ['easy', 'medium', 'hard'][tier];
}

async function check() {
  const ids = new Set();
  const seen = new Set();
  const report = {};
  const lines = readline.createInterface({input: process.stdin});
  for await (const line of lines) {
    const {id, puzzle, difficulty, solution, fallback} = JSON.parse(line);
    const grid = puzzle.flat();
    const answer = solution.flat();
    assert.equal(answer.length, 81);
    assert.equal(grid.length, 81);
    assert.ok(!ids.has(id), id);
    ids.add(id);
    if (id.startsWith('daily:')) {
      assert.ok(!seen.has(grid.join('')), id);
      seen.add(grid.join(''));
    }
    for (const group of groups) {
      assert.equal(group.map((i) => answer[i]).sort().join(''), '123456789', id);
    }
    for (const i of cells) if (grid[i]) assert.equal(grid[i], answer[i], id);
    assert.equal(rate(grid, answer), difficulty, id);
    const row = report[difficulty] ??= {count: 0, min: 81, max: 0, fallback: 0};
    const clues = grid.filter(Boolean).length;
    row.count++;
    row.min = Math.min(row.min, clues);
    row.max = Math.max(row.max, clues);
    if (fallback) row.fallback++;
  }
  assert.equal(Object.keys(report).length, 4);
  const counts = Object.values(report).map((value) => value.count);
  assert.equal(new Set(counts).size, 1, 'Unbalanced or incomplete data');
  console.log('Independent technique replay:', JSON.stringify(report));
}
check().catch((error) => { console.error(error); process.exitCode = 1; });
