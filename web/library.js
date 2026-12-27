'use strict';

let month = '';
let shelf = 'recent';
let offset = 0;
let viewToken = 0;
const symbols = {playing: '●', completed: '✓', revealed: '◉'};

function element(tag, text) {
  const result = document.createElement(tag);
  if (text !== undefined) result.textContent = text;
  return result;
}

function openDialog(id) {
  const dialog = $(id);
  dialog.showModal();
  tick();
}

async function drawMonth() {
  const token = ++viewToken;
  const level = $('#daily-level').value;
  const start = new Date(month + '-01T12:00:00');
  const end = new Date(start);
  end.setMonth(end.getMonth() + 1, 0);
  $('#month-title').textContent = new Intl.DateTimeFormat(document.documentElement.lang,
      {year: 'numeric', month: 'long'}).format(start);
  $('#next-month').disabled = month >= civilDate().slice(0, 7);
  $('#previous-month').disabled = month <= '0001-01';
  const target = $('#days');
  target.replaceChildren();
  let rows;
  try {
    rows = await store.month(month, level);
  } catch (_) {
    showToast(translate('loadError'));
    return;
  }
  if (token !== viewToken) return;
  const byDay = new Map(rows.map((row) => [row.day, row.status]));
  for (const label of translate('week').split(' ')) target.append(element('span', label));
  for (let i = 0; i < start.getDay(); i++) target.append(element('span'));
  for (let n = 1; n <= end.getDate(); n++) {
    const day = month + '-' + pad(n);
    const item = element('button', n);
    const status = byDay.get(day);
    item.dataset.date = day;
    item.setAttribute('aria-label', day + (status ? ' · ' + translate(status) : ''));
    item.classList.toggle('today', day === civilDate());
    item.classList.toggle('current', day === state.dailyChallengeDate &&
        state.difficulty === level);
    if (status) {
      item.dataset.status = status;
      item.append(element('small', symbols[status]));
    }
    item.disabled = day > civilDate();
    item.addEventListener('click', () => {
      $('#calendar').close();
      openDay(day, level);
    });
    target.append(item);
  }
}

function changeMonth(delta) {
  const date = new Date(month + '-01T12:00:00');
  date.setMonth(date.getMonth() + delta);
  month = civilDate(date).slice(0, 7);
  drawMonth();
}

function openCalendar() {
  month = (state.dailyChallengeDate || civilDate()).slice(0, 7);
  $('#daily-level').value = state.difficulty;
  openDialog('#calendar');
  drawMonth();
}

async function drawShelf(filter, start) {
  const token = ++viewToken;
  shelf = filter;
  offset = start;
  const target = $('#puzzles');
  target.replaceChildren();
  for (const button of document.querySelectorAll('[data-filter]')) {
    button.setAttribute('aria-pressed', String(button.dataset.filter === shelf));
  }
  const size = PuzzleStore.pageSize;
  let items;
  try {
    items = await store.page(shelf, offset);
  } catch (_) {
    target.textContent = translate('loadError');
    return;
  }
  if (token !== viewToken) return;
  for (const game of items.slice(0, size)) {
    const button = element('button');
    button.dataset.id = game.id;
    const name = game.day || new Date(game.savedAt).toLocaleDateString(
        document.documentElement.lang);
    const level = game.page === 'solve' ? '' : ' · ' + translate(game.difficulty);
    button.append(element('strong', (game.star ? '♥ ' : '') +
        translate(game.kind) + level), element('span', formatTime(game.seconds)),
        element('small', name + ' · ' + translate(game.status)));
    button.addEventListener('click', () => {
      $('#library').close();
      switchPuzzle(() => store.get('games', game.id));
    });
    target.append(button);
  }
  if (!items.length) target.append(element('p', translate('empty')));
  $('#paging').hidden = offset === 0 && items.length <= size;
  $('#previous-page').disabled = offset === 0;
  $('#next-page').disabled = items.length <= size;
  $('#page-number').textContent = String(offset / size + 1);
  $('#library').scrollTop = 0;
}

$('#library-button').addEventListener('click', async () => {
  if (busy || !await save()) return;
  openDialog('#library');
  drawShelf('recent', 0);
});
for (const button of document.querySelectorAll('[data-filter]')) {
  button.addEventListener('click', () => drawShelf(button.dataset.filter, 0));
}
for (const button of document.querySelectorAll('[data-close]')) {
  button.addEventListener('click', () => button.closest('dialog').close());
}
for (const dialog of document.querySelectorAll('.local-dialog')) {
  dialog.addEventListener('close', tick);
}
$('#previous-page').addEventListener('click', () =>
  drawShelf(shelf, offset - PuzzleStore.pageSize));
$('#next-page').addEventListener('click', () =>
  drawShelf(shelf, offset + PuzzleStore.pageSize));
$('#calendar-button').addEventListener('click', openCalendar);
$('#daily-level').addEventListener('change', drawMonth);
$('#previous-month').addEventListener('click', () => changeMonth(-1));
$('#next-month').addEventListener('click', () => changeMonth(1));
$('#today').addEventListener('click', () => {
  $('#calendar').close();
  openDay(civilDate(), $('#daily-level').value);
});
$('#daily-challenge').addEventListener('click', () => openDay(civilDate(), state.difficulty));
