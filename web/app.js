'use strict';

const STORAGE_KEY = 'still-sudoku-v1';
const PREFERENCES_KEY = 'still-sudoku-preferences-v1';
const THEMES = [
  ['midnight-garden','Midnight Garden','#101918','#172320','#1d2a27','#30423b','#eef2e7','#91a39a','#c4e7a2','#14231b','#fff0cf','#82dcff','#41634f','#202e2a','#344c3c','#ff9385','#482e2b'],
  ['arctic-aurora','Arctic Aurora','#0b1522','#132235','#1b2e45','#34506d','#edf7ff','#9cb5c8','#83e6ff','#082033','#fff1c2','#8bd0ff','#235b77','#1a3044','#25465d','#ff9a9a','#542b3a'],
  ['amethyst-night','Amethyst Night','#171322','#231b32','#302442','#514066','#f4edff','#b3a3c8','#d1a8ff','#28183d','#fff0cf','#8ee7ff','#5c397b','#30243e','#49345d','#ff9cbd','#542b45'],
  ['ember-library','Ember Library','#201410','#2c1d17','#3a281f','#614333','#fff1e3','#c0a08b','#ffc078','#39200e','#fff0cf','#75dcff','#754525','#3c2a20','#5a3824','#ff9a83','#5a2924'],
  ['deep-ocean','Deep Ocean','#081a20','#10272e','#17343d','#2e5963','#e7f7f5','#8cb4b5','#70e0cc','#092c2a','#fff0cf','#8ecbff','#17605c','#17343b','#20514e','#ff978b','#512d31'],
  ['graphite-neon','Graphite Neon','#111315','#1a1d20','#24282c','#454b50','#f4f5f6','#a4a9ad','#d5ff53','#202511','#ffffff','#59d9ff','#495321','#24292b','#394323','#ff7f88','#48272b'],
  ['rose-quartz','Rose Quartz','#21151b','#2e1d26','#3b2732','#634253','#fff0f5','#c3a1b1','#ffadd1','#3c1c2c','#fff0cf','#8ce4ff','#75415d','#3b2833','#5b354a','#ff9d8d','#5b2c35'],
  ['solar-flare','Solar Flare','#21190d','#30230f','#403016','#705323','#fff5df','#c3ac7c','#ffd65e','#38280b','#fff5d7','#78e6ff','#73520f','#403018','#5c4318','#ff9384','#562d22'],
  ['pine-cabin','Pine Cabin','#111b15','#1b2a20','#26382a','#405d45','#edf5e9','#9bb39c','#b5e48a','#1f3219','#fff0cf','#7edaff','#416345','#26372b','#354f38','#ff9585','#4e2d2a'],
  ['lavender-dusk','Lavender Dusk','#1a1724','#252133','#322c44','#4c4567','#f3efff','#aaa2c2','#c8b7ff','#2a2346','#fff0cf','#7de1ff','#504476','#302b40','#453b61','#ff9dab','#542e47'],
  ['mint-condition','Mint Condition','#0e1c1a','#172b27','#203a34','#37645a','#e8faf4','#8fb7a9','#8cf0c8','#12392f','#fff0cf','#86caff','#286553','#203a34','#2b5448','#ff948d','#522e32'],
  ['cobalt-studio','Cobalt Studio','#101629','#18223a','#222f4c','#3c527b','#f0f4ff','#9aaacc','#92adff','#172850','#fff0cf','#76e4ff','#38539a','#222f49','#304372','#ff929e','#552c42'],
  ['coral-reef','Coral Reef','#201512','#2e201d','#3d2b27','#654640','#fff1ea','#c19d91','#ffad91','#47261d','#fff0cf','#71dcff','#814d3c','#3c2b27','#624035','#ff858d','#572c32'],
  ['paper-ink','Paper & Ink','#f2f0e8','#fffdf7','#e7e4d9','#b9b6a8','#20251f','#646b62','#245c49','#ffffff','#17231d','#075f9a','#3e7058','#e1e9df','#c7ded0','#9c1d36','#f5d9de'],
  ['cherry-blossom','Cherry Blossom','#f7edf0','#fff9fb','#f0dfe6','#d3b4c0','#38232d','#806a75','#a63d68','#ffffff','#33202a','#075c91','#8c4a68','#f1e3e8','#e4c2d0','#a61f28','#f6dce0'],
  ['desert-sand','Desert Sand','#f4eddf','#fffbf2','#eae0ce','#cbb99a','#352a1e','#786a57','#93602b','#ffffff','#2c2118','#075c91','#79552d','#eee4d2','#dfc8a8','#a12626','#f4d8cf'],
  ['jade-palace','Jade Palace','#eaf3ed','#fbfffc','#dcebe1','#adcbb8','#1f3528','#607d6a','#237854','#ffffff','#193b29','#075b91','#38734f','#e0ede4','#c2dfcc','#9b2435','#f6dce0'],
  ['violet-hour','Violet Hour','#f0edf7','#fcfaff','#e5e0f0','#c2b8d9','#2e2940','#716984','#654da4','#ffffff','#27213a','#006289','#675890','#e8e3f1','#d5cbea','#a21d41','#f7dce5'],
  ['glacier-blue','Glacier Blue','#e9f2f7','#f9fdff','#dbe9f1','#adc7d5','#1c3441','#5d7b8a','#1f718d','#ffffff','#183444','#064f8b','#3d7187','#e0edf3','#c4e0eb','#a32135','#f6dce0'],
  ['noir-gold','Noir & Gold','#101010','#1b1a18','#282522','#544b3a','#f5f0e5','#b5a98d','#e5bd65','#2a2110','#fff2d2','#73dfff','#62502b','#282521','#423921','#ff9385','#4c2928'],
];
const $ = (selector) => document.querySelector(selector);
const boardElement = $('#board');
const numberPad = $('#number-pad');
const statusElement = $('#status');
const timerElement = $('#timer');
const state = {grid: [], seconds: 0, history: []};
let toastTimeout;
let armedDigit = null;
let pickedCell = false;
// Photos never enter snapshots, the undo stack, or the recovery journal.
let scanPreview = null;
const photoDraft = () => state.kind === 'photo' && state.customPuzzle;
function showScanGuide() {
  const marked = new Set(state.uncertain);
  const digits = state.grid.flat();
  digits.forEach((d, i) => {
    if (d && cellPeers(i).some((peer) => digits[peer] === d)) marked.add(i);
  });
  setStatus(marked.size ? 'checkCells' : 'checkPhoto', {n: marked.size});
}
let preferences = {theme: 'midnight-garden', rapidEntry: true};
let celebrationShown = false;
let originalTheme = preferences.theme;
let pendingTheme = preferences.theme;
let activePage;
const translate = (key, values) => window.t ? window.t(key, values) : key;
let statusMessage = ['fresh', {}];
function setStatus(key, values = {}) {
  statusMessage = [key, values];
  statusElement.textContent = translate(key, values);
}

