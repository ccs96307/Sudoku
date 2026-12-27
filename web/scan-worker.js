'use strict';

importScripts('./recognizer.js');

self.onmessage = async ({data}) => {
  const {width, height, pixels, corners} = data;
  try {
    const response = await fetch('./digits.bin');
    if (!response.ok) throw new Error('Missing model');
    const model = new Uint8Array(await response.arrayBuffer());
    const result = stillScan(new Uint8Array(pixels), width, height, model,
        corners ? JSON.stringify(corners) : '');
    self.postMessage(result);
  } catch (_) {
    self.postMessage({failed: true});
  }
};
