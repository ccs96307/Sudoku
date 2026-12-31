# Still Sudoku 1.0.0+2 · 驗收記錄

驗收日期：2026-12-28（Asia/Taipei）。下列「已驗證」限表中列出的程式、資料集與環境；不是所有相機、作業系統或未來日期的統計保證。商店驗證、公開網址與實機人工驗收分開追蹤。

後續的 [iOS 1.0.0 (1) 驗收紀錄](IOS.md) 獨立於以下 Android / Web 封存。

## 驗收矩陣

| 項目 | 已執行、通過的檢查 | 證據位置（隨交付包） |
|---|---|---|
| Android 建置 | Flutter analyze 無問題；26 項單元 / widget / 本機儲存測試、1 項 Android SQLite 整合流程通過。涵蓋 320×568 到 800×1280、兩種語言、放大字體、20 主題選取格對比。 | `verification/analysis-direct.log`、`direct-tests.log`、`direct-integration.log` |
| 離線正式版 | Android 7.0 / 15 / 16（API 24 / 35 / 36）專用 x86_64 模擬器，飛航模式、無預設網路；API 35 全新安裝 APK，API 24、36 用最終 AAB 拆分安裝，已比對裝置上所有 APK 的內容雜湊。 | `verification/offline-avds.json`、`api35-airplane-install.log` |
| 實體裝置 | OPD2415、Android 15、arm64。保留舊測試套件，正式版從 build 1 使用同簽章 `adb install -r` 升至 2。已讀回實機 APK 的 SHA-256，比對交付檔一致。**安全鎖仍在，未在此實機操作相機或驗證觸控。** | `verification/physical-device.txt` |
| 本地午夜 | Android 15 設定台北 2026-12-28 23:59，讓時鐘跨入 12/29。保留原盤，背景後強制停止再啟動，另開當天題，再由日曆回原題。提示、筆記 5、收藏及盤面未變；四次計時 00:13 → 00:26 → 00:37 → 00:44。復原模擬器時間後繼續用數字鍵填完 42 格，日曆標記完成。 | `verification/ui-checks.log`、`complete-day.log` |
| 產生器 | 16,384 每日題 + 2,048 練習題 = **18,432** 題。原求解器驗證唯一解、答案相同、ID 重播、獨立技巧分級，Dart VM 與 Web JavaScript 結果逐項相符。 | `verification/daily-4096*.log`、`practice-512*.log` |
| 拍照 | 40 張原始印刷題測試照片，每份資料先量辨識再依真值修正。Android API 36 以相簿實際點按；Chromium、Firefox、WebKit 各自走 Web Worker、相同可編輯盤及 Solve。初始 **40/40 定位，36/40 零誤差，39/40 至多一格**。6 個錯格皆被標記；校正後 40/40 解答一致。 | `verification/ocr-*.log`、`ui-checks.log`；詳見 [掃描實測](SCANNING.md) |
| 中斷與復原 | API 35 系統相機前景時終止背景遊戲，按快門確認後新程序取回、直接填盤。另測比對與取消裁切；API 36 重裁成功。API 24 待校正的漏字和標記重啟仍在、照片不存檔、可修改再 Solve。 | `verification/ui-checks.log` |
| Web | Chromium 158.0.8127.88、Firefox 162.0.1、WebKit 27.2；模擬 GitHub Pages 的 `/Sudoku/` 子路徑。離線跨閏日 2028-02-29 → 03-01、恢復、完整通關、重開後復原解答及未改過的辨識提醒、手輸空盤／衝突／多解／無解、主題和語言、歷史分頁、同時分頁寫入、儲存失敗重試、模型下載中斷皆通過。Chromium 完全結束後關閉來源伺服器重開，仍能續玩、開新題。 | `verification/*-final.log`、`site.log` |
| 發行檔 | APK v2 簽章、16 KiB ZIP 對齊、AAB 結構與簽章、三種 ABI 共 9 個原生函式庫逐一比對、ELF LOAD 對齊、模型同檔。沒有 INTERNET 權限或簽署私鑰。另測在先前跑過測試、含獨立 SQLite 測試程式庫的工作目錄重建時，Release 會排除此庫。 | `verification/apksigner.log`、`zipalign.log`、`bundle-*.log`、`elf.log`、`permissions.log` |

Web 額外以 image25 重現一個細節：揭答後重整再復原，原本未編輯的低信心標記會消失。已修正；重整後不在答案上顯示提醒，復原回原盤才顯示，並再重整一次確認狀態。