const LEVELS = ['easy', 'medium', 'hard', 'expert'];
const PAGES = ['challenge', 'practice', 'solve'];
let store;
let busy = true;
let lastSaved = Promise.resolve(true);
let lastTick = 0;
let accumulated = 0;
// Keep the last committed revision and any subsequent, unconfirmed edits.
// A journal may be recovered after any prefix of those writes made it to disk.
let revisions;
const emptyGrid = () => Array.from({length: 9}, () => Array(9).fill(0));
const pad = (n) => String(n).padStart(2, '0');
let today = civilDate();
const formatTime = (seconds) => pad(Math.floor(seconds / 60)) + ':' + pad(seconds % 60);

function civilDate(date = new Date()) {
  return [String(date.getFullYear()).padStart(4, '0'), pad(date.getMonth() + 1),
    pad(date.getDate())].join('-');
}

function uniqueId() {
  const bytes = crypto.getRandomValues(new Uint8Array(12));
  return Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
}

function updatePage() {
  const daily = activePage === 'challenge';
  const practice = activePage === 'practice';
  const solver = activePage === 'solve';
  for (const button of document.querySelectorAll('.page-tab')) {
    const selected = button.dataset.page === activePage;
    button.classList.toggle('active', selected);
    button.setAttribute('aria-current', selected ? 'page' : 'false');
    $('#' + button.dataset.page + '-page').hidden = !selected;
  }
  const game = $('.game');
  const host = $('#' + activePage + '-game-host');
  if (game.parentElement !== host) host.append(game);
  game.hidden = false;
  game.dataset.id = state.id;
  $('#difficulty').hidden = !practice;
  $('#new-game').hidden = !practice;
  $('#enter-puzzle').hidden = !solver;
  $('#scan').hidden = !solver;
  $('#calendar-button').hidden = !daily;
  $('#hint').hidden = solver;
  $('#notes').hidden = solver;
  $('.actions').classList.toggle('solver', solver);
  $('#notes').disabled = solver || isSolved();
  if (daily) {
    $('#calendar-button').textContent = '▦ ' + state.dailyChallengeDate + ' · ' +
        translate(state.difficulty);
    $('#daily-challenge').hidden = state.dailyChallengeDate === today;
  }
  if (!solver) {
    $('#difficulty').value = state.difficulty;
    $('#' + activePage + '-technique').textContent =
        translate(state.difficulty) + ' · ' + translate(state.difficulty + 'Technique');
  }
  if (location.hash !== '#' + activePage) {
    history.replaceState(null, '', '#' + activePage);
  }
}

function gameStatus() {
  return isSolved() ? state.usedSolve ? 'revealed' : 'completed' : 'playing';
}

function tick() {
  const now = performance.now();
  if (lastTick && !isSolved()) {
    accumulated += Math.max(0, now - lastTick);
    state.seconds += Math.floor(accumulated / 1000);
    accumulated %= 1000;
  }
  lastTick = busy || document.hidden || document.querySelector('dialog[open]') ||
      isSolved() || !state.id ? 0 : now;
  timerElement.textContent = formatTime(state.seconds);
  const date = civilDate();
  if (today === date) return;
  today = date;
  if (activePage === 'challenge') {
    $('#daily-challenge').hidden = state.dailyChallengeDate === today;
    if ($('#calendar').open) drawMonth();
  }
}

function snapshot() {
  return {
    revision: state.revision, id: state.id, kind: state.kind, version: state.version,
    dailyChallengeDate: state.dailyChallengeDate, difficulty: state.difficulty,
    original: state.original, grid: cloneGrid(state.grid),
    givens: state.givens, solution: state.solution, favorite: state.favorite,
    seconds: state.seconds, notes: state.notes.map((marks) => [...marks]),
    selected: state.selected, noteMode: state.noteMode, hintsUsed: state.hintsUsed,
    usedSolve: state.usedSolve, customPuzzle: state.customPuzzle,
    savedAt: Date.now(), completedAt: state.completedAt, status: gameStatus(),
    beforeReveal: state.beforeReveal,
    uncertain: [...state.uncertain],
  };
}

function clearJournal(journal) {
  try {
    if (journal && localStorage.getItem(PuzzleStore.journal) === journal) {
      localStorage.removeItem(PuzzleStore.journal);
    }
  } catch (_) { /* The database transaction already committed. */ }
}

