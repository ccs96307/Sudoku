# Still Sudoku · iOS 內部測試與交接

這是同一套 Flutter App 的 iOS 目標。每日挑戰、歷史、自由練習、收藏、時間、筆記、解題器和文字辨識共用 Dart 程式；沒有另建題庫、後端或玩家帳號。iOS 與 Android 的進度分別存在各自的 SQLite。不是公開商店發行，也不是外部測試。

## 在 iPhone / iPad 安裝

1. 在要測試的裝置安裝 [Apple TestFlight](https://apps.apple.com/tw/app/testflight/id899247664)。
2. 用受邀信箱在裝置開啟 Still Sudoku 邀請，按 **View in TestFlight → 接受 → 安裝**。已接受者可直接在 TestFlight 找 Still Sudoku。若尚未分派版本，須等管理員在內部群組加入處理完成的 build。
3. 更新時按 **更新**，不要為更新刪掉舊版。App 不設同步服務；刪除本機資料後不會從遊戲伺服器復原。裝置備份由系統管理。

Apple 的[測試說明](https://testflight.apple.com/)規定每個 build 最多可測 90 天，從上傳時計。安裝、更新、邀請及 Apple 的測試版驗證需要網路。遊戲本身不靠連線，但 TestFlight 不是永久配送方式。長期使用需要另外做正式發行。

## 首輪真機檢查

- **離線續玩**：先完成安裝，切飛航模式。選每日挑戰，記下日期和難度，填一格、加入筆記及收藏，切換到背景，再重開；確認資料保留。換一天再開，舊盤不應被換掉。到日曆應能找到原盤。
- **拍照**：拍入印刷數獨的四個角，或選擇已下載到本機的照片。解題器只應填入原題，空白格不補答。核對黃格、問號及紅色衝突，點格改數字。按「一鍵解題」才可揭答；「復原」應回到校正後的盤。重新開啟應可續改，但無法再比對原圖。
- **權限與小螢幕**：拒絕相機後，草稿應保留且可從相簿重試。若要恢復相機，請至系統設定為 Still Sudoku 開啟權限。檢查瀏海、底部手勢區、直向與中英切換。
- **照片隱私**：辨識只在本機執行；App 儲存數字及核對標記，不把原圖寫入題庫。只使用裝置上的相片，避免讓雲端相簿下載干擾離線測試。回報問題時不要附私人照片或認證資料。

## 開發與重現

使用 Flutter 3.38.5 / Dart 3.10.4。Xcode 專案部署目標 iOS 13.0；能否安裝當前的 TestFlight 另以 App Store 相容性為準。原生開發用 macOS、Xcode 26.3 和 CocoaPods；在根目錄執行：

```bash
uv run --no-project tools/check_ios.py
cd flutter_app
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

Mac 上先啟動一台專用 iPhone 模擬器，確認 `flutter devices` 只有一台目標，然後從 `flutter_app/` 執行：

```bash
flutter test integration_test/offline_test.dart --reporter expanded
flutter run
```

若有多個目標，依清單指定 `-d`。測試會建立隔離的 SQLite 檔，以程式繪製的題圖取代相簿選擇；保留實際影像解碼、模型、手動修正、求解及儲存流程。此測試不能證明實體鏡頭、系統權限面板或特定光源的辨識品質。請在真機另驗。手動以 Xcode 開發請開 `ios/Runner.xcworkspace`，不是 `.xcodeproj`。

## 手動發行與限制

- Bundle ID：`io.github.ccs96307.stillsudoku`。版本名取自 `flutter_app/pubspec.yaml`，build 編號使用 [Codemagic PROJECT_BUILD_NUMBER](https://docs.codemagic.io/configuration/build-versioning/)，執行其他 workflow 也可能使編號跳號。
- 只在 Codemagic 介面從已檢查的 `main` 分支啟動。無自動部署或排程。App Store Connect 整合、Apple Distribution 與此 App 的 App Store provisioning profile 均由 [Codemagic 簽署設定](https://docs.codemagic.io/yaml-code-signing/signing-ios/)管理。不把私鑰、描述檔、密碼、IPA 或含個資的建置紀錄放進 Git。
- **Still Sudoku - iOS offline integration test**：在獨立 iPhone 模擬器執行離線整合測試，不設定發行金鑰，不送出 IPA。
- **Still Sudoku - TestFlight Internal**：執行測試、套用 profile，強制檢查 `testFlightInternalTestingOnly`、建立 IPA，核對版本、簽署、用途字串、離線模型及權限。匯出 IPA 後，可再以 `uv run --no-project tools/check_ios.py` 加上檔案路徑檢查內容；真正的簽章檢查由 Mac 上的 `codesign` 執行。
- [上傳設定](https://docs.codemagic.io/yaml-publishing/app-store-connect/)中的 `submit_to_testflight: false` 表示不送外部 Beta App Review，不影響上傳至 App Store Connect。`submit_to_app_store: false` 排除公開商店審核。
- 等待 App Store Connect 處理完成後，到 **TestFlight → Still Sudoku Internal → Builds** 選取指定版本，填寫測試重點。只加入獲授權的[內部測試人員](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/)。Codemagic 完成、Apple 已處理、群組已分配、使用者已安裝是不同狀態。
- Apple 若仍在處理，先查 Build Uploads，不要連續重傳相同版本。若是簽章到期，先在管理介面重新核對發行憑證、App ID 和相符描述檔。這個內部專用 build 不可直接改送公開審核。
