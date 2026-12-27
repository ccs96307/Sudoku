'use strict';

// Separate snapshots and metadata: a calendar never loads 81-cell boards.
class PuzzleStore {
  static pageSize = 20;
  static journal = 'still-sudoku-pending-v2';

  static async open() {
    const request = indexedDB.open('still-sudoku-offline', 1);
    request.onupgradeneeded = () => {
      const db = request.result;
      db.createObjectStore('games', {keyPath: 'id'});
      db.createObjectStore('settings');
      const listing = db.createObjectStore('listing', {keyPath: 'id'});
      listing.createIndex('recent', ['savedAt', 'id']);
      listing.createIndex('kind', ['page', 'savedAt', 'id']);
      listing.createIndex('favorite', ['star', 'savedAt', 'id']);
      listing.createIndex('status', ['status', 'savedAt', 'id']);
      // No generator version in this key: reopening a day uses its saved V1
      // snapshot even after a later release starts making V2 puzzles.
      listing.createIndex('daily', ['difficulty', 'day'], {unique: true});
    };
    const db = await PuzzleStore.result(request);
    db.onversionchange = () => db.close();
    return new PuzzleStore(db);
  }

  constructor(db) {
    this.db = db;
  }

  static result(request) {
    return new Promise((resolve, reject) => {
      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    });
  }

  get(store, key) {
    const tx = this.db.transaction(store);
    return PuzzleStore.result(tx.objectStore(store).get(key));
  }

  async active() {
    const id = await this.get('settings', 'active');
    return id ? this.get('games', id) : null;
  }

  // Compare and put inside one transaction. Only edits change the revision:
  // two timers may coexist, but a stale tab cannot undo the other tab's move.
  save(game, ancestors, activate = true) {
    const tx = this.db.transaction(['games', 'listing', 'settings'], 'readwrite');
    const games = tx.objectStore('games');
    const request = games.get(game.id);
    let conflict = null;
    request.onsuccess = () => {
      const old = request.result;
      if (old && (!ancestors.includes(old.revision ?? null) ||
          old.kind !== game.kind || old.version !== game.version ||
          (old.version === 'v1' && old.difficulty !== game.difficulty) ||
          old.dailyChallengeDate !== game.dailyChallengeDate ||
          JSON.stringify(old.original) !== JSON.stringify(game.original))) {
        conflict = old;
        return;
      }
      const {id, kind, difficulty, savedAt, favorite, status} = game;
      const seconds = Math.max(old?.seconds || 0, game.seconds);
      const page = kind === 'manual' || kind === 'photo' ? 'solve' : kind;
      const item = {id, kind, page, difficulty, seconds, status, savedAt,
        star: favorite ? 1 : 0};
      if (kind === 'challenge') item.day = game.dailyChallengeDate;
      games.put({...game, seconds});
      tx.objectStore('listing').put(item);
      if (!old || activate) tx.objectStore('settings').put(id, 'active');
    };
    return new Promise((resolve, reject) => {
      tx.oncomplete = () => resolve(conflict);
      tx.onabort = () => reject(tx.error || new Error('Save aborted'));
    });
  }

  index(name) {
    return this.db.transaction('listing').objectStore('listing').index(name);
  }

  async daily(day, level) {
    const row = await PuzzleStore.result(this.index('daily').get([level, day]));
    return row ? this.get('games', row.id) : null;
  }

  month(month, level) {
    const range = IDBKeyRange.bound([level, month + '-01'], [level, month + '-31']);
    return PuzzleStore.result(this.index('daily').getAll(range));
  }

  async last(page) {
    const range = IDBKeyRange.bound([page], [page, []]);
    const row = await PuzzleStore.result(this.index('kind').openCursor(range, 'prev'));
    return row ? this.get('games', row.value.id) : null;
  }

  page(filter, offset = 0) {
    const name = filter === 'recent' || filter === 'favorite' ? filter : 'status';
    const value = filter === 'favorite' ? 1 : filter;
    const range = name === 'recent' ? null : IDBKeyRange.bound([value], [value, []]);
    const request = this.index(name).openCursor(range, 'prev');
    return new Promise((resolve, reject) => {
      const items = [];
      request.onerror = () => reject(request.error);
      request.onsuccess = () => {
        const cursor = request.result;
        if (cursor && offset) {
          cursor.advance(offset);
          offset = 0;
          return;
        }
        if (cursor) items.push(cursor.value);
        if (!cursor || items.length > PuzzleStore.pageSize) resolve(items);
        else cursor.continue();
      };
    });
  }
}