function save(edited = false, activate = edited) {
  if (!state.id) return Promise.resolve(true);
  tick();
  const branch = revisions;
  if (edited) {
    state.revision = uniqueId();
    branch.add(state.revision);
  }
  const game = snapshot();
  const ancestors = [...branch];
  let journal = null;
  try {
    journal = JSON.stringify({game, ancestors, activate});
    localStorage.setItem(PuzzleStore.journal, journal);
  } catch (_) { /* IndexedDB may still be available. */ }
  const pending = async () => {
    if (branch !== revisions) {
      clearJournal(journal);
      return false;
    }
    try {
      if (!store) store = await PuzzleStore.open();
      const newer = await store.save(game, ancestors, activate);
      if (newer) {
        adopt(newer, 'restored');
        showToast(translate('newerSave'));
      } else {
        for (const revision of ancestors) {
          if (revision !== game.revision) branch.delete(revision);
        }
      }
      clearJournal(journal);
      $('#save-warning').hidden = true;
      return !newer;
    } catch (_) {
      $('#save-warning').hidden = false;
      return false;
    }
  };
  lastSaved = lastSaved.then(pending, pending);
  return lastSaved;
}

function validated(saved) {
  if (!saved?.id || !hasGridShape(saved.original) || !hasGridShape(saved.grid) ||
      !hasGridShape(saved.givens) || !hasGridShape(saved.solution) ||
      !['practice', 'challenge', 'manual', 'photo'].includes(saved.kind)) {
    throw new Error('Invalid record');
  }
  const isDraft = saved.customPuzzle && ['manual', 'photo'].includes(saved.kind) &&
      saved.givens.flat().every((d) => !d) && saved.solution.flat().every((d) => !d);
  if ((saved.customPuzzle && !isDraft) || (!isDraft && (!valid(saved.solution) || !saved.solution.flat().every(Boolean) ||
      !valid(saved.givens) || !matchesPuzzle(saved.givens, saved.solution) ||
      !matchesPuzzle(saved.givens, saved.grid)))) throw new Error('Inconsistent record');
  if (saved.kind === 'challenge') {
    const day = saved.dailyChallengeDate;
    const date = new Date(day + 'T00:00:00Z');
    if (typeof day !== 'string' || !Number.isFinite(date.getTime()) ||
        date.toISOString().slice(0, 10) !== day || !LEVELS.includes(saved.difficulty)) {
      throw new Error('Invalid date or difficulty');
    }
  }
  if (!['manual', 'photo'].includes(saved.kind) &&
      JSON.stringify(saved.givens) !== JSON.stringify(saved.original)) {
    throw new Error('Original board changed');
  }
  return saved;
}

function adopt(saved, message) {
  validated(saved);
  const page = ['manual', 'photo'].includes(saved.kind) ? 'solve' : saved.kind;
  activePage = page;
  if (saved.id !== scanPreview?.id || !saved.customPuzzle) scanPreview = null;
  Object.assign(state, saved);
  pickedCell = false;
  // Revealed photos retain their review marks for Undo after a reload.
  // Only the editable draft renders them; no photo data is persisted.
  state.uncertain = new Set(saved.kind === 'photo' && Array.isArray(saved.uncertain) ?
      saved.uncertain.filter((i) => Number.isInteger(i) && i >= 0 && i < 81) : []);
  state.revision = saved.revision ?? null;
  revisions = new Set([state.revision]);
  state.notes = Array.from({length: 81}, (_, i) => new Set(
      Array.isArray(saved.notes?.[i]) ? saved.notes[i].filter(
          (value) => Number.isInteger(value) && value >= 1 && value <= 9) : []));
  state.history = [];
  state.beforeReveal = saved.usedSolve && hasGridShape(saved.beforeReveal?.grid) &&
      hasGridShape(saved.beforeReveal.givens) && hasGridShape(saved.beforeReveal.solution) &&
      Array.isArray(saved.beforeReveal.notes) && saved.beforeReveal.notes.length === 81 &&
      saved.beforeReveal.notes.every(Array.isArray) ?
      saved.beforeReveal : null;
  state.hintsUsed = Number.isInteger(saved.hintsUsed) ? saved.hintsUsed : 0;
  state.seconds = Math.max(0, Math.floor(Number(saved.seconds) || 0));
  state.favorite = saved.favorite === true;
  state.noteMode = page !== 'solve' && saved.noteMode === true;
  if (!Number.isInteger(state.selected) || state.selected < 0 || state.selected >= 81) {
    state.selected = 0;
  }
  if (!LEVELS.includes(state.difficulty)) state.difficulty = 'medium';
  celebrationShown = isSolved();
  armedDigit = null;
  accumulated = lastTick = 0;
  updatePage();
  const label = isSolved() ? state.usedSolve ? 'solvedUndo' : 'complete' : message;
  if (photoDraft()) showScanGuide();
  else setStatus(label || 'restored', {date: state.dailyChallengeDate});
  render();
  animateReveal();
  tick();
}

function generated(level, day = null) {
  const id = day ? 'daily:v1:' + day + ':' + level :
      'practice:v1:' + uniqueId() + ':' + level;
  const game = JSON.parse(stillPuzzle(id, level));
  return {
    id: game.id, version: game.version, kind: day ? 'challenge' : 'practice',
    difficulty: level, dailyChallengeDate: day, original: cloneGrid(game.puzzle),
    grid: cloneGrid(game.puzzle), givens: game.puzzle, solution: game.solution,
    customPuzzle: false, usedSolve: false, completedAt: null,
    selected: game.puzzle.flat().indexOf(0),
  };
}

