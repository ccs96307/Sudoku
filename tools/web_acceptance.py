"""Local headless acceptance for the static Pages build, with networking cut.

Run: uv run --no-project --with playwright python tools/web_acceptance.py
Only an isolated browser context and a loopback static HTTP server are used.
"""

import argparse
import contextlib
import functools
import http.server
import json
import pathlib
import re
import shutil
import tempfile
import threading

from playwright.sync_api import expect, sync_playwright

ROOT = pathlib.Path(__file__).resolve().parents[1]


class StaticFiles(http.server.SimpleHTTPRequestHandler):
    """Serve only the public site, including its service worker."""

    def translate_path(self, path):
        """Exercise the same relative paths as a nested GitHub Pages site."""
        if self.server.prefix and path.startswith(self.server.prefix):
            path = path[len(self.server.prefix) :]
        return super().translate_path(path)

    def do_GET(self):
        """Drop the OCR model on demand to test partial deployments."""
        if self.path.endswith("/digits.bin") and self.server.incomplete:
            self.send_error(503, "Simulated interrupted deployment")
        else:
            super().do_GET()

    def log_message(self, *args):
        """Report missing resources without logging private filesystem paths."""
        if args and len(args) > 1 and str(args[1]) == "404":
            print("Missing static resource:", args)


@contextlib.contextmanager
def site(incomplete=False, prefix=""):
    """Serve the static site through an ephemeral loopback port."""
    handler = functools.partial(StaticFiles, directory=str(ROOT / "web"))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    server.incomplete = incomplete
    server.prefix = prefix
    worker = threading.Thread(target=server.serve_forever, daemon=True)
    worker.start()
    try:
        yield f"http://127.0.0.1:{server.server_port}{prefix}/"
    finally:
        server.shutdown()
        server.server_close()
        worker.join()


def watch(page, errors, url):
    """Record uncaught page errors and nonlocal resource requests."""
    page.set_default_timeout(7500)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on(
        "request",
        lambda request: (
            errors.append(request.url)
            if not request.url.startswith((url, "blob:", "data:"))
            else None
        ),
    )


def wait_for_game(page):
    """Wait for UI readiness and a committed save."""
    page.wait_for_function("state.id && !busy")
    expect(page.locator("#board .cell")).to_have_count(81)
    assert page.evaluate("lastSaved")


def snapshot(page):
    """Return a stable, serialized copy of a new or resumed game."""
    wait_for_game(page)
    return page.evaluate("snapshot()")


def shoot(page, out, name):
    """Write optional browser evidence after transitions end."""
    if out:
        page.wait_for_timeout(450)
        page.screenshot(path=out / (name + ".png"), full_page=True)


