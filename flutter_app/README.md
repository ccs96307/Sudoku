# Still Sudoku · Android

Flutter 專案；目前發行目標是直向 Android。獨立靜態網頁在 [../web](../web)，它不是 `flutter build web` 的輸出。不要用 `flutter create .` 重建已設定簽署、套件名和權限的 Android 專案。

## 開發與測試

驗收環境 Flutter 3.38.5 / Dart 3.10.4、JDK 17、Android SDK 36。以下在 `flutter_app/` 執行：

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test tool
flutter analyze
flutter test --reporter expanded
flutter devices
flutter run
```

使用專用測試裝置。連了多台裝置時附上 `-d` 和清單內的 ID。只有一台測試裝置時，執行：

```bash
flutter test integration_test/offline_test.dart --reporter expanded
```

該測試建立隔離資料庫，涵蓋跨日、續玩、收藏、筆記、正常完成與解答復原。debug 版使用舊的 `com.example.still_sudoku`，不會覆蓋正式版；舊 debug 安裝若簽章不同不可直接覆裝。不要為跑測試刪除玩家資料。正式版 `io.github.ccs96307.stillsudoku` 不要求網路權限。

## 拍照

**解題器 → 拍照辨識**。拍攝或選圖後，定位、校正透視與數字分類在本機完成；81 格直接回填為可編輯的草稿。檢查黃色及紅色格，必要時對照原圖或重新裁切。按 **一鍵解題 / Solve** 才求解。原始照片不進 SQLite。

## 發行

使用乾淨的 checkout，在已有私密簽署設定的機器上建置：

```bash
flutter pub get
flutter build apk --release
flutter build appbundle --release
uv run --no-project ../tools/check_release.py build/app/outputs/flutter-apk/app-release.apk build/app/outputs/bundle/release/app-release.aab
```

[移交與簽署](../docs/HANDOFF.md) · [測試矩陣](../docs/VALIDATION.md) · [照片基準](../docs/SCANNING.md)。金鑰與含密碼的屬性檔不可放入版本控制或公開的交付 ZIP。
