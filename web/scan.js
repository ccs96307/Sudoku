'use strict';

(() => {
  const dialog = $('#scanner');
  const preview = $('#scan-image');
  const outline = $('#outline');
  const board = $('#review-board');
  const photo = document.createElement('canvas');
  const tools = $('#brushes');
  const message = $('#scan-message');
  let worker;
  let generation = 0;
  let coordinates;
  let dragging = -1;
  let brush = 1;
  let digits;
  let uncertain;
  let history;

  function stage(id, caption) {
    for (const node of ['scan-source', 'scan-crop', 'scan-review']) {
      $('#' + node).hidden = node !== id;
    }
    message.textContent = translate(caption);
    dialog.scrollTop = 0;
  }

  function compare(show) {
    preview.hidden = !show;
    board.hidden = show;
    $('#compare-photo').textContent = translate(show ? 'editClues' : 'viewPhoto');
  }

  function pick(value) {
    brush = value;
    compare(false);
    for (const button of tools.children) {
      button.classList.toggle('armed', Number(button.textContent) === value);
    }
    $('#erase-scan').setAttribute('aria-pressed', String(!value));
  }

  function renderReview() {
    const marked = new Set(uncertain);
    let conflict = false;
    [...board.children].forEach((cell, i) => {
      const digit = digits[i];
      const bad = digit && cellPeers(i).some((peer) => digits[peer] === digit);
      if (bad) {
        conflict = true;
        marked.add(i);
      }
      cell.className = bad ? 'bad' : uncertain.has(i) ? 'uncertain' : '';
      cell.textContent = digit || (uncertain.has(i) ? '?' : '');
      cell.setAttribute('aria-label', translate('cellPosition', {
        row: Math.floor(i / 9) + 1, column: i % 9 + 1,
      }) + ' ' + cell.textContent);
    });
    message.textContent = marked.size ? translate('checkCells', {n: marked.size}) :
        translate('checkPhoto');
    $('#undo-scan').disabled = !history.length;
    $('#import-scan').disabled = !digits.some(Boolean);
    $('#solve-scan').disabled = conflict || !digits.some(Boolean);
  }

  function review(result) {
    digits = result.digits;
    uncertain = new Set(result.uncertain);
    history = [];
    board.replaceChildren();
    for (let i = 0; i < 81; i++) {
      const cell = element('button');
      cell.dataset.index = i;
      cell.addEventListener('click', () => {
        history.push({i, value: digits[i], marked: uncertain.delete(i)});
        digits[i] = brush;
        renderReview();
      });
      board.append(cell);
    }
    const n = result.size;
    preview.width = preview.height = n;
    const context = preview.getContext('2d');
    const pixels = context.createImageData(n, n);
    for (let i = 0; i < n * n; i++) {
      pixels.data[4 * i] = pixels.data[4 * i + 1] = pixels.data[4 * i + 2] =
          result.preview[i];
      pixels.data[4 * i + 3] = 255;
    }
    context.putImageData(pixels, 0, 0);
    stage('scan-review', 'checkPhoto');
    pick(1);
    renderReview();
  }

  function drawCorners() {
    const ctx = outline.getContext('2d');
    ctx.drawImage(photo, 0, 0);
    ctx.strokeStyle = '#155231';
    ctx.fillStyle = '#c4f1a4';
    const scale = Math.min(photo.width, photo.height) / 350;
    ctx.lineWidth = 2 * scale;
    ctx.beginPath();
    for (const [x, y] of coordinates) ctx.lineTo(x, y);
    ctx.closePath();
    ctx.stroke();
    for (const [x, y] of coordinates) {
      ctx.beginPath();
      ctx.arc(x, y, 9 * scale, 0, 2 * Math.PI);
      ctx.fill();
      ctx.stroke();
    }
  }

  function crop() {
    stage('scan-crop', 'align');
    const {width, height} = photo;
    if (!coordinates) {
      coordinates = [[.1, .1], [.9, .1], [.9, .9], [.1, .9]]
          .map(([x, y]) => [x * width, y * height]);
    }
    outline.width = width;
    outline.height = height;
    drawCorners();
  }

  function position(event) {
    const rect = outline.getBoundingClientRect();
    return [
      Math.max(0, Math.min(photo.width - 1, (event.clientX - rect.left) *
          photo.width / rect.width)),
      Math.max(0, Math.min(photo.height - 1, (event.clientY - rect.top) *
          photo.height / rect.height)),
    ];
  }

  outline.addEventListener('pointerdown', (event) => {
    if (!event.isPrimary) return;
    outline.setPointerCapture(event.pointerId);
    const [x, y] = position(event);
    const distances = coordinates.map(([cx, cy]) => Math.hypot(cx - x, cy - y));
    dragging = distances.indexOf(Math.min(...distances));
    coordinates[dragging] = [x, y];
    drawCorners();
  });
  outline.addEventListener('pointermove', (event) => {
    if (dragging < 0 || !event.isPrimary) return;
    coordinates[dragging] = position(event);
    drawCorners();
  });
  outline.addEventListener('lostpointercapture', () => { dragging = -1; });

  function recognize(manual) {
    stage(null, 'scanBusy');
    const {width, height} = photo;
    const pixels = photo.getContext('2d').getImageData(0, 0, width, height).data.buffer;
    worker = new Worker('./scan-worker.js');
    worker.onerror = () => {
      worker.terminate();
      stage('scan-source', 'scanError');
    };
    worker.onmessage = ({data}) => {
      worker.terminate();
      if (data.failed) return stage('scan-source', 'scanError');
      coordinates = data.outline || coordinates;
      if (data.detected) review(data);
      else crop();
    };
    worker.postMessage({width, height, pixels, corners: manual ? coordinates : null},
        [pixels]);
  }

  async function processImage(event) {
    const file = event.target.files[0];
    event.target.value = '';
    if (!file) return;
    const token = ++generation;
    stage(null, 'scanBusy');
    try {
      if (file.size > 32 * 1024 * 1024) throw new Error('Photo too large');
      const bitmap = await createImageBitmap(file, {imageOrientation: 'from-image'});
      try {
        if (token !== generation || !dialog.open) return;
        const ratio = Math.min(1, 1600 / Math.max(bitmap.width, bitmap.height));
        photo.width = Math.round(bitmap.width * ratio);
        photo.height = Math.round(bitmap.height * ratio);
        if (Math.min(photo.width, photo.height) < 90) throw new Error('Too small');
        const context = photo.getContext('2d', {willReadFrequently: true});
        context.fillStyle = '#ffffff';
        context.fillRect(0, 0, photo.width, photo.height);
        context.drawImage(bitmap, 0, 0, photo.width, photo.height);
      } finally {
        bitmap.close();
      }
      coordinates = null;
      recognize(false);
    } catch (_) {
      if (token === generation) stage('scan-source', 'scanError');
    }
  }

  async function confirm(solve) {
    const grid = Array.from({length: 9}, (_, i) => digits.slice(i * 9, i * 9 + 9));
    dialog.close();
    if (await switchPuzzle(() => draft(grid), 'manualReady') && solve) solvePuzzle();
  }

  $('#scan').addEventListener('click', () => {
    stage('scan-source', 'photoHelp');
    openDialog('#scanner');
  });
  for (const input of dialog.querySelectorAll('input[type=file]')) {
    input.addEventListener('change', processImage);
    input.parentNode.addEventListener('keydown', (event) => {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        input.click();
      }
    });
  }
  for (let i = 1; i <= 9; i++) {
    const button = element('button', i);
    button.addEventListener('click', () => pick(i));
    tools.append(button);
  }
  $('#erase-scan').addEventListener('click', () => pick(0));
  $('#undo-scan').addEventListener('click', () => {
    const old = history.pop();
    digits[old.i] = old.value;
    if (old.marked) uncertain.add(old.i);
    compare(false);
    renderReview();
  });
  $('#compare-photo').addEventListener('click', () => compare(preview.hidden));
  $('#crop-again').addEventListener('click', crop);
  $('#crop-done').addEventListener('click', () => recognize(true));
  $('#scanner [data-retry]').addEventListener('click', () =>
    stage('scan-source', 'photoHelp'));
  $('#import-scan').addEventListener('click', () => confirm(false));
  $('#solve-scan').addEventListener('click', () => confirm(true));
  dialog.addEventListener('close', () => {
    generation++;
    worker?.terminate();
    photo.width = outline.width = preview.width = 0;
    coordinates = digits = uncertain = history = null;
    board.replaceChildren();
  });
})();
