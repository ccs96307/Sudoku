'use strict';
const assert = require('node:assert/strict');
const readline = require('node:readline');
globalThis.self = globalThis;
require('../web/generator.js');

async function compare() {
  let count = 0;
  for await (const line of readline.createInterface({input: process.stdin})) {
    const native = JSON.parse(line);
    const web = JSON.parse(globalThis.stillPuzzle(native.id, native.difficulty));
    assert.deepEqual(web, native, native.id);
    count++;
  }
  assert.ok(count > 0 && count % 4 === 0, 'Incomplete verification stream');
  console.log(count + ' VM / JavaScript puzzles, solutions, ratings and IDs match.');
}
compare().catch((error) => { console.error(error); process.exitCode = 1; });
