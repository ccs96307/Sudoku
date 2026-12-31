# Still Sudoku 1.0.0 · 發行說明

**Android 1.0.0+2、靜態 Web / PWA · 2026-12-28（台北）**

本版是離線封存候選版，已產生簽署檔，不代表已上架或已取得審核核准。這一版取代早期的 Android build 1。

## 玩家看得到的變更

- **拍完直接填盤**：在解題器拍攝或選取印刷數獨，數字會依所在位置填進解題器，空白格不補答案。所有辨識格都能改。黃格或問號提醒核對，紅格標記衝突。用「對照原圖」檢查，再按「一鍵解題」。解題前不必按匯入、不會自動揭答。
- **每天四題**：裝置本地日期的簡單、中等、困難、專家各一題。可從日曆玩以前的題目；午夜過後保留正在玩的盤。
- **不限次練習**：依求解技巧分級，每題檢查唯一解。相同每日日期、版本及難度，在 Android 與 Web 得到相同棋盤。
- **隨時續玩**：自動儲存時間、盤面、筆記、提示、收藏及完成狀態。自行完成和看過解答分開記錄；按「復原」可回到解答前的盤面。
- **不需帳號**：移除正式版的登入、雲端同步及排行榜。保留繁體中文、英文、20 種主題預覽、快速填數、提示及獨立解題頁面。
- **離線**：Android 安裝後第一次開啟就能玩；Web 先完整載入一次，等頁尾顯示可離線使用。

## 安裝、更新和已知邊界

- 手機直接安裝 `Still-Sudoku-1.0.0.apk`；`.aab` 給 Google Play。請用同套件名、相容簽章及較高 versionCode 做升級，不要先刪舊版。正式版與舊 `com.example.still_sudoku` 測試版可共存，但不共享進度。Play 若使用不同的應用程式簽署金鑰，也不保證能覆裝本地 APK。
- `Still-Sudoku-1.0.0-web.zip` 解壓後以 HTTPS 或本機 HTTP 提供。首次載入或更新需要網路或本機伺服器。更新時關閉舊分頁，再連線開啟；不要用清除網站資料當更新步驟。
- 只保存本機進度，沒有遺失後的伺服器還原。切換裝置、應用程式、瀏覽器或網站來源不會轉移資料。**不要先解除安裝來排錯。**
- 最適合平整、光線均勻的單一印刷 9×9 棋盤。手寫、摺痕及反光可能誤判。原圖不寫入題庫，換題、求解或重啟後無法再對照；數字仍會保存。空盤、衝突、無解、多解或驗證過久時不強行揭答。
- 這份 2026-12-28 封存未包含 iOS 或更新 PySide6 桌面版。後續的 [iOS 內部測試](IOS.md) 另行記錄。不包含代管服務。

## English

Scan a printed Sudoku from the **Solver**. Clues appear in their cells automatically. Check the photo, tap a cell to replace or erase a number, then choose **Solve**. Undo restores your corrected clues. Play a daily puzzle at each of four skill levels, revisit dates in the calendar, or generate unlimited practice puzzles. History, notes, time and favorites stay on the device. No sign-in, ads, leaderboard or cloud sync. Android works offline from first launch; the website needs one complete load before going offline.

[測試結果](VALIDATION.md) · [封存交接](HANDOFF.md) · [上架準備](STORE.md) · [辨識限制](SCANNING.md)