function draft(grid = null, uncertain = []) {
  const kind = grid ? 'photo' : 'manual';
  return {
    id: kind + ':' + uniqueId(), kind, version: 'input', dailyChallengeDate: null,
    original: grid ? cloneGrid(grid) : emptyGrid(), grid: grid || emptyGrid(),
    givens: emptyGrid(), solution: emptyGrid(), customPuzzle: true,
    uncertain, selected: uncertain[0] ?? 0,
    usedSolve: false, completedAt: null,
  };
}

async function switchPuzzle(load, message) {
  if (busy) return false;
  busy = true;
  $('.app-shell').inert = true;
  try {
    if (state.id && !await save()) return false;
    const next = await load();
    if (!next) throw new Error('Missing puzzle');
    adopt(next, next.savedAt ? 'restored' : message);
    return await save(false, true);
  } catch (_) {
    showToast(translate('loadError'));
    if (state.id) updatePage();
    return false;
  } finally {
    busy = false;
    $('.app-shell').inert = false;
    tick();
  }
}

function newGame() {
  return switchPuzzle(() => generated($('#difficulty').value), 'fresh');
}

function enterCustomPuzzle() {
  return switchPuzzle(() => draft(), 'manualReady');
}

function openDay(day, level) {
  if (day > civilDate()) return;
  return switchPuzzle(async () => await store.daily(day, level) ||
      generated(level, day), 'dailyStatus');
}

async function navigate(page) {
  if (busy || !PAGES.includes(page)) return;
  if (activePage === page && state.id) {
    if (page === 'challenge') openCalendar();
    return;
  }
  if (page === 'challenge') {
    return openDay(civilDate(), LEVELS.includes(state.difficulty) ?
        state.difficulty : 'medium');
  }
  return switchPuzzle(async () => await store.last(page) ||
      (page === 'solve' ? draft() : generated($('#difficulty').value)),
      page === 'solve' ? 'manualReady' : 'fresh');
}

