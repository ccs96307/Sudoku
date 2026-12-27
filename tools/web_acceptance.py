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
import shutil
import threading

from playwright.sync_api import expect, sync_playwright


ROOT = pathlib.Path(__file__).resolve().parents[1]


class StaticFiles(http.server.SimpleHTTPRequestHandler):
    """Serve only the public site, including its service worker."""

    def log_message(self, *args):
        if args and len(args) > 1 and str(args[1]) == "404":
            print("Missing static resource:", args)


@contextlib.contextmanager
def site():
    handler = functools.partial(StaticFiles, directory=str(ROOT / "web"))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    worker = threading.Thread(target=server.serve_forever, daemon=True)
    worker.start()
    try:
        yield f"http://127.0.0.1:{server.server_port}/"
    finally:
        server.shutdown()
        server.server_close()
        worker.join()


def watch(page, errors, url):
    page.set_default_timeout(7500)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on("request", lambda request: errors.append(request.url)
            if not request.url.startswith((url, "blob:", "data:")) else None)


def wait_for_game(page):
    page.wait_for_function("state.id && !busy")
    expect(page.locator("#board .cell")).to_have_count(81)
    assert page.evaluate("lastSaved")


def snapshot(page):
    wait_for_game(page)
    return page.evaluate("snapshot()")


def shoot(page, out, name):
    if out:
        page.wait_for_timeout(450)
        page.screenshot(path=out / (name + ".png"), full_page=True)


def offline_play(browser, url, args, errors):
    """Exercise the installed shell, local midnight, recovery and mode changes."""
    ctx = browser.new_context(locale="zh-TW", timezone_id="Asia/Taipei",
                              reduced_motion="reduce",
                              viewport={"width": 390, "height": 844})
    page = ctx.new_page()
    watch(page, errors, url)
    page.clock.set_fixed_time("2028-02-29T15:59:58Z")
    page.goto(url)
    practice = snapshot(page)
    expect(page.locator("#offline-status")).to_have_attribute("data-i18n", "offlineReady")
    page.evaluate("navigator.serviceWorker.ready.then(() => true)")
    page.wait_for_function("navigator.serviceWorker.controller !== null")
    ctx.set_offline(True)
    page.reload()
    assert snapshot(page)["id"] == practice["id"]
    assert practice["kind"] == "practice"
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
        "data-status", "playing")
    page.locator('[data-date="2028-02-29"]').click()
    assert snapshot(page)["grid"] == february["grid"]
    page.locator("#solve").click()
    assert snapshot(page)["status"] == "revealed"
    page.reload()
    assert snapshot(page)["status"] == "revealed"
    page.locator("#calendar-button").click()
    expect(page.locator('[data-date="2028-02-29"]')).to_have_attribute(
        "data-status", "revealed")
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
        "data-status", "completed")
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
    assert not any(sum(snapshot(page)["grid"], []))
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(page.evaluate("t('manualEmpty')"))
    page.keyboard.press("7")
    page.keyboard.press("ArrowRight")
    page.keyboard.press("7")
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(page.evaluate("t('manualConflict')"))
    page.locator("#erase").click()
    page.locator("#solve").click()
    expect(page.locator("#status")).to_have_text(page.evaluate("t('manualMultiple')"))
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
    assert snapshot(page)["customPuzzle"]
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
    print("PASS offline: leap-day rollover, independent levels, hints, normal finish, "
          "reveal/undo, notes, favorite, solver and all practice difficulties")
    page.locator("#language-button").click()
    expect(page.locator("html")).to_have_attribute("lang", "en")
    page.locator("#settings-button").click()
    expect(page.locator(".palette-card")).to_have_count(20)
    page.locator(".palette-card").nth(3).click()
    page.locator(".settings-done").click()
    theme = page.evaluate("preferences.theme")
    assert theme == page.locator(".palette-card").nth(3).get_attribute("data-theme")
    page.locator("#settings-button").click()
    page.locator(".palette-card").nth(4).click()
    page.keyboard.press("Escape")
    expect(page.locator("#settings-dialog")).not_to_be_visible()
    assert page.evaluate("preferences.theme") == theme
    page.reload()
    assert snapshot(page)["id"] == generated["id"]
    assert page.evaluate("preferences.theme") == theme
    expect(page.locator("html")).to_have_attribute("lang", "en")
    for width, height in [(320, 650), (360, 740), (390, 844), (768, 1024),
                          (1024, 768), (1440, 980)]:
        page.set_viewport_size({"width": width, "height": height})
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        board = page.locator("#board").bounding_box()
        assert abs(board["width"] - board["height"]) < 2
        assert page.locator("#solve").bounding_box()["x"] >= 0
        if width in (390, 1440):
            shoot(page, args.output, f"web-practice-{width}")
    if args.photos:
        test_scan(page, args.photos, args.output)
        if args.batch:
            batch_scan(page, args.photos, args.output)
    print("PASS preferences, preview/cancel, bilingual reload and 6 viewport sizes")
    ctx.close()
    return practice


