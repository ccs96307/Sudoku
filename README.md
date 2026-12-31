# Still Sudoku

離線數獨，支援 **iOS（TestFlight 內部測試）**、**Android** 與 **Web / PWA**，介面可切換繁體中文及 English。每日挑戰、自由練習、解題器各有自己的頁面。**不用登入，沒有排行、廣告、雲端同步或後端。**

## 從照片解題

1. 選 **解題器 → 拍照辨識 → 拍攝題目**，也可以從相簿選圖。拍入一個印刷盤的完整四角。
2. 辨識成功就會把題目數字直接填入對應格，空格留空。**不用再按匯入，也不會自動顯示答案。**
3. 按 **對照原圖** 檢查。黃色或 `?` 是待核對的格子，紅色表示衝突。選任何格子，按數字覆寫或補字、按「清除」刪掉誤讀；可按「復原」。有需要可重裁或重拍。
4. 確認後才按 **一鍵解題 / Solve**。會檢查唯一解，無解、多解或衝突時保留可編輯的盤。解題後按「復原」可回到校正過的題目。

原圖只在本次核對時可用，不寫進題庫；重啟後保留數字、進度和待核對標記。沒有照片時，選 **空白盤** 手動輸入即可。詳見 [拍照流程、模型來源和實測限制](docs/SCANNING.md)。

## 遊玩與存檔

- **每日挑戰**：按裝置本地日期，每天四個難度各一題。從日曆選擇日期及難度；只翻日曆不會建立新題。跨午夜不會替換正在玩的盤。
- **自由練習**：依難度不限次數產生新題。題目以求解技巧分級，不以空格數決定。
- **我的題目**：從最近、進行中、已完成及收藏繼續。自動記錄時間、筆記、提示與進度。看過解答的盤不冒充自行完成。
- **操作**：快速填數預設先選數字再點格；關閉後先點格再按數字。照片校正可直接點格修正。設定有 20 種配色可即時預覽；取消還原、確認保存。
- **資料在當前裝置內**：Android 與 iOS 使用 SQLite；網站用 IndexedDB。相同日期、難度和生成版本會有相同的盤，但進度不跨裝置。解除安裝、清除 App / 網站資料，或瀏覽器回收空間，都可能使紀錄消失。

## 使用

### iPhone / iPad

先安裝 [Apple TestFlight](https://apps.apple.com/app/testflight/id899247664)，在裝置上開啟受邀信箱中的 Still Sudoku 邀請，選 **View in TestFlight → 接受 → 安裝**。這是受邀內部測試，不是公開商店版本。更新請直接在 TestFlight 按「更新」，不要先刪除 App。詳見 [iOS 測試與發行流程](docs/IOS.md)。

### Android

發行包的 `Still-Sudoku-1.0.0.apk` 可直接安裝在 Android 7.0 以上支援的裝置。首次啟動也可離線。**AAB 是上傳 Google Play 用的，不能當 APK 點開安裝。** 本次正式版的套件為 `io.github.ccs96307.stillsudoku`；舊測試版是另一個套件，不會讀取彼此的存檔。

從原始碼執行：

```bash
cd flutter_app
flutter pub get
flutter devices
flutter run
```

這是開發版。多台裝置時指定 `-d`，請勿在有重要舊測試存檔的裝置上覆裝 debug 版。見 [Android 建置及測試](flutter_app/README.md)。

### Web

所有執行檔都在 `web/`，不需 npm、API 金鑰或額外建置。儲存庫根目錄執行：

```bash
node tools/check_site.cjs
uv run --no-project python -m http.server 8000 --bind 127.0.0.1 --directory web
```

開啟 [http://127.0.0.1:8000/](http://127.0.0.1:8000/)。等頁尾顯示「可離線使用」或 **READY OFFLINE** 再斷線，使用相同瀏覽器、網址和連接埠重新開啟。瀏覽器需要支援 Service Worker、IndexedDB 與儲存空間；使用 HTTPS 或本機回環位址，直接開 `file://` 不能建立離線快取。網頁相機是否直接開啟由瀏覽器決定，也可選圖。

### English quick start

Open **Solver → Scan photo → Take a photo / Choose a photo**. Printed digits fill the editable board in place. Compare with **View photo**, select any cell to replace or erase a clue, then choose **Solve**. **Undo** restores your corrections. Daily puzzles, practice, history and favorites work without an account. For the internal iOS beta, open your invitation on your iPhone or iPad and install with [TestFlight](https://testflight.apple.com/). The game runs offline on Android and iOS; for the website, wait for **READY OFFLINE** before disconnecting. Saves are local to one installation or browser origin.

## 交接與驗收

- [1.0.0 發布說明](docs/RELEASE_NOTES.md) · [驗收結果與重測](docs/VALIDATION.md)
- [生成協定、資料格式、建置簽署、Pages 與封存](docs/HANDOFF.md)
- [商店素材、政策檢查與獨立待辦](docs/STORE.md) · [隱私權政策](web/privacy.html)

PySide6 桌面版暫停功能更新，仍可在根目錄用 `uv sync --locked`、`uv run --locked python main.py` 啟動；不在這次 Android / Web 一致性承諾範圍內。舊 Firebase 實驗只封存在 `firebase/`，**不應部署**，也不是 App 或網站的依賴。