function cloneGrid(grid) { return grid.map((row) => row.slice()); }
const peerLists = Array.from({length: 81}, (_, index) => computePeers(index));
function cellPeers(index) { return peerLists[index]; }
function computePeers(index) {
  const row = Math.floor(index / 9), col = index % 9;
  const peers = new Set();
  for (let i = 0; i < 9; i++) { peers.add(row * 9 + i); peers.add(i * 9 + col); }
  const top = Math.floor(row / 3) * 3, left = Math.floor(col / 3) * 3;
  for (let r = top; r < top + 3; r++) for (let c = left; c < left + 3; c++) peers.add(r * 9 + c);
  peers.delete(index);
  return [...peers];
}
function optionsAt(grid, index) {
  if (grid[Math.floor(index / 9)][index % 9]) return [];
  const peers = cellPeers(index);
  const used = new Set(peers.map((peer) => grid[Math.floor(peer / 9)][peer % 9]));
  return [1, 2, 3, 4, 5, 6, 7, 8, 9].filter((value) => !used.has(value));
}
function hasGridShape(grid) {
  return Array.isArray(grid) && grid.length === 9 &&
    grid.every((row) => Array.isArray(row) && row.length === 9 &&
      row.every((value) => Number.isInteger(value) && value >= 0 && value <= 9));
}
function valid(grid) {
  if (!hasGridShape(grid)) return false;
  for (let index = 0; index < 81; index++) {
    const value = grid[Math.floor(index / 9)][index % 9];
    if (!value) continue;
    if (cellPeers(index).some((peer) => grid[Math.floor(peer / 9)][peer % 9] === value)) return false;
  }
  return true;
}
function solve(grid, deadline = Infinity) {
  if (!valid(grid)) return null;
  const board = cloneGrid(grid);
  function search() {
    if (performance.now() > deadline) throw new RangeError('Search limit');
    let selected = -1, choices = null;
    for (let index = 0; index < 81; index++) {
      if (board[Math.floor(index / 9)][index % 9]) continue;
      const options = optionsAt(board, index);
      if (!options.length) return false;
      if (!choices || options.length < choices.length) { selected = index; choices = options; }
    }
    if (selected < 0) return true;
    const row = Math.floor(selected / 9), col = selected % 9;
    for (const value of choices) { board[row][col] = value; if (search()) return true; }
    board[row][col] = 0;
    return false;
  }
  return search() ? board : null;
}
function countSolutions(grid, limit = 2, deadline = Infinity) {
  if (!valid(grid)) return 0;
  const board = cloneGrid(grid); let count = 0;
  function search() {
    if (performance.now() > deadline) throw new RangeError('Search limit');
    if (count >= limit) return;
    let selected = -1, choices = null;
    for (let index = 0; index < 81; index++) {
      if (board[Math.floor(index / 9)][index % 9]) continue;
      const options = optionsAt(board, index);
      if (!options.length) return;
      if (!choices || options.length < choices.length) { selected = index; choices = options; }
    }
    if (selected < 0) { count++; return; }
    const row = Math.floor(selected / 9), col = selected % 9;
    for (const value of choices) { board[row][col] = value; search(); board[row][col] = 0; if (count >= limit) return; }
  }
  search(); return count;
}
function buildBoard() {
  boardElement.replaceChildren(); numberPad.replaceChildren();
  for (let index = 0; index < 81; index++) {
    const button = document.createElement('button');
    button.type = 'button'; button.className = 'cell'; button.setAttribute('role', 'gridcell');
    button.setAttribute('aria-label', translate('cellPosition', {row: Math.floor(index / 9) + 1, column: index % 9 + 1}));
    button.addEventListener('click', () => selectCell(index));
    boardElement.append(button);
  }
  for (let value = 1; value <= 9; value++) {
    const button = document.createElement('button'); button.type = 'button'; button.textContent = value;
    button.setAttribute('aria-label', translate('chooseNumber', {n: value})); button.addEventListener('click', () => chooseNumber(value)); numberPad.append(button);
  }
}
function matchesPuzzle(givens, solution) {
  return givens.every((row, r) => row.every((value, c) =>
    !value || value === solution[r][c]));
}
function isSolved() {
  return !state.customPuzzle && state.grid.length === 9 && state.grid.flat().every(
    (value, index) => value === state.solution[Math.floor(index / 9)][index % 9]);
}
function render(popIndex = -1) {
  const selectedValue = state.grid[Math.floor(state.selected / 9)][state.selected % 9];
  const buttons = [...boardElement.children]; const filled = state.grid.flat().filter(Boolean).length;
  for (let index = 0; index < 81; index++) {
    const row = Math.floor(index / 9), col = index % 9, value = state.grid[row][col], button = buttons[index];
    const selectedRow = Math.floor(state.selected / 9), selectedCol = state.selected % 9;
    const related = row === selectedRow || col === selectedCol || (Math.floor(row / 3) === Math.floor(selectedRow / 3) && Math.floor(col / 3) === Math.floor(selectedCol / 3));
    const conflict = Boolean(value && cellPeers(index).some((peer) => state.grid[Math.floor(peer / 9)][peer % 9] === value));
    button.className = ['cell', state.givens[row][col] ? 'given' : value ? 'entry' : '', index === state.selected ? 'selected' : '', related ? 'related' : '', selectedValue && value === selectedValue ? 'same' : '', conflict ? 'conflict' : '', !value && state.notes[index].size ? 'note' : '', index === popIndex ? 'entered' : ''].filter(Boolean).join(' ');
    const marked = photoDraft() && state.uncertain.has(index);
    button.classList.toggle('uncertain', marked);
    if (photoDraft() && value) button.classList.replace('entry', 'given');
    button.textContent = value || (marked ? '?' : '');
    if (!value && state.notes[index].size) {
      for (let digit = 1; digit <= 9; digit++) {
        const mark = document.createElement('span');
        if (state.notes[index].has(digit)) mark.textContent = digit;
        button.append(mark);
      }
    }
    if (index !== popIndex && button.classList.contains('entered')) button.classList.remove('entered');
    button.classList.toggle('armed-target', Boolean(armedDigit && !value && !state.givens[row][col]));
    button.setAttribute('aria-selected', String(index === state.selected));
    const position = translate('cellPosition', {row: row + 1, column: col + 1});
    const type = state.givens[row][col] || photoDraft() ? 'puzzle' : value ? 'yours' : 'notes';
    button.setAttribute('aria-label', position + (button.textContent ?
        ' · ' + translate(type) + ' ' + button.textContent : '') +
        (marked || conflict ? ' · ' + translate('uncertain') : ''));
  }
  const counts = Array(10).fill(0); state.grid.flat().forEach((value) => { if (value) counts[value]++; });
  [...numberPad.children].forEach((button, index) => {
    button.classList.toggle('complete', counts[index + 1] >= 9);
    button.classList.toggle('armed', armedDigit === index + 1);
  });
  const solved = isSolved();
  $('#hint').disabled = state.customPuzzle || solved;
  $('#solve').disabled = solved;
  $('#erase').disabled = solved;
  $('#notes').classList.toggle('active', Boolean(state.noteMode));
  $('#notes').disabled = solved || activePage === 'solve';
  $('#notes').setAttribute('aria-pressed', String(Boolean(state.noteMode)));
  $('#undo').disabled = !state.history.length && !state.beforeReveal;
  $('#favorite').textContent = state.favorite ? '♥' : '♡';
  $('#favorite').setAttribute('aria-pressed', String(state.favorite));
  const canCompare = photoDraft() && state.id === scanPreview?.id;
  $('#scan-tools').hidden = !canCompare;
  $('.board-legend').hidden = Boolean(canCompare);
  $('#entry-help').textContent = photoDraft() && !armedDigit
    ? translate('repairHelp')
    : preferences.rapidEntry
    ? (armedDigit ? translate('quickArmed', {n: armedDigit}) : translate('quickHelp'))
    : translate('selectThenNumber');
  $('#progress-label').textContent = translate('filled', {n: filled});
  $('#progress').style.width = `${filled / 81 * 100}%`;
}
function animateReveal() {
  [...boardElement.children].forEach((cell, index) => { cell.style.setProperty('--delay', `${index * 4}ms`); cell.classList.add('reveal'); });
}
function selectCell(index) {
  if (busy) return;
  state.selected = index;
  pickedCell = photoDraft();
  if (!isSolved() && preferences.rapidEntry && armedDigit) {
    enter(armedDigit, index);
    return;
  }
  render();
}
function chooseNumber(value) {
  if (busy || isSolved()) return;
  if (preferences.rapidEntry && !(photoDraft() && pickedCell)) {
    armedDigit = armedDigit === value ? null : value;
    render();
    return;
  }
  enter(value);
}
function rememberCell(index, value) {
  state.history.push({type: 'cell', index, value, notes: [...state.notes[index]],
    marked: state.uncertain.delete(index)});
  if (photoDraft()) {
    // A photo correction is one-shot, whether the player starts with
    // the keypad or with a clue. Never overwrite the next tap by accident.
    armedDigit = null;
    pickedCell = false;
  }
}
function enter(value, index = state.selected) {
  if (busy || isSolved()) return;
  if (state.history.length >= 80) state.history.shift();
  state.selected = index;
  const row = Math.floor(index / 9), col = index % 9;
  if (state.givens[row][col]) { render(); return; }
  if (state.noteMode) {
    if (state.grid[row][col]) { render(); return; }
    rememberCell(index, state.grid[row][col]);
    if (state.notes[index].has(value)) state.notes[index].delete(value); else state.notes[index].add(value);
  } else {
    rememberCell(index, state.grid[row][col]);
    state.grid[row][col] = value; state.notes[index].clear();
    const button = boardElement.children[index]; button.animate([{transform:'scale(.8)',opacity:.5},{transform:'scale(1)',opacity:1}],{duration:250,easing:'cubic-bezier(.2,.9,.3,1.4)'});
    if (!valid(state.grid)) { setStatus('conflict'); button.classList.add('conflict'); }
    else if (isSolved()) {
      state.completedAt = Date.now();
      armedDigit = null;
      tick();
      setStatus('complete');
      showToast(translate('completeToast'));
      celebrate();
    }
    else if (photoDraft()) showScanGuide();
    else setStatus('nextStep');
  }
  save(true); render(index);
}
function celebrate() {
  if (celebrationShown || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  celebrationShown = true;
  const layer = $('#celebration');
  const palette = THEMES.find((theme) => theme[0] === preferences.theme) || THEMES[0];
  const colors = [palette[8], palette[11], '#ffffff', palette[7]];
  for (let index = 0; index < 54; index++) {
    const piece = document.createElement('i'); piece.className = 'confetti';
    piece.style.setProperty('--x', `${Math.random() * 100}%`);
    piece.style.setProperty('--size', `${5 + Math.random() * 7}px`);
    piece.style.setProperty('--duration', `${1.6 + Math.random() * 1.5}s`);
    piece.style.setProperty('--delay', `${Math.random() * .55}s`);
    piece.style.setProperty('--rotation', `${Math.random() * 180}deg`);
    piece.style.setProperty('--drift', `${Math.random() * 180 - 90}px`);
    piece.style.setProperty('--confetti', colors[index % colors.length]); layer.append(piece);
    setTimeout(() => piece.remove(), 3000);
  }
}
function erase() {
  if (busy || isSolved()) return;
  armedDigit = null;
  if (state.history.length >= 80) state.history.shift();
  const index = state.selected, row = Math.floor(index / 9), col = index % 9;
  if (state.givens[row][col]) { render(); return; }
  rememberCell(index, state.grid[row][col]);
  state.grid[row][col] = 0;
  state.notes[index].clear();
  if (photoDraft()) showScanGuide();
  save(true);
  render();
}
function undo() {
  if (busy) return;
  const previous = state.beforeReveal || state.history.pop();
  if (!previous) return;
  state.beforeReveal = null;
  state.usedSolve = false;
  state.completedAt = null;
  celebrationShown = false;
  if (previous.type === 'board') {
    state.grid = cloneGrid(previous.grid);
    state.notes = previous.notes.map((items) => new Set(items));
    state.noteMode = Boolean(previous.noteMode);
    if (previous.givens) state.givens = cloneGrid(previous.givens);
    if (previous.solution) state.solution = cloneGrid(previous.solution);
    if (typeof previous.customPuzzle === 'boolean') state.customPuzzle = previous.customPuzzle;
  } else {
    const row = Math.floor(previous.index / 9), col = previous.index % 9;
    state.grid[row][col] = previous.value;
    state.notes[previous.index] = new Set(previous.notes);
    state.selected = previous.index;
    if (previous.marked) state.uncertain.add(previous.index);
  }
  tick();
  pickedCell = false;
  if (photoDraft()) {
    armedDigit = null;
    showScanGuide();
  } else setStatus('undone');
  save(true); render();
}
function solvePuzzle() {
  if (busy) return;
  let customSolution = null;
  let customClues = null;
  if (state.customPuzzle) {
    const puzzle = cloneGrid(state.grid);
    if (!puzzle.flat().some(Boolean)) { setStatus('manualEmpty'); return; }
    if (!valid(puzzle)) { setStatus('manualConflict'); return; }
    const deadline = performance.now() + 1500;
    try {
      const solutionCount = countSolutions(puzzle, 2, deadline);
      if (!solutionCount) { setStatus('manualNoSolution'); return; }
      if (solutionCount > 1) { setStatus('manualMultiple'); return; }
      customSolution = solve(puzzle, deadline);
    } catch (error) {
      if (!(error instanceof RangeError)) throw error;
      setStatus('slow');
      return;
    }
    customClues = puzzle;
  } else if (isSolved()) {
    setStatus('alreadySolved'); return;
  }
  state.beforeReveal = {
    noteMode: state.noteMode,
    type: 'board',
    grid: cloneGrid(state.grid),
    notes: state.notes.map((items) => [...items]),
    givens: cloneGrid(state.givens),
    solution: cloneGrid(state.solution),
    customPuzzle: state.customPuzzle,
  };
  if (customSolution && customClues) {
    state.solution = customSolution;
    state.givens = customClues;
    state.customPuzzle = false;
  }
  tick();
  state.grid = cloneGrid(state.solution);
  state.notes = Array.from({length: 81}, () => new Set());
  state.noteMode = false; armedDigit = null;
  scanPreview = null;
  pickedCell = false;
  state.usedSolve = true;
  $('#notes').classList.remove('active');
  setStatus('solvedUndo');
  save(true); render();
  [...boardElement.children].forEach((cell, index) => {
    const row = Math.floor(index / 9), col = index % 9;
    if (state.givens[row][col]) return;
    cell.style.setProperty('--delay', `${index * 9}ms`);
    cell.classList.add('solved-fill');
  });
  showToast(translate('revealToast'));
}
function hint() {
  if (busy || state.customPuzzle || isSolved()) return;
  const wrong = (index) => state.grid[Math.floor(index / 9)][index % 9] !==
      state.solution[Math.floor(index / 9)][index % 9];
  const index = wrong(state.selected) ? state.selected :
      state.grid.flat().findIndex((_, i) => wrong(i));
  if (index < 0) return;
  state.noteMode = false;
  armedDigit = null;
  state.hintsUsed++;
  enter(state.solution[Math.floor(index / 9)][index % 9], index);
  if (!isSolved()) setStatus('hintUsed', {n: state.hintsUsed});
  boardElement.children[index].classList.add('hint');
}

function showToast(message) {
  const toast = $('#toast'); toast.textContent = message; toast.classList.add('show'); clearTimeout(toastTimeout);
  toastTimeout = setTimeout(() => toast.classList.remove('show'), 2400);
}
function loadLegacy() {
  const old = JSON.parse(localStorage.getItem(STORAGE_KEY));
  if (!old || !hasGridShape(old.grid)) return null;
  const kind = old.customPuzzle ? 'manual' : 'practice';
  // Legacy server challenges do not own a slot in the new V1 calendar.
  return validated({...old, kind, id: 'legacy:' + Number(old.savedAt || 0),
    version: 'legacy', dailyChallengeDate: null,
    original: cloneGrid(old.customPuzzle ? old.grid : old.givens),
    customPuzzle: Boolean(old.customPuzzle), usedSolve: Boolean(old.usedSolve)});
}

async function start() {
  $('.app-shell').inert = true;
  $('.game').hidden = true;
  buildBoard();
  try {
    const saved = JSON.parse(localStorage.getItem(PREFERENCES_KEY) || '{}');
    if (THEMES.some((theme) => theme[0] === saved.theme)) preferences.theme = saved.theme;
    preferences.rapidEntry = saved.rapidEntry !== false;
  } catch (_) { /* Preferences do not control whether a puzzle can be opened. */ }
  pendingTheme = preferences.theme;
  buildThemePicker();
  applyTheme(preferences.theme);
  const wanted = location.hash.slice(1);
  let active = null;
  let pending = null;
  let journal = null;
  try {
    journal = localStorage.getItem(PuzzleStore.journal);
    const row = JSON.parse(journal);
    if (Array.isArray(row?.ancestors) &&
        row.ancestors.includes(validated(row.game).revision ?? null)) pending = row;
  } catch (_) { /* Incomplete journals never shadow a committed game. */ }
  try {
    store = await PuzzleStore.open();
    if (pending) {
      await store.save(pending.game, pending.ancestors, pending.activate);
      clearJournal(journal);
      pending = null;
    }
    active = await store.active();
    if (!active) active = loadLegacy();
    if (active) adopt(active, 'restored');
  } catch (_) {
    showToast(translate('loadError'));
    // Even if the database is still unavailable, keep the latest move on
    // screen and in the journal. Never silently replace it with a fresh grid.
    active = pending?.game || null;
    if (active) {
      adopt(active, 'restored');
      revisions = new Set(pending.ancestors);
    }
  }
  busy = false;
  $('.app-shell').inert = false;
  if (active) {
    await save(false, true);
    if (wanted !== activePage && PAGES.includes(wanted)) await navigate(wanted);
  } else if (store && PAGES.includes(wanted)) {
    await navigate(wanted);
  }
  if (!state.id) await newGame();
  tick();
}

document.querySelectorAll('.page-tab').forEach((button) => {
  button.addEventListener('click', () => navigate(button.dataset.page));
});
window.addEventListener('hashchange', () => {
  if (location.hash.slice(1) !== activePage) navigate(location.hash.slice(1));
});
$('#new-game').addEventListener('click', newGame);
$('#enter-puzzle').addEventListener('click', enterCustomPuzzle);
$('#undo').addEventListener('click', undo);
$('#erase').addEventListener('click', erase);
$('#hint').addEventListener('click', hint);
$('#solve').addEventListener('click', solvePuzzle);
$('#retry-save').addEventListener('click', () => save(false, true));
$('#favorite').addEventListener('click', () => {
  state.favorite = !state.favorite;
  render();
  save(true);
});
$('#notes').addEventListener('click', () => {
  if (activePage === 'solve' || busy || isSolved()) return;
  armedDigit = null;
  state.noteMode = !state.noteMode;
  setStatus(state.noteMode ? 'notesOn' : 'notesOff');
  render();
  save(true);
});

function applyTheme(themeId) {
  const theme = THEMES.find((item) => item[0] === themeId) || THEMES[0];
  const vars = ['--bg','--panel','--panel2','--line','--text','--muted','--accent','--accent-ink','--given','--entry','--selected','--related','--same','--error','--error-bg'];
  vars.forEach((name, index) => document.documentElement.style.setProperty(name, theme[index + 2]));
  const lightThemes = ['paper-ink','cherry-blossom','desert-sand','jade-palace','violet-hour','glacier-blue'];
  document.documentElement.style.colorScheme = lightThemes.includes(theme[0]) ? 'light' : 'dark';
  renderThemePreview(theme);
}
function renderThemePreview(theme) {
  if (!theme) return;
  const previewName = $('#theme-preview-name');
  const previewBoard = $('#theme-preview');
  if (!previewName || !previewBoard) return;
  previewName.textContent = theme[1];
  previewBoard.replaceChildren();
  const sample = [
    ['5', 'preview-given'], ['', 'preview-related'], ['8', 'preview-entry'],
    ['2', 'preview-given'], ['4', 'preview-focus'], ['7', 'preview-related'],
    ['1', 'preview-entry'], ['9', 'preview-given'], ['', 'preview-entry'],
  ];
  sample.forEach(([digit, className]) => {
    const cell = document.createElement('span');
    cell.className = className; cell.textContent = digit; previewBoard.append(cell);
  });
}
function buildThemePicker() {
  const picker = $('#theme-picker');
  picker.replaceChildren();
  THEMES.forEach((theme) => {
    const button = document.createElement('button');
    button.type = 'button'; button.className = 'palette-card';
    button.setAttribute('role', 'option'); button.dataset.theme = theme[0];
    button.setAttribute('aria-label', theme[1]);
    const swatches = document.createElement('span'); swatches.className = 'palette-swatches';
    [theme[8], theme[2], theme[10], theme[11]].forEach((color) => {
      const dot = document.createElement('i'); dot.style.backgroundColor = color; swatches.append(dot);
    });
    const name = document.createElement('span'); name.textContent = theme[1];
    button.append(swatches, name);
    button.addEventListener('click', () => {
      pendingTheme = theme[0]; applyTheme(pendingTheme); updateThemeSelection();
    });
    picker.append(button);
  });
  updateThemeSelection();
}
function updateThemeSelection() {
  document.querySelectorAll('.palette-card').forEach((button) => {
    button.setAttribute('aria-selected', String(button.dataset.theme === pendingTheme));
  });
}
function savePreferences() {
  try { localStorage.setItem(PREFERENCES_KEY, JSON.stringify(preferences)); } catch (_) { /* Preferences are optional. */ }
}
function openSettings() {
  originalTheme = preferences.theme;
  pendingTheme = preferences.theme;
  $('#rapid-entry').checked = preferences.rapidEntry;
  applyTheme(pendingTheme); updateThemeSelection();
  $('#settings-dialog').returnValue = 'cancel';
  $('#settings-dialog').showModal();
  tick();
}
$('#settings-button').addEventListener('click', openSettings);
function discardPreview() {
  pendingTheme = originalTheme;
  applyTheme(originalTheme);
  render();
}
$('#settings-form').addEventListener('submit', (event) => {
  // Commit synchronously before the modal closes. A deferred close event
  // could run after the next preview has already opened.
  if (event.submitter?.value !== 'confirm') {
    discardPreview();
    return;
  }
  preferences.theme = pendingTheme;
  preferences.rapidEntry = $('#rapid-entry').checked;
  armedDigit = null;
  pickedCell = false;
  savePreferences();
  render();
  setStatus('settingsSaved');
});
$('#settings-dialog').addEventListener('cancel', discardPreview);
$('#settings-dialog').addEventListener('close', tick);
window.addEventListener('keydown', (event) => {
  if (busy || !state.id || document.querySelector('dialog[open]')) return;
  if ((event.ctrlKey || event.metaKey || event.altKey) && event.key.toLowerCase() !== 'z') return;
  if (event.target instanceof HTMLElement &&
      (event.target.closest('dialog') ||
       ['INPUT', 'SELECT', 'TEXTAREA'].includes(event.target.tagName))) return;
  const row = Math.floor(state.selected / 9), col = state.selected % 9;
  if (event.key.startsWith('Arrow')) pickedCell = photoDraft();
  if (event.key === 'ArrowUp') { event.preventDefault(); state.selected = ((row + 8) % 9) * 9 + col; render(); }
  else if (event.key === 'ArrowDown') { event.preventDefault(); state.selected = ((row + 1) % 9) * 9 + col; render(); }
  else if (event.key === 'ArrowLeft') { event.preventDefault(); state.selected = row * 9 + (col + 8) % 9; render(); }
  else if (event.key === 'ArrowRight') { event.preventDefault(); state.selected = row * 9 + (col + 1) % 9; render(); }
  else if (/^[1-9]$/.test(event.key)) enter(Number(event.key));
  else if (event.key === 'Escape') { armedDigit = null; render(); }
  else if (event.key === '0' || event.key === 'Backspace' || event.key === 'Delete') { event.preventDefault(); erase(); }
  else if (event.key.toLowerCase() === 'n') $('#notes').click();
  else if (event.key.toLowerCase() === 's') solvePuzzle();
  else if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'z') undo();
});
setInterval(() => {
  const previous = state.seconds;
  tick();
  if (!busy && previous !== state.seconds && state.seconds % 5 === 0) save();
}, 1000);
window.addEventListener('pagehide', () => {
  if (!busy) save();
  lastTick = 0;
});
document.addEventListener('visibilitychange', () => {
  if (document.hidden && !busy) save();
  tick();
});
window.addEventListener('pageshow', tick);
window.addEventListener('sudoku:language-change', () => {
  if (!state.id) return;
  buildBoard();
  updatePage();
  render();
  setStatus(...statusMessage);
  $('#offline-status').textContent = translate($('#offline-status').dataset.i18n);
});
window.addEventListener('DOMContentLoaded', start);
async function prepareOffline() {
  const status = $('#offline-status');
  const setAvailability = (key) => {
    status.dataset.i18n = key;
    status.textContent = translate(key);
  };
  if (!('serviceWorker' in navigator) || location.protocol === 'file:') {
    setAvailability('offlineFailed');
    return;
  }
  try {
    const registration = await navigator.serviceWorker.register('./sw.js',
        {updateViaCache: 'none'});
    if (!registration.active) {
      // ServiceWorkerContainer.ready never rejects when a required file is
      // missing. Report a failed first install instead of promising offline.
      const worker = registration.installing || registration.waiting;
      if (!worker) throw new Error('Missing cache worker');
      await new Promise((resolve, reject) => {
        function check() {
          if (!['redundant', 'activated'].includes(worker.state)) return;
          worker.removeEventListener('statechange', check);
          if (worker.state === 'activated') resolve();
          else reject(new Error('Incomplete offline cache'));
        }
        worker.addEventListener('statechange', check);
        check();
      });
    }
    await navigator.serviceWorker.ready;
    setAvailability('offlineReady');
  } catch (_) {
    setAvailability('offlineFailed');
  }
}
window.addEventListener('load', prepareOffline);
