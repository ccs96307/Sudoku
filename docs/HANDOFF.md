# Still Sudoku · 封存及交接

> 本文記錄 Android 與 Web 的原始封存；iOS 簽署、TestFlight 和模擬器測試見 [iOS 交接](IOS.md)。

**發行識別**：1.0.0（Android versionCode 2），package `io.github.ccs96307.stillsudoku`，每日協定 `v1`，SQLite / IndexedDB schema 1。Android APK 和 AAB 由 `d559b971a04fbf0543dd1c3215a3e77795f962ac` 的乾淨 `flutter_app/` 封存建置；後續該目錄只更新了說明文件與防止測試用 SQLite 混入 Release 的 Gradle 排除規則，沒有更動遊戲程式或資產。靜態網站直接取自同一交付版的 `web/`，不需雲端金鑰。

## 先做這三件事

1. **私下備份簽署資料**：原始簽署主機上的 `~/.android/still-sudoku/` 有 `upload.p12` 和 `key.properties`。兩者均需安全備份，分開保管密碼與私鑰，不要寄給玩家、加入 Git、公開雲端或上傳到議題。交付 ZIP **刻意不包含**它們。請自行核對備份能讀取；這不是已完成的備份。
2. **檢查發行檔**：解開交付包，在包含 `SHA256SUMS` 的目錄執行 `sha256sum -c SHA256SUMS`。使用 APK 直接安裝、AAB 做商店測試。沒有 Android 裝置時可把 Web ZIP 解壓至空目錄，執行 `uv run --no-project python -m http.server 8000 --bind 127.0.0.1`，瀏覽 [本機網站](http://127.0.0.1:8000/)。
3. **完成外部待辦**：依 [商店清單](STORE.md) 確認帳號及聯絡資訊、公開政策網址、測試軌、審核。發布管道暫停不影響已安裝 Android App 的發題或解題。

## 拿到哪些檔案

| 交付內容 | 用途 |
|---|---|
| `Still-Sudoku-1.0.0.apk` | 可直接安裝的通用正式版，Android API 24+，arm64-v8a、armeabi-v7a、x86_64。 |
| `Still-Sudoku-1.0.0.aab` | 已用本機上傳金鑰簽署，供 Play Console 測試及發行。不是可直接安裝的 APK。 |
| `Still-Sudoku-1.0.0-source.zip` | Git 快照，含鎖檔、模型、測試、靜態網站及文件；不包含建置快取與私鑰。 |
| `Still-Sudoku-1.0.0-web.zip` | 只含可部署的 18 個網站檔案，`index.html` 與 `sw.js` 位於 ZIP 根目錄。 |
| `Still-Sudoku-1.0.0-handoff.zip` | 說明、商店圖文、上架清單、測試記錄及公開政策檔。 |
| `Still-Sudoku-photo-demo.mp4`、`Still-Sudoku-scan-example.png` | 繁中拍照操作錄影、可印或從相簿選取的自製每日困難題。影片為模擬相機，題目 ID 是 `daily:v1:2026-12-28:hard`。 |
| `SHA256SUMS` | 外層主要檔案的 SHA-256；雜湊用於查核完整性，不取代對簽署憑證的核對。 |

## 維護地圖

| 位置 | 責任 |
|---|---|
| `flutter_app/lib/sudoku_engine.dart` | 既有格子驗證、候選數、求解及計數。 |
| `flutter_app/lib/generator/` | `random.dart` 固定亂數協定；`search.dart` 遮罩搜尋；`rating.dart` 解法分級；`generator.dart` 組題。 |
| `flutter_app/lib/storage/` | immutable 題目身分、SQLite 原子寫入、舊單槽匯入、狀態、歷史分頁。 |
| `flutter_app/lib/sudoku_app.dart`、`ui/` | 畫面、時鐘、生命週期、模式切換、日曆、題目庫、雙語與設定。 |
| `flutter_app/lib/puzzle_scanner.dart`、`scan/`、`assets/digits.bin` | 相機 / 相簿、失去程序後取回、裁切、定位、特徵、分類與對照。拍攝本身不觸發求解。 |
| `flutter_app/tool/web_engine.dart`、`web_scan.dart` | 共用 Dart 演算法進入點，輸出到靜態 `generator.js` 與 `recognizer.js`，不手改產物。 |
| `web/app.js`、`storage.js`、`library.js`、`scan.js`、`scan-worker.js` | 網頁 UI、儲存、日曆、影像解碼、校正及背景 Worker。 |
| `web/sw.js`、`manifest.webmanifest`、`privacy.html`、`notices.txt` | 靜態離線安裝、品牌、政策及署名；App 內另有離線政策。 |
| `tools/` | Node 交叉驗證及網站檢查、Python 重訓、照片統計、瀏覽器驗收、Release 檢查、製作商店圖片與首次金鑰建立。 |
| `firebase/`、`sudoku/` | 分別為已退役的雲端原型、暫停開發的 PySide6 版。不得隨 Web 包部署。 |

## 生成協定 v1：任何改動都要先測相容性

- 本地年月日取自裝置時鐘，不向伺服器校時。用 ASCII `daily:v1:YYYY-MM-DD:level` 作為穩定 ID **和**雜湊輸入；難度固定小寫 `easy`、`medium`、`hard`、`expert`，與畫面語言無關。
- FNV-1a 32 位元，初值 `0x811c9dc5`。先 XOR 一個位元組，再以 `(v * 403 + (v << 24)) & 0xffffffff` 乘常數，避免 JS 浮點精度差異。PRNG 是 xorshift32，依序 `<<13`、`>>>17`、`<<5`，零種子換成 `0x6d2b79f5`；洗牌使用固定方向的 Fisher–Yates。用途是可重播遊戲，不用於金鑰。
- 日題與練習共用同一組題函式。練習 ID 為 `practice:v1:96位元隨機值的24位十六進位字串:level`；只在取得新 ID 時使用平台隨機來源，不依賴跨語言 Random 一致。ID 固定後可重播。
- 先以最少候選格優先的回溯法建完整解，再依序試移除線索。每次以最多兩組解為上限計數，非唯一就放回。線索數大於 38 只跳過過滿的候選盤；**難度取決於可解完它的最低技巧組**：
  - 簡單：唯一候選數。
  - 中等：還需要隱性單數。
  - 困難：還需要區塊排除（pointing / claiming）或裸數對。
  - 專家：本版技巧組停滯，需更進階邏輯或分支；不表示已證明人類一定要猜。
- 每次最多嘗試 16 個完整盤。找不到指定分級時，從該級四個自製基盤按種子取用並置換數字，仍需重新通過唯一解與分級驗證。這不是一張 4,096 日固定題表，**沒有 11 年到期或輪替規則**。有限的數獨盤與 32 位元種子可能重複；承諾同一 ID 一致，不承諾不同日期永不重題。
- 未來若改變規則、選格順序、亂數消耗或評級法，須保留 v1 程式、黃金題及切換日期，新增 v2 而不是覆寫 v1。對已開啟的日期先用 `(day, level)` 找舊快照，不能只查最新版本 ID。對未開啟的過去日期按原版本重建。

## 存檔及相容性

- Android：私有 `still-sudoku.db`，`games` 保存原盤、ID、類型、版本、狀態、收藏、秒數及 JSON payload；`settings` 保存目前題目、偏好與遷移記號。交易內更新可變欄位與 active，不改原盤或日期。日曆只查該月摘要，題庫每頁 20 題。支援同一套件的舊 SharedPreferences 鍵 `still_sudoku_state_v1` 一次性遷移；不是跨套件搬移。
- Web：同源 IndexedDB `still-sudoku-offline` 的 `games`、`listing`、`settings`，localStorage 寫前紀錄 `still-sudoku-pending-v2`。檢查 revision，拒絕舊分頁覆蓋較新進度；儲存失敗會顯示重試。原單槽 `still-sudoku-v1` 僅用作遷移。不同網址來源或瀏覽器有不同的資料區。
- 只建已開啟的盤，沒有預先灌入完整題庫。編輯、收藏、換題、背景及遊玩中每 5 秒進行存檔；非正常斷電可能失去最後尚未落盤的時間或變更。一般復原堆疊保留本次遊戲最近 80 步；解答前另存快照以便重啟後復原。揭答記為 `revealed`，不用於自行完成統計。
- 掃描的 `original` 是**首次辨識值**，不一定正確。未求解前是可編輯的 `grid`，不鎖定 OCR 線索，`givens` 和 `solution` 為空盤。校正及低信心格索引一起存檔。按 Solve 才檢驗當前盤，成功後以校正值作為 `givens`。圖檔和路徑不入資料庫，切題或重啟後不再顯示原圖。
- 無伺服器、無備援同步。舊 Firebase 資料不會自動匯回，也未變更或刪除任何既有遠端資料。舊版本與資料問題先在副本調查；不要刪除使用者資料或以清空資料庫代替遷移。

## 建置與重現

驗收工具鏈：Flutter 3.38.5、Dart 3.10.4、JDK 17、Android SDK 36、AGP 8.11.1、Gradle 8.14、Kotlin 2.4.0、Node 22.22.1、uv 0.13.10。執行遊戲不需這些工具；**在新機器建置**則需安裝 SDK、Gradle 與鎖定依賴，首次取得依賴可能需連線。

先在正常工作目錄做 [完整驗收](VALIDATION.md)。最終打包用乾淨封存，正式包使用 Android 平台 SQLite。Gradle 另在 release 變體排除測試用的獨立 `libsqlite3.so`，已用帶有測試殘留檔的目錄重建 APK、AAB 驗證。不要在打包副本先跑測試，也不要在測試後加 `--no-pub` 跳過發行依賴更新，以免誤用含有整合測試外掛的舊登錄檔。以下由 Git 根目錄執行，若只有 source ZIP，改用未跑測試的解壓目錄：

```bash
set -e
root=$PWD
stage=$(mktemp -d)
git archive HEAD flutter_app | tar -xf - -C "$stage"
cd "$stage/flutter_app"
flutter pub get
flutter build apk --release
flutter build appbundle --release
apk=$PWD/build/app/outputs/flutter-apk/app-release.apk
aab=$PWD/build/app/outputs/bundle/release/app-release.aab
cd "$root"
uv run --no-project tools/check_release.py "$apk" "$aab"
bt="${ANDROID_HOME}/build-tools/35.0.0"
"$bt/apksigner" verify --verbose --print-certs "$apk"
"$bt/zipalign" -P 16 -c -v 4 "$apk"
"$bt/aapt" dump permissions "$apk"
jarsigner -verify "$aab"
keytool -printcert -jarfile "$aab"
```

- 先把 `JAVA_HOME`、`ANDROID_HOME`、Flutter/Dart 及 JDK 的 PATH 設好。檢查腳本需要 GNU `readelf`。範例使用本次檢查的 Build Tools 35.0.0；編譯與 target 為 36。若已安裝 [bundletool](https://developer.android.com/tools/bundletool)，在同一 shell 再跑 `java -jar "$BUNDLETOOL_JAR" validate --bundle="$aab"`，環境變數指向當地 JAR，本次用 1.18.3。可在專用裝置以 `build-apks`、`install-apks` 驗證實際拆分檔；簽署時用安全的密碼輸入，不要把密碼寫入指令列或紀錄。
- 簽署設定預設在 `~/.android/still-sudoku/key.properties`；也可設定 `STILL_SUDOKU_SIGNING_FILE` 為其絕對路徑。換機後修正 `storeFile` 的絕對位置，保護兩個檔案為 0600、目錄 0700。**只有建立全新產品身分時**才用 `uv run --no-project tools/init_android_signing.py`，不可為更新本產品而重建金鑰。
- 本地 APK 與上傳 AAB 憑證 SHA-256：`4ee243f4f036c22683be15808d8a28c930e5c5fe88d5558b6937fb58733af700`。本機上傳金鑰與 Play 分發用 App Signing 金鑰不一定相同，請留存 Play 指紋及選擇紀錄。[官方簽署文件](https://developer.android.com/studio/publish/app-signing)
- 未來更新沿用套件、簽署身分、資料庫與原盤協定，遞增 versionCode。備份每次發行的原始碼、鎖檔、驗證摘要、上傳檔及其雜湊，保留 AAB 中的 mapping 和符號。回滾邏輯時仍以較高版號發布已知可用程式，先確認能讀新版資料，**不要降版清資料**。

### 重新產生 Web 共用引擎

日常啟動網站不需執行。從根目錄：

```bash
set -e
cd flutter_app
flutter pub get
mkdir -p build/shared
dart compile js -O2 --no-source-maps tool/web_engine.dart -o build/shared/generator.js
dart compile js -O2 --no-source-maps tool/web_scan.dart -o build/shared/recognizer.js
cp build/shared/generator.js build/shared/recognizer.js assets/digits.bin ../web/
cd ..
node tools/check_site.cjs
```

只複製這三個檔案，不複製含本地路徑的 `.deps`。任一網站資產更改都要遞增 `sw.js` 的快取代號並更新 SHELL 清單；要連同隱私頁、圖示、Worker 及權重一起部署。不要手改生成的 JS。用 [跨平台驗收指令](VALIDATION.md) 核對後提交。未完整下載資產時不應顯示已可離線。

## GitHub Pages 與封存

1. [Pages 設定](https://github.com/ccs96307/Sudoku/settings/pages) 選 **GitHub Actions**；[環境設定](https://github.com/ccs96307/Sudoku/settings/environments) → `github-pages` → Deployment branches and tags，只允許預定的 `main` 分支。不要停用整個保護規則。舊站獨限 `master` 時，`main` 能打包但會被擋在部署階段。[環境保護文件](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)
2. [執行 Pages 工作流程](https://github.com/ccs96307/Sudoku/actions/workflows/pages.yml) 的 **Run workflow → main**，或重跑最新一次完整流程。流程先以 Node 檢查再只上傳 `web/`。網站沒有後端，不發布 `.git`、`firebase/`、測試資料或私鑰。[自訂 Pages 工作流程](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
3. 確認 [首頁](https://ccs96307.github.io/Sudoku/) 及 [雙語政策](https://ccs96307.github.io/Sudoku/privacy.html) 無登入即可讀取；從首頁確認可離線、斷網重整、拍照測試。若由舊版更新，關閉所有舊分頁再重開，勿清除網站資料。
4. 確定工作流程及部署不再引用 `master`，再檢查 `git fetch origin`、`git merge-base --is-ancestor origin/master origin/main` 成功後，依專案所有者決定刪除舊分支。公開頁面未驗證前先保留該分支。實際發布狀態看交接包 `verification/WORKFLOW.txt`，不要把此處列出的預定網址當成已上線。

## 一分鐘冒煙測試

在儲存庫根目錄、有 Node 與 uv 時：

```bash
node tools/check_site.cjs
uv run --no-project python -m http.server 8000 --bind 127.0.0.1 --directory web
```

開 [本機解題器](http://127.0.0.1:8000/#solve) → 拍照辨識 → 選擇交付包的範例 PNG → 確認第一行第二格可清除並再次點格補回 4 → 一鍵解題 → 復原。結果應為原盤，不是空白盤。