def batch_scan(page, folder, output):
    """Measure the production decoder and Worker, not just the VM pipeline."""
    records = []
    for file in sorted(folder.glob("*.jpg")):
        page.locator("#scan").click()
        page.locator("#photo-file").set_input_files(file)
        page.wait_for_function("""!document.querySelector('#scan-review').hidden ||
            !document.querySelector('#scan-crop').hidden ||
            document.querySelector('#scan-message').textContent===t('scanError')""")
        expected = "".join(" ".join(
            file.with_suffix(".dat").read_text().splitlines()[2:]).split())
        row = {"file": file.name, "expected": expected, "digits": None}
        if page.locator("#scan-review").is_visible():
            row.update(page.evaluate("""() => {
              const cells = [...document.querySelectorAll('#review-board button')];
              const errors = name => cells.flatMap((c,i)=>c.classList.contains(name)?[i]:[]);
              return {
                digits: cells.map(c=>Number(c.textContent)||0).join(''),
                uncertain: errors('uncertain'), conflicts: errors('bad')
              };
            }"""))
        records.append(row)
        page.locator("#scanner [data-close]").click()
    if output:
        (output / "browser-ocr.ndjson").write_text(
            "".join(json.dumps(r) + "\n" for r in records))
    exact = sum(r["expected"] == r["digits"] for r in records)
    located = sum(bool(r["digits"]) for r in records)
    print(f"Web OCR: {located}/{len(records)} located, {exact} exact")
    assert len(records) == 40 and located >= 39 and exact >= 32


def test_scan(page, folder, output):
    """Run the real worker on a paper photograph with networking disabled."""
    page.set_viewport_size({"width": 390, "height": 844})
    page.locator('[data-page="solve"]').click()
    previous = snapshot(page)
    page.locator("#scan").click()
    page.locator("#photo-file").set_input_files(folder / "image25.jpg")
    expect(page.locator("#scan-review")).to_be_visible()
    page.locator("#compare-photo").click()
    expect(page.locator("#scan-image")).to_be_visible()
    page.locator("#compare-photo").click()
    page.locator("#crop-again").click()
    expect(page.locator("#outline")).to_be_visible()
    page.locator("#crop-done").click()
    expect(page.locator("#scan-review")).to_be_visible()
    page.locator("#scanner [data-close]").click()
    assert snapshot(page)["id"] == previous["id"]
    page.locator("#scan").click()
    page.locator("#camera").set_input_files(folder / "image25.jpg")
    expect(page.locator("#review-board button")).to_have_count(81)
    expected = "".join(" ".join(
        (folder / "image25.dat").read_text().splitlines()[2:]).split())
    values = page.locator("#review-board button").all_text_contents()
    wrong = [i for i, n in enumerate(values)
             if (n if n.isdigit() else "0") != expected[i]]
    assert len(wrong) <= 2, wrong
    for index in wrong:
        number = int(expected[index])
        if number:
            page.locator("#brushes button").nth(number - 1).click()
        else:
            page.locator("#erase-scan").click()
        page.locator("#review-board button").nth(index).click()
    page.locator("#erase-scan").click()
    page.locator("#review-board button").first.click()
    page.locator("#undo-scan").click()
    shoot(page, output, "web-scan")
    page.locator("#solve-scan").click()
    page.wait_for_function("state.kind === 'photo' && isSolved()")
    solved = snapshot(page)
    assert solved["kind"] == "photo" and solved["status"] == "revealed"
    assert "".join(map(str, sum(solved["original"], []))) == expected
    page.reload()
    wait_for_game(page)
    page.locator("#undo").click()
    assert snapshot(page)["grid"] == solved["original"]
    print("PASS offline Web Worker: photo, corners, cancel, compare, "
          f"correct {len(wrong)} cells, solve, reload and undo")


def migration(browser, url, practice, errors):
    ctx = browser.new_context(locale="en")
    page = ctx.new_page()
    watch(page, errors, url)
    saved = {k: practice[k] for k in ("grid", "givens", "solution", "selected",
                                    "notes", "difficulty", "savedAt")}
    saved["seconds"] = 240
    page.add_init_script("localStorage.setItem('still-sudoku-v1', " +
                         repr(json.dumps(saved)) + ")")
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


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=pathlib.Path)
    parser.add_argument("--batch", action="store_true")
    parser.add_argument("--photos", type=pathlib.Path,
                        help="Extracted V2 test folder, see docs/SCANNING.md")
    parser.add_argument("--chrome", default=shutil.which("google-chrome") or
                        shutil.which("chromium"))
    args = parser.parse_args()
    if args.output:
        args.output.mkdir(parents=True, exist_ok=True)
    errors = []
    with site() as url, sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=args.chrome, headless=True)
        print("Chromium", browser.version)
        sample = offline_play(browser, url, args, errors)
        migration(browser, url, sample, errors)
        browser.close()
    assert not errors, errors
    print("PASS no external requests or unhandled browser errors")


if __name__ == "__main__":
    main()