測試器以相簿縮圖選圖，曾選到其他照片或測試程序被中斷；續測以原始檔名去重，僅對應正確測試照片與標註的 40 組列入。這是同一組 40 張跨執行環境重測，**不是 200 張獨立照片**。示範影片是正式 APK 搭配模擬相機和自行生成的題目，不用測試照片做宣傳。

## 題目一致性：重現指令

從根目錄執行。Dart 使用已鎖定的 Flutter 專案，Node 僅用標準函式庫。快速冒煙可先把兩個數量改為 2。完整測試寫入暫存目錄，**不要把產生出的題庫發布**。

```bash
set -e
out=$(mktemp -d)
(
  cd flutter_app
  flutter pub get
  flutter analyze
  flutter test --reporter expanded
  dart tool/verify_daily.dart 4096 > "$out/daily.ndjson"
  dart tool/verify_daily.dart 512 --practice > "$out/practice.ndjson"
)
for sample in daily practice; do
  node tools/compare_daily.cjs < "$out/$sample.ndjson"
  node tools/audit_daily.cjs < "$out/$sample.ndjson"
done
sha256sum "$out/daily.ndjson"
```

- 每日樣本：2024-01-01 至 2035-03-19，4,096 天 × 4 級，不重複盤面。兩次輸出的 SHA-256 都是 `b8f44434ace12b0ff01540f1b4c605f1bae45f4b8b9aab9c804b55982ac67460`（LF）。其中困難 65 題走後備，其他 0。
- 練習樣本：512 × 4 級，困難 10 題走後備。每次新產生的練習 ID 會變，以輸出裡的 ID 重播，不比較兩次隨機抽樣的檔案雜湊。
- Dart 每個 ID 重播，重新計數並獨立解題。Node 比對 ID、版本、難度、題目、答案及後備欄位。另以集合版候選數演算法重做技巧分級；四級均通過，故不是只比兩個語言的字串。測試區間**不是**供題期限。

## 操作重測

1. 用未存放重要資料的測試機，在飛航模式安裝正式 APK。開始練習，填數、開筆記、按提示、收藏；切至背景再強制停止。重啟確認可以接續，不要清除資料。
2. 開啟今日題，跨過當地午夜。先核對舊盤仍在，從日曆打開新的「今天」，再返回昨天。以手動填完與「一鍵解題」各做一次，檢查完成與已看解答分開。
3. 照片練習：用交付包的 `Still-Sudoku-scan-example.png`，或列印後以手機直拍。確認**第 1 行第 2 格為 4、第 1 格為空**；清除 4、再點同一格補回 4、按 Solve，第一行須為 `948361725`。復原應回到剛校正的盤，切換到其他題目仍保留進度。
4. 用乾淨測試環境執行 [Android 整合測試](../flutter_app/README.md)；瀏覽器範例：

```bash
node tools/check_site.cjs
uv run --no-project --with playwright python -m playwright install chromium firefox webkit
for engine in chromium firefox webkit; do
  uv run --no-project --with playwright python tools/web_acceptance.py --engine "$engine"
done
uv run --locked python -m unittest discover -s tests -v
```

不傳 `--photos` 只跑非照片流程。完整影像重測需 [下載並核對測試資料](SCANNING.md)。桌面舊引擎 5 測試通過，不代表桌面有本次功能。

## 還不能由這些測試推論的事項

- WebKit 無頭測試不是 iPhone Safari 及實體鏡頭測試。瀏覽器首次安裝需要連到來源；離線快取可能受儲存政策回收。
- Android 16 測試系統為 `google_apis_ps16k`，`getconf PAGE_SIZE` 回 16384，模擬器底層 `smaps` 仍報 4 KiB；並非實體 16 KiB ARM 核心驗證。已另外檢查 ELF 和打包對齊。
- `jarsigner -verify` 結果為 `jar verified`，同時有自簽、無時間戳、POSIX 與串流讀取 manifest 順序警告。另用 JDK JarFile 完整讀取 META-INF 外 523 筆內容，比對 APK 憑證；bundletool 驗證及拆分實裝通過。仍以 Play Console 上傳檢查為準。
- `verification/build1-*` 若保留，為前一個候選版的補充記錄；本版判定以 build 2 的檔案為準。上架與網站外部設定依 [商店檢查單](STORE.md) 分開辦理。
