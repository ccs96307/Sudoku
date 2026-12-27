# Still Sudoku · Google Play 上架檢查單

本次交付 **1.0.0（2）** 的上傳檔、素材和表單草稿，不代表已送審。下列依賴分開追蹤；表單、身分驗證與公開發行由帳號持有人操作。送審時按 Play Console 當天顯示的規則複核。

## 發布門檻

| 責任範圍 | 狀態 | 最後一步 |
|---|---|---|
| 產品建置 | 本機通過 | 以 [驗收矩陣](VALIDATION.md) 和交付檔校驗。用同一份 AAB 上傳內部測試，不上傳通用 APK。 |
| 實機驗收 | 待使用者操作 | 在 OPD2415 解鎖後用實際紙張、系統相機和相簿各做一次下方短測試。已安裝正式版；本次未操作鎖屏上的相機。 |
| 公開政策 | 待公開網址驗證 | 依 [Pages 步驟](HANDOFF.md#github-pages-與封存) 設定，確認 [政策網址](https://ccs96307.github.io/Sudoku/privacy.html) 無須登入即可讀取，再貼入 Play Console。隨包的 [HTML](../web/privacy.html) 不能代替公開網址。 |
| 開發者帳號 | 待持有人確認 | 完成相應的 Play Console 身分及裝置驗證、公開開發者名稱、有效支援電子郵件、適用地區及收費決定。支援信箱為必填，不能以 Issues 取代。[商店資料規格](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en) |
| 上傳與測試 | 未提交 | 確認套件名稱和簽署方式，完成內容分級、目標年齡、廣告、資料安全及應用程式存取權問卷；先測試 Play 實際安裝的拆分檔。 |
| 平台審核 | 未開始 | 依帳號資格辦理封閉測試、正式版權限及審核。核准與發行不是同一步。 |

### 簽署及相容性

- 套件名稱：`io.github.ccs96307.stillsudoku`。最低 API 24，target API 36，已符合 2026-08-31 起一般新手機遊戲和更新的目標版本要求。[Android 官方目標 API 規則](https://developer.android.com/google/play/requirements/target-sdk)
- `Still-Sudoku-1.0.0.aab` 的上傳憑證 SHA-256 見 [交接手冊](HANDOFF.md)。先離線備份金鑰及其設定，保管密碼，私鑰不放在此包。首次啟用 Play App Signing 時留存最終的**應用程式簽署**指紋和**上傳**指紋。二者不同時，不要假設商店安裝能原地覆蓋本地簽署的 APK。請另用無重要存檔的裝置測試。[App Signing](https://developer.android.com/studio/publish/app-signing)
- 提交前先檢查 Console 是否已有相同 package 和已使用的 versionCode。若無法用 2，不重簽同版假裝更新，應提高版號後重新建置驗收。
- 如屬 2023-11-13 後建立且適用該要求的個人帳號，申請正式版存取權時需要至少 12 位持續加入封閉測試滿 14 天的測試者；內部測試或本機腳本不能代替。[Google Play 帳號測試規定](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)

### 隱私與內容表單草稿

- 類型建議：遊戲／益智。完整功能不需要帳號、邀請碼或訂閱。沒有廣告、內購、排行榜、社群、雲端同步或追蹤。年齡層和內容分級由持有人據實作答，不預填審核結果。
- 正式版 Android 合併清單沒有 INTERNET 權限，使用者主動呼叫系統相機或選圖器。照片只作本機辨識和當次核對，不由遊戲傳到外部；棋盤、提醒與進度保存在 App 私有空間。清除 App 資料或解除安裝即失去存檔；系統相機或相簿另存的檔案由其管理。
- 依本次 Android 版本，資料安全草稿為「不收集／不分享使用者資料」。**即使不收集，上正式版也要提供政策連結和資料安全表單**。送審前按實際依賴及上架版本重核；不要把網站代管的行為當作 Android App 內的傳輸。[資料安全說明](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- 設定中已有離線雙語政策。商店連結須指向公開可用、非地區限制、不可由讀者編輯且非 PDF 的政策頁。核實政策中的開發者名稱、聯絡管道與商店相符。若要更改聯絡資料，應同步更新 App 和網站，再重做發行驗收。[使用者資料政策](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en)

### 實機短測試

1. 啟用飛航模式。開啟正式版，從「解題器 → 拍照辨識」拍攝列印的範例圖。四角完整，照片確認後數字應直接進入主盤，不會先顯示解答。
2. 對照原圖，第一行第二格先清除、再點同一格填 4；按「一鍵解題」後第一行應為 948361725。復原後只能看到校正過的線索。再從相簿選一次，確認取消不會抹掉原盤。
3. 玩一題、寫筆記、收藏；關閉並重開檢查續玩。測試完還原裝置網路設定。若有問題，只記錄裝置、版本和重現步驟，不公開個人照片。

## 可直接上傳的素材

交接 ZIP 內的 `store/` 目錄：

- `icon-512.png`：512 × 512 RGBA；`feature-1024x500.png`：1024 × 500 RGB。由本專案圖示和題盤繪製。可用 `uv run --no-project --with playwright python tools/render_store.py store` 重建，需安裝 Chromium。
- `zh-TW/`、`en-US/` 各八張 1080 × 1920 RGB 手機畫面。依序為每日題、日曆、照片填盤、題目庫、主題、練習、難度、解題結果。來自 Android 16 模擬器的正式版本；03、08 為 build 2，其餘為介面相同的 build 1。使用自行生成題目，沒有測試照片或玩家個資。每個裝置類型最多八張，請放在手機截圖欄位。[素材規格](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)
- 每個語言目錄有 `title.txt`、`short-description.txt`、`full-description.txt`、`release-notes.txt`。名稱／簡述／完整描述上限 30／80／4,000 字元，見 [商店資料規格](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en)。`release-upload.txt` 將兩語版本說明依語言標籤合併，每語上限 500 個 Unicode 字元。[版本說明格式](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en)
- 示範 MP4 供持有人自行驗收，不是 Play 商店影片網址；不需上傳。不要將包含驗證記錄與簽署資訊的完整交接 ZIP 當成上架套件。

## zh-TW · Still Sudoku

### 簡述

離線玩每日數獨、無限練習。拍下紙本題目自動填盤，校正數字後再一鍵解題。

### 完整描述

紙上的題目，不必一格一格抄。

打開「解題器」，拍下完整的印刷數獨，或從相簿選圖。Still Sudoku 會在裝置上找出棋盤，把讀到的數字放回對應格子，空白格留給你。先對照原圖，點格子就能改數字、補漏字或清除多餘的數字。只有按下「一鍵解題」才會顯示解答。想自己接著推敲，按「復原」就能回到修正過的盤面。

今天想解什麼題？
- 每天有簡單、中等、困難、專家各一題。從日曆回到以前的挑戰，看看哪些已經完成。
- 自由練習不限制次數。每題都檢驗唯一解，依需要的解題技巧分級。
- 也能選擇空白盤，自己輸入題目。

玩到一半可以先離開。盤面、筆記、時間與收藏自動保存在裝置上。自行完成和看過解答會分開記錄。
- 快速填數、提示和復原。
- 20 種配色可直接預覽，介面支援繁體中文與英文。

不用登入、沒有廣告，安裝後就能離線使用。相片不會上傳，也不存進題庫。進度不會雲端同步；刪除 App 或清除資料會失去本機紀錄。

拍照適合光線均勻、四角完整的單一 9×9 印刷棋盤。反光、摺痕或手寫字可能造成誤判，請先核對再解題。

### 版本說明

- 拍照或選圖後，數字直接填進可編輯的解題器。對照原圖、修正數字，再按「一鍵解題」。
- 四級每日挑戰、歷史日曆與不限次數的自由練習。
- 本機自動存檔，保留筆記、收藏、時間和完成紀錄。
- 支援繁體中文、英文與 20 種主題。可離線使用。

## en-US · Still Sudoku

### 簡述

Play offline, scan a printed Sudoku, edit the clues and solve when ready.

### 完整描述

Take a photo instead of copying a puzzle by hand.

Open Solver and photograph one printed Sudoku or choose an image from your gallery. Still Sudoku finds the grid on your device, places the clues in their cells and leaves the blanks for you. Compare with the photo, tap a cell to change a digit, fill a missing clue or erase a stray mark. You only see the answer when you tap Solve. Undo takes you back to your corrected puzzle.

Pick a puzzle for today
- One daily puzzle at each level: Easy, Medium, Hard and Expert. Use the calendar to revisit past challenges and see which ones you finished.
- Generate as many practice puzzles as you like. Each puzzle is checked for a unique solution and rated by the techniques needed to solve it.
- Start from a blank grid to enter a puzzle by hand.

Take a break and pick up where you left off. Your grid, pencil marks, time and favorites are saved on your device. Puzzles you finish yourself are recorded separately from answers you reveal.
- Use quick entry, hints and undo.
- Preview 20 color themes and switch between English and Traditional Chinese.

Play offline with no account or ads. Photos are not uploaded or saved in the puzzle library. There is no cloud sync. Removing the app or clearing its storage erases local progress.

For best results, photograph one printed 9×9 grid in even light with all four corners visible. Glare, folds and handwriting can cause mistakes. Check the clues before solving.

### 版本說明

- Photos now fill the editable solver directly. Compare the original, adjust any clue and tap Solve when ready.
- Try four daily levels, revisit past dates or practice without limits.
- Resume offline with notes, favorites, elapsed time and completion history.
- Choose from 20 themes, English and Traditional Chinese.