def offline_play(browser, url, args, errors):
    """Test the cached game, local midnight, recovery and mode changes."""
    ctx = browser.new_context(
        locale="zh-TW",
        timezone_id="Asia/Taipei",
        reduced_motion="reduce",
        viewport={"width": 390, "height": 844},
    )
    page = ctx.new_page()
    watch(page, errors, url)
    page.clock.set_fixed_time("2028-02-29T15:59:58Z")
    page.goto(url)
    practice = snapshot(page)
    expect(page.locator("#offline-status")).to_have_attribute(
        "data-i18n", "offlineReady"
    )
    page.evaluate("navigator.serviceWorker.ready.then(() => true)")
    page.wait_for_function("navigator.serviceWorker.controller !== null")
    ctx.set_offline(True)
    page.reload()
    assert snapshot(page)["id"] == practice["id"]
    expect(page.locator("#offline-status")).to_have_attribute(
        "data-i18n", "offlineReady"
    )
    assert practice["kind"] == "practice"
    notices = page.evaluate(
        "fetch('./notices.txt').then(response => response.text())"
    )
    assert "CC BY 4.0" in notices and "Dart project authors" in notices
    assert page.evaluate("""async () => {
      const manifest = await (await fetch('./manifest.webmanifest')).json();
      for (const asset of manifest.icons) {
        const image = new Image();
        image.src = asset.src;
        await image.decode();
        if (image.naturalWidth + 'x' + image.naturalHeight !== asset.sizes) {
          return false;
        }
      }
      return manifest.start_url === './' && manifest.scope === './';
    }""")
    assert page.locator("#privacy").text_content() == "隱私權政策"
    policy = ctx.new_page()
    watch(policy, errors, url)
    policy.goto(url + "privacy.html#english")
    expect(policy.locator("#english h1")).to_have_text("Privacy policy")
    expect(policy.locator("#zh h1")).to_have_text("隱私權政策")
    policy.close()
    assert page.evaluate("store.page('recent').then(rows=>rows.length)") == 1
    page.locator("#notes").click()
    page.locator("#number-pad button").nth(4).click()
    page.locator("#board .cell").nth(practice["selected"]).click()
    page.locator("#favorite").click()
    before = snapshot(page)
    assert before["notes"][practice["selected"]] == [5]
    assert before["favorite"]
    page.locator('[data-page="challenge"]').click()
    daily = snapshot(page)
    assert daily["id"] == "daily:v1:2028-02-29:medium", daily["id"]
    assert not daily["noteMode"]
    page.locator("#hint").click()
    february = snapshot(page)
    assert february["hintsUsed"] == 1
    assert february["grid"] != daily["grid"]
    page.clock.set_fixed_time("2028-02-29T16:00:03Z")
    expect(page.locator("#daily-challenge")).to_be_visible()
    assert snapshot(page)["id"] == daily["id"]
    page.locator("#daily-challenge").click()
    march = snapshot(page)
    assert march["id"] == "daily:v1:2028-03-01:medium"
    page.locator("#calendar-button").click()
    expect(page.locator('[data-date="2028-03-02"]')).to_be_disabled()
    page.locator("#previous-month").click()
    expect(page.locator('[data-date="2028-02-29"]')).to_have_attribute(
        "data-status", "playing"
    )
    page.locator('[data-date="2028-02-29"]').click()
    assert snapshot(page)["grid"] == february["grid"]
    page.locator("#solve").click()
    assert snapshot(page)["status"] == "revealed"
    page.reload()
    assert snapshot(page)["status"] == "revealed"
    page.locator("#calendar-button").click()
    expect(page.locator('[data-date="2028-02-29"]')).to_have_attribute(
        "data-status", "revealed"
    )
    page.locator("#calendar [data-close]").click()
    page.locator("#undo").click()
    restored = snapshot(page)
    assert restored["grid"] == february["grid"]
    assert restored["status"] == "playing"
    # Fill through ordinary keyboard events, not the solution reveal action.
    for i, n in enumerate(sum(restored["grid"], [])):
        if not n:
            page.locator(".cell").nth(i).click()
            page.keyboard.press(str(restored["solution"][i // 9][i % 9]))
    complete = snapshot(page)
    assert complete["status"] == "completed" and complete["completedAt"]
    assert complete["grid"] == complete["solution"]
    page.locator("#calendar-button").click()
    expect(page.locator('[data-date="2028-02-29"]')).to_have_attribute(
        "data-status", "completed"
    )
    shoot(page, args.output, "web-calendar")
    page.locator("#daily-level").select_option("hard")
    page.locator('[data-date="2028-02-29"]').click()
    assert snapshot(page)["id"] == "daily:v1:2028-02-29:hard"
    page.locator("#library-button").click()
    page.locator('[data-filter="completed"]').click()
    expect(page.locator("#puzzles button")).to_have_count(1)
    page.locator('[data-filter="favorite"]').click()
    page.locator("#puzzles button").click()
    again = snapshot(page)
    assert again["id"] == practice["id"]
    assert again["notes"] == before["notes"]
    assert again["noteMode"] and again["favorite"]
    page.locator("#solve").click()
    page.reload()
    wait_for_game(page)
    page.locator("#undo").click()
    assert snapshot(page)["notes"] == before["notes"]
    page.locator("#number-pad button").nth(2).click()
    page.locator("#board .cell").nth(practice["selected"]).click()
    assert sorted(snapshot(page)["notes"][practice["selected"]]) == [3, 5]
    page.locator('[data-page="solve"]').click()
    assert snapshot(page)["kind"] == "manual"
    expect(page.locator("#hint")).to_be_hidden()
    expect(page.locator("#notes")).to_be_hidden()
    page.keyboard.press("n")
    assert not snapshot(page)["noteMode"]
    assert not any(sum(snapshot(page)["grid"], []))
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(
        page.evaluate("t('manualEmpty')")
    )
    page.keyboard.press("7")
    page.keyboard.press("ArrowRight")
    page.keyboard.press("7")
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(
        page.evaluate("t('manualConflict')")
    )
    page.locator("#erase").click()
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(
        page.evaluate("t('manualMultiple')")
    )
    page.locator("#enter-puzzle").click()
    blank = snapshot(page)
    for i, n in enumerate(sum(february["givens"], [])):
        if n:
            page.locator(".cell").nth(i).click()
            page.keyboard.press(str(n))
    page.locator("#solve").click()
    assert snapshot(page)["grid"] == february["solution"]
    page.reload()
    wait_for_game(page)
    page.locator("#undo").click()
    assert snapshot(page)["grid"] == february["givens"]
    assert snapshot(page)["id"] == blank["id"]
    # Any alternative legal digit on this unique puzzle is a contradiction,
    # even if there is no immediate duplicate in a row, column or box.
    bad_move = page.evaluate(
        """solution => {
        for (let i=0; i<81; i++) {
          const other = optionsAt(state.grid, i).find(d => d !== solution[i]);
          if (other) return [i,other];
        }
    }""",
        sum(february["solution"], []),
    )
    page.locator(".cell").nth(bad_move[0]).click()
    page.keyboard.press(str(bad_move[1]))
    assert page.evaluate("valid(state.grid)")
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(
        page.evaluate("t('manualNoSolution')")
    )
    assert snapshot(page)["status"] == "playing"
    page.locator("#undo").click()
    assert snapshot(page)["grid"] == february["givens"]
    assert snapshot(page)["customPuzzle"]
    print("PASS empty, conflicting, multi-solution and impossible solver input")
    page.locator('[data-page="practice"]').click()
    wait_for_game(page)
    for level in ("easy", "medium", "hard", "expert"):
        page.locator("#difficulty").select_option(level)
        page.locator("#new-game").click()
        generated = snapshot(page)
        assert generated["difficulty"] == level
        assert generated["kind"] == "practice"
        assert generated["original"] == generated["givens"]
        assert page.evaluate("countSolutions(state.grid)") == 1
    print(
        "PASS offline: leap-day rollover, levels, hints, normal finish, "
        "reveal/undo, notes, favorite, solver and all practice difficulties"
    )
    page.locator("#language-button").click()
    expect(page.locator("html")).to_have_attribute("lang", "en")
    page.locator("#settings-button").click()
    expect(page.locator(".palette-card")).to_have_count(20)
    page.locator(".palette-card").nth(3).click()
    page.locator(".settings-done").click()
    theme = page.evaluate("preferences.theme")
    assert theme == page.locator(".palette-card").nth(3).get_attribute(
        "data-theme"
    )
    page.locator("#settings-button").click()
    page.locator(".palette-card").nth(4).click()
    page.keyboard.press("Escape")
    expect(page.locator("#settings-dialog")).not_to_be_visible()
    assert page.evaluate("preferences.theme") == theme
    page.reload()
    assert snapshot(page)["id"] == generated["id"]
    assert page.evaluate("preferences.theme") == theme
    expect(page.locator("html")).to_have_attribute("lang", "en")
    page.locator("#notes").click()
    for digit in "123456789":
        page.keyboard.press(digit)
    marks = page.locator(".cell.selected.note")
    expect(marks).to_have_text("123456789")
    expect(marks.locator("span")).to_have_count(9)
    for width, height in [
        (320, 650),
        (360, 740),
        (390, 844),
        (768, 1024),
        (1024, 768),
        (1440, 980),
    ]:
        page.set_viewport_size({"width": width, "height": height})
        assert page.evaluate(
            "document.documentElement.scrollWidth <= innerWidth"
        )
        board = page.locator("#board").bounding_box()
        assert abs(board["width"] - board["height"]) < 2
        assert page.locator("#solve").bounding_box()["x"] >= 0
        assert marks.evaluate("""cell => {
          const b = cell.getBoundingClientRect();
          const rects = [...cell.children].map(el=>el.getBoundingClientRect());
          return rects.every(r=>r.left >= b.left && r.right <= b.right &&
              r.top >= b.top && r.bottom <= b.bottom) &&
              rects[0].top === rects[2].top &&
              rects[0].left === rects[6].left && rects[0].top < rects[6].top;
        }""")
        if width in (390, 1440):
            shoot(page, args.output, f"web-practice-{width}")
    if args.photos:
        test_scan(page, args.photos, args.output)
        if args.batch:
            batch_scan(page, args.photos, args.output)
    print("PASS preferences, preview/cancel, language and 6 viewport sizes")
    ctx.close()
    return practice


def clues(folder, photo):
    """Read the public benchmark labels separately, never in the web page."""
    return "".join(
        " ".join(
            (folder / photo).with_suffix(".dat").read_text().splitlines()[2:]
        ).split()
    )


def scan_into_solver(page, path, picker="#photo-file"):
    """Use an actual image input, never a simulated recognition response."""
    last_id = snapshot(page)["id"]
    page.locator("#scan").click()
    page.locator(picker).set_input_files(path)
    page.wait_for_function(
        """id => (!busy && state.id !== id && state.kind === 'photo'
            && scanPreview?.id === state.id) ||
            !document.querySelector('#scan-crop').hidden ||
            document.querySelector('#scan-message').textContent===t('scanError')""",
        arg=last_id,
    )
    expect(page.locator("#scanner")).not_to_be_visible()
    expect(page.locator("#import-scan, #solve-scan")).to_have_count(0)
    expect(page.locator("#solve-page #board .cell")).to_have_count(81)
    expect(page.locator("#compare-photo")).to_be_visible()
    expect(page.locator("#solve")).to_be_enabled()
    game = snapshot(page)
    assert game["kind"] == "photo" and game["customPuzzle"]
    assert game["status"] == "playing" and not game["usedSolve"]
    assert not any(sum(game["solution"], [])) and not any(
        sum(game["givens"], [])
    )
    assert game["original"] == game["grid"]
    assert not any(k in game for k in ("preview", "file", "bytes", "photo"))
    assert page.evaluate("scanPreview.id === state.id")
    return game


def read_photo_cells(page):
    """Read values and flags from the one visible solver, not an OCR copy."""
    return page.evaluate("""() => {
      const cells = [...$('#board').children];
      const errors = name => cells.flatMap(
          (c,i)=>c.classList.contains(name)?[i]:[]);
      return {
        digits: cells.map(c=>Number(c.textContent)||0).join(''),
        uncertain: errors('uncertain'), conflicts: errors('conflict')
      };
    }""")


def repair_photo(page, raw, expected):
    """Correct only measured errors with normal controls, including erase."""
    for index, (seen, target) in enumerate(zip(raw, expected, strict=True)):
        if seen == target:
            continue
        page.locator("#board .cell").nth(index).click()
        if target == "0":
            page.locator("#erase").click()
        else:
            page.locator("#number-pad button").nth(int(target) - 1).click()
    assert read_photo_cells(page)["digits"] == expected
    assert not page.evaluate("isSolved()")


def solve_photo(page, expected, original):
    """The Solve action is the first point at which an answer may appear."""
    last_id = snapshot(page)["id"]
    page.locator("#solve").click()
    page.wait_for_function("!busy && state.kind === 'photo' && isSolved()")
    solved = snapshot(page)
    assert solved["id"] == last_id and solved["status"] == "revealed"
    assert solved["original"] == original
    assert "".join(map(str, sum(solved["givens"], []))) == expected
    assert solved["givens"] == solved["beforeReveal"]["grid"]
    assert page.evaluate("countSolutions(state.givens)") == 1
    assert page.evaluate(
        "scanPreview === null && valid(state.grid) && "
        "state.grid.flat().every(Boolean)"
    )
    expect(page.locator("#compare-photo")).not_to_be_visible()
    return solved


def batch_scan(page, folder, output):
    """Measure the production decoder and Worker, not just the VM pipeline."""
    records = []
    for file in sorted(folder.glob("*.jpg")):
        draft = scan_into_solver(page, file)
        row = read_photo_cells(page)
        expected = clues(folder, file.name)
        assert "".join(map(str, sum(draft["grid"], []))) == row["digits"]
        row.update(file=file.name, expected=expected)
        records.append(row)
        repair_photo(page, row["digits"], expected)
        solve_photo(page, expected, draft["original"])
    if output:
        (output / "browser-ocr.ndjson").write_text(
            "".join(json.dumps(r) + "\n" for r in records)
        )
    exact = sum(r["expected"] == r["digits"] for r in records)
    located = sum(bool(r["digits"]) for r in records)
    print(f"Web OCR: {located}/{len(records)} located, {exact} exact")
    assert len(records) == 40 and located == 40 and exact >= 36
    print(
        "PASS 40 photos auto-filled, repaired if needed, then uniquely solved"
    )


def test_scan(page, folder, output):
    """Run the real worker on a paper photograph with networking disabled."""
    page.set_viewport_size({"width": 390, "height": 844})
    page.locator('[data-page="solve"]').click()
    previous = snapshot(page)
    page.locator("#scan").click()
    page.locator("#scanner .dialog-close").click()
    assert snapshot(page)["id"] == previous["id"]
    image = folder / "image25.jpg"
    first = scan_into_solver(page, image)
    page.locator("#compare-photo").click()
    expect(page.locator("#scan-image")).to_be_visible()
    page.locator("#scan-compare [data-close]").click()
    page.locator("#crop-again").click()
    expect(page.locator("#outline")).to_be_visible()
    page.locator("#scanner .dialog-close").first.click()
    assert snapshot(page)["id"] == first["id"]
    page.locator("#crop-again").click()
    page.locator("#crop-done").click()
    page.wait_for_function(
        "id => !busy && state.id !== id && scanPreview?.id === state.id",
        arg=first["id"],
    )
    expect(page.locator("#scanner")).not_to_be_visible()
    expect(page.locator("#compare-photo")).to_be_visible()
    assert not page.evaluate("isSolved()")
    draft = scan_into_solver(page, image, "#camera")
    expected = clues(folder, image.name)
    reading = read_photo_cells(page)
    wrong = [i for i, n in enumerate(reading["digits"]) if n != expected[i]]
    assert len(wrong) <= 2, wrong
    assert set(wrong) <= set(reading["uncertain"] + reading["conflicts"])
    shoot(page, output, "web-autofill")
    for width in [320, 390]:
        page.set_viewport_size({"width": width, "height": 844})
        assert page.evaluate(
            "document.documentElement.scrollWidth <= innerWidth"
        )
        assert page.locator("#solve").bounding_box()["x"] >= 0
    # Replace a recognized clue and deliberately create a duplicate. Nothing
    # may be solved or lost. Undo must also restore low-confidence warnings.
    cells = page.locator("#board .cell")
    keypad = page.locator("#number-pad button")
    row_pair = next(
        pair
        for r in range(0, 81, 9)
        if len(
            pair := [i for i in range(r, r + 9) if reading["digits"][i] != "0"]
        )
        > 1
    )
    a, b = row_pair[:2]
    cells.nth(a).click()
    keypad.nth(int(reading["digits"][b]) - 1).click()
    expect(cells.nth(a)).to_have_class(re.compile("conflict"))
    page.locator("#solve").click()
    assert snapshot(page)["customPuzzle"]
    expect(page.locator("#compare-photo")).to_be_visible()
    page.locator("#undo").click()
    assert read_photo_cells(page) == reading
    # Keypad-first input works too; one tap must not arm a second overwrite.
    if page.evaluate("preferences.rapidEntry"):
        keypad.nth(3).click()
        cells.first.click()
        expect(cells.first).to_have_text("4")
        cells.nth(1).click()
        assert page.evaluate("state.history.length") == 1
        page.locator("#undo").click()
        assert read_photo_cells(page) == reading
    # Draft and warning flags survive browser restart; the image does not.
    page.reload()
    resumed = snapshot(page)
    assert resumed["id"] == draft["id"] and resumed["customPuzzle"]
    expect(page.locator("#compare-photo")).not_to_be_visible()
    assert read_photo_cells(page) == reading
    repair_photo(page, reading["digits"], expected)
    cells.first.click()
    page.locator("#erase").click()
    page.locator("#undo").click()
    assert read_photo_cells(page)["digits"] == expected
    shoot(page, output, "web-scan")
    corrected = read_photo_cells(page)
    assert corrected["uncertain"], "Fixture should retain unedited warnings"
    solved = solve_photo(page, expected, draft["original"])
    page.reload()
    wait_for_game(page)
    assert not read_photo_cells(page)["uncertain"]
    page.locator("#undo").click()
    assert snapshot(page)["grid"] == solved["givens"]
    assert read_photo_cells(page) == corrected
    page.reload()
    wait_for_game(page)
    assert read_photo_cells(page) == corrected
    print(
        "PASS offline Web Worker: camera/gallery -> editable auto-fill, "
        "crop, cancel, compare, errors, resume, edit, Solve, reload, undo"
    )


def migration(browser, url, practice, errors):
    """Read the former single-game slot exactly once."""
    ctx = browser.new_context(locale="en")
    page = ctx.new_page()
    watch(page, errors, url)
    saved = {
        k: practice[k]
        for k in (
            "grid",
            "givens",
            "solution",
            "selected",
            "notes",
            "difficulty",
            "savedAt",
        )
    }
    saved["seconds"] = 240
    page.add_init_script(
        "localStorage.setItem('still-sudoku-v1', "
        + repr(json.dumps(saved))
        + ")"
    )
    page.goto(url)
    restored = snapshot(page)
    assert restored["id"].startswith("legacy:")
    assert restored["seconds"] >= 240 and restored["grid"] == practice["grid"]
    page.locator("#new-game").click()
    new_id = snapshot(page)["id"]
    page.reload()
    assert snapshot(page)["id"] == new_id
    print("PASS old single-slot migration without overwriting newer games")
    ctx.close()


def concurrent_edits(browser, url, errors):
    """A stale timer, queued edits and a crashed tab must not undo a move."""
    ctx = browser.new_context(locale="en")
    first, other = ctx.new_page(), ctx.new_page()
    for tab in (first, other):
        watch(tab, errors, url)
        tab.goto(url)
        wait_for_game(tab)
    assert snapshot(other)["id"] == snapshot(first)["id"]
    first.locator("#hint").click()
    new = snapshot(first)
    assert new["hintsUsed"] == 1
    # An implicit timer save in the older tab must reload, never overwrite.
    assert not other.evaluate("save()")
    expect(other.locator("#toast")).to_have_text(
        other.evaluate("t('newerSave')")
    )
    assert other.evaluate("snapshot().grid") == new["grid"]
    assert other.evaluate("store.active().then(row=>row.grid)") == new["grid"]
    other.locator("#favorite").click()
    assert snapshot(other)["favorite"]
    # Multiple pending writes from the stale tab must all be rejected.
    assert not first.evaluate("() => {hint(); hint(); return lastSaved;}")
    assert first.evaluate("snapshot().favorite")
    assert first.evaluate("snapshot().grid") == new["grid"]
    first.locator("#hint").click()
    latest = snapshot(first)
    assert latest["hintsUsed"] == 2 and latest["favorite"]
    assert not other.evaluate("save()")
    other.close()
    # Simulate a broken IndexedDB write. A reload while writes are still broken
    # should retain the pending move, not switch to a different board.
    first.evaluate(
        """() => {store.save = async () => {throw Error('quota');}}"""
    )
    first.locator("#hint").click()
    expect(first.locator("#save-warning")).to_be_visible()
    unsaved = first.evaluate("snapshot()")
    assert unsaved["hintsUsed"] == 3
    first.locator("#new-game").click()
    assert not first.evaluate("lastSaved")
    assert first.evaluate("state.id") == latest["id"]
    assert first.evaluate("!!localStorage.getItem(PuzzleStore.journal)")
    first.add_init_script("""
    document.addEventListener('DOMContentLoaded', () => {
      const save = PuzzleStore.prototype.save;
      PuzzleStore.prototype.save = async function(...args) {
        if (!window.recover) throw Error('quota');
        return save.apply(this, args);
      };
    });""")
    first.reload()
    first.wait_for_function("!busy && state.id")
    expect(first.locator("#save-warning")).to_be_visible()
    assert first.evaluate("snapshot().grid") == unsaved["grid"]
    first.evaluate("window.recover = true")
    first.locator("#retry-save").click()
    expect(first.locator("#save-warning")).to_be_hidden()
    assert snapshot(first)["grid"] == unsaved["grid"]
    assert first.evaluate("store.active().then(g=>g.hintsUsed)") == 3
    assert not first.evaluate("localStorage.getItem(PuzzleStore.journal)")
    ctx.close()
    print("PASS two tabs, queued stale writes, quota failure, reload and retry")


def stored_history(browser, url, errors):
    """Reopen snapshots without regenerating or creating duplicates."""
    ctx = browser.new_context(locale="en")
    page = ctx.new_page()
    watch(page, errors, url)
    page.goto(url)
    wait_for_game(page)
    page.locator('[data-page="challenge"]').click()
    daily = snapshot(page)
    page.locator('[data-page="practice"]').click()
    wait_for_game(page)
    page.evaluate("""() => {
        window.stillPuzzle = () => {throw new Error('Must reopen');};
    }""")
    page.locator('[data-page="challenge"]').click()
    assert snapshot(page)["id"] == daily["id"]
    assert snapshot(page)["original"] == daily["original"]
    page.locator("#calendar-button").click()
    for _ in range(3):
        page.locator("#previous-month").click()
    page.locator("#calendar [data-close]").click()
    assert page.evaluate("store.page('recent').then(items=>items.length)") == 2
    # Create 20 real blank puzzles, then open an item on page two.
    page.locator('[data-page="solve"]').click()
    wait_for_game(page)
    for _ in range(19):
        page.locator("#enter-puzzle").click()
        wait_for_game(page)
    page.locator("#library-button").click()
    expect(page.locator("#puzzles button")).to_have_count(20)
    page.locator("#next-page").click()
    expect(page.locator("#puzzles button")).to_have_count(2)
    expect(page.locator("#next-page")).to_be_disabled()
    page.locator('#puzzles [data-id="' + daily["id"] + '"]').click()
    assert snapshot(page)["id"] == daily["id"]
    # Bad journal and malformed legacy entries must not replace the database.
    page.evaluate("""() => {
        localStorage.setItem(PuzzleStore.journal,
            '{"game":null,"ancestors":[]}');
        localStorage.setItem(STORAGE_KEY, '{');
    }""")
    page.reload()
    assert snapshot(page)["original"] == daily["original"]
    ctx.close()
    print("PASS snapshots, calendar browsing, 22-item paging and bad journal")


def cold_offline(pw, chrome, errors):
    """Relaunch Chromium after the local server is completely shut down."""
    with tempfile.TemporaryDirectory() as profile:

        def launch():
            return pw.chromium.launch_persistent_context(
                profile, executable_path=chrome, headless=True, locale="en"
            )

        with site(prefix="/Sudoku") as url:
            context = launch()
            page = context.pages[0]
            watch(page, errors, url)
            page.goto(url)
            wait_for_game(page)
            expect(page.locator("#offline-status")).to_have_attribute(
                "data-i18n", "offlineReady"
            )
            page.wait_for_function("!!navigator.serviceWorker.controller")
            page.locator('[data-page="challenge"]').click()
            wait_for_game(page)
            page.locator("#hint").click()
            page.locator("#favorite").click()
            game = snapshot(page)
            assert game["favorite"] and game["hintsUsed"] == 1
            context.close()
        # No HTTP server, no network emulation: only persistent caches remain.
        context = launch()
        page = context.pages[0]
        watch(page, errors, url)
        page.goto(url + "?installed=1")
        resumed = snapshot(page)
        for name in ("id", "grid", "favorite", "hintsUsed", "original"):
            assert resumed[name] == game[name], name
        expect(page.locator("#offline-status")).to_have_attribute(
            "data-i18n", "offlineReady"
        )
        page.locator('[data-page="practice"]').click()
        wait_for_game(page)
        page.locator("#new-game").click()
        assert snapshot(page)["id"].startswith("practice:v1:")
        context.close()
    print("PASS cold Chromium restart and new puzzle with origin shut down")


def main():
    """Run each scenario in isolation and fail on any external traffic."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=pathlib.Path)
    parser.add_argument("--batch", action="store_true")
    parser.add_argument(
        "--photos",
        type=pathlib.Path,
        help="Extracted V2 test folder, see docs/SCANNING.md",
    )
    parser.add_argument(
        "--engine",
        choices=("chromium", "firefox", "webkit"),
        default="chromium",
    )
    parser.add_argument(
        "--chrome",
        default=shutil.which("google-chrome") or shutil.which("chromium"),
    )
    args = parser.parse_args()
    if args.output:
        args.output.mkdir(parents=True, exist_ok=True)
    errors = []
    with site(prefix="/Sudoku") as url, sync_playwright() as pw:
        browser = getattr(pw, args.engine).launch(
            executable_path=args.chrome if args.engine == "chromium" else None,
            headless=True,
        )
        print(args.engine, browser.version, flush=True)
        sample = offline_play(browser, url, args, errors)
        migration(browser, url, sample, errors)
        concurrent_edits(browser, url, errors)
        stored_history(browser, url, errors)
        with site(incomplete=True) as incomplete:
            page = browser.new_page()
            watch(page, errors, incomplete)
            page.goto(incomplete)
            wait_for_game(page)
            expect(page.locator("#offline-status")).to_have_attribute(
                "data-i18n", "offlineFailed"
            )
            assert not page.evaluate("!!navigator.serviceWorker.controller")
            print(
                "PASS failed model download is not advertised as offline ready"
            )
            page.close()
        browser.close()
        if args.engine == "chromium":
            cold_offline(pw, args.chrome, errors)
    assert not errors, errors
    print("PASS no external requests or unhandled browser errors")


if __name__ == "__main__":
    main()
