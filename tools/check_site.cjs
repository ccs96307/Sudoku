'use strict';

// Dependency-free preflight for the *committed* Pages artifact.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const {execFileSync} = require('node:child_process');

const web = path.resolve(__dirname, '../web');
const read = (name) => fs.readFileSync(path.join(web, name), 'utf8');

async function preflight() {
  const files = fs.readdirSync(web).sort();
  for (const name of files) {
    assert.ok(fs.lstatSync(path.join(web, name)).isFile(), name);
    if (name.endsWith('.js')) {
      execFileSync(process.execPath, ['--check', path.join(web, name)]);
    }
  }

  let install;
  let requested;
  let completed;
  vm.runInNewContext(read('sw.js'), {
    self: {
      addEventListener(event, handler) {
        if (event === 'install') install = handler;
      },
    },
    Request: class {
      constructor(url) { this.url = url; }
    },
    caches: {
      async open() {
        return {addAll(list) { requested = Array.from(list, (r) => r.url); }};
      },
    },
  });
  install({waitUntil(promise) { completed = promise; }});
  await completed;
  assert.deepEqual(requested.sort(), [
    './', ...files.filter((name) => name !== 'sw.js').map((name) => './' + name),
  ].sort(), 'Every runtime file must be cached. Remove extraneous build files.');

  const manifest = JSON.parse(read('manifest.webmanifest'));
  assert.equal(manifest.start_url, './');
  assert.equal(manifest.scope, './');
  for (const icon of manifest.icons) {
    assert.ok(files.includes(icon.src), icon.src);
  }
  assert.deepEqual(fs.readFileSync(path.join(web, 'digits.bin')),
      fs.readFileSync(path.resolve(__dirname, '../flutter_app/assets/digits.bin')));
  globalThis.self = globalThis;
  require('../web/generator.js');
  const id = 'daily:v1:2024-02-29:hard';
  const puzzle = JSON.parse(globalThis.stillPuzzle(id, 'hard'));
  assert.equal(puzzle.id, id);
  assert.equal(puzzle.puzzle.flat().join(''),
      '010830090290401600080900054001000400600100807040008000508020041000500006000304075');
  console.log('PASS ' + files.length + ' site files, complete offline shell, ' +
      'identical model, manifest, syntax and V1 leap-day grid');
}

preflight().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
