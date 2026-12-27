'use strict';

(() => {
  const dialog = $('#scanner');
  const preview = $('#scan-image');
  const outline = $('#outline');
  let photo;
  const message = $('#scan-message');
  let worker;
  let generation = 0;
  let coordinates;
  let dragging = -1;

  function stage(id, caption) {
    for (const node of ['scan-source', 'scan-crop', 'scan-compare']) {
      $('#' + node).hidden = node !== id;
    }
    message.textContent = translate(caption);
    $('#scan-title').textContent =
        translate(id === 'scan-compare' ? 'viewPhoto' : 'scan');
    dialog.scrollTop = 0;
  }

  function compare() {
    if (scanPreview?.id !== state.id || !photoDraft()) return;
    const result = scanPreview.result;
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
    stage('scan-compare', 'repairHelp');
    openDialog('#scanner');
  }

  // No import confirmation and no automatic answer. The same editable
  // board, history, validation and Solve button as manual entry take over.
  async function fillSolver(result) {
    if (!result.digits.some(Boolean)) {
      stage('scan-source', 'scanError');
      return;
    }
    const grid = Array.from({length: 9}, (_, i) =>
      result.digits.slice(i * 9, i * 9 + 9));
    const game = draft(grid, result.uncertain);
    const capture = {id: game.id, photo, result};
    dialog.close();
    await switchPuzzle(() => game, 'checkPhoto');
    if (state.id === game.id && photoDraft()) {
      scanPreview = capture;
      render();
    }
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
    const token = ++generation;
    worker?.terminate();
    const task = worker = new Worker('./scan-worker.js');
    task.onerror = () => {
      task.terminate();
      if (token === generation && dialog.open) stage('scan-source', 'scanError');
    };
    task.onmessage = ({data}) => {
      task.terminate();
      if (token !== generation || !dialog.open) return;
      if (data.failed) return stage('scan-source', 'scanError');
      coordinates = data.outline || coordinates;
      if (data.detected) fillSolver(data);
      else crop();
    };
    task.postMessage({width, height, pixels, corners: manual ? coordinates : null},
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
        photo = document.createElement('canvas');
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
  $('#compare-photo').addEventListener('click', compare);
  $('#crop-again').addEventListener('click', () => {
    if (scanPreview?.id !== state.id || !photoDraft()) return;
    photo = scanPreview.photo;
    coordinates = scanPreview.result.outline.map(([x, y]) => [x, y]);
    crop();
    openDialog('#scanner');
  });
  $('#crop-done').addEventListener('click', () => recognize(true));
  $('#scanner [data-retry]').addEventListener('click', () =>
    stage('scan-source', 'photoHelp'));
  dialog.addEventListener('close', () => {
    if (dialog.open) return;
    generation++;
    worker?.terminate();
    worker = photo = coordinates = null;
    outline.width = preview.width = 0;
    dragging = -1;
  });
})();
