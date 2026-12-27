# 紙本掃描｜離線數字辨識

## 產品行為

解題器 → 拍照辨識 → 拍攝題目或從相簿選取。請拍清楚**一個完整九宮格**，盡量壓平紙張，避開反光和手寫筆記。未找到可靠棋盤時可重拍或手動框選；裁切時將盤面轉正。先對照原圖，選數字再點格可覆寫，清除與復原可修正誤讀。紅色是數字衝突、黃色是低信心候選；**沒有標記也要核對**。可以載入後繼續編輯，或直接一鍵解題。矛盾、無解和多解不能當作正確解答。

- Android 使用系統相機及選圖器，不要求使用者登入。小型 JPEG 不二次壓縮；大型照片先在平台解碼縮放，最長邊 1,600 像素，輸入檔上限 32 MiB。系統相機或選圖器可能另存檔案，依各自設定而定。
- 自適應閾值 → 連通區與週期格線評分 → 四點透視校正 → 576×576 盤面 → 每格中心墨跡正規化至 16×20 → 64 個 ReLU 隱藏單元、10 類 softmax（含雜訊）。用多個方向的信心及衝突評分；不根據已知答案猜補格子。
- 資料庫只寫入確認後的數字與遊戲狀態。App 不上傳圖片，完成或取消時嘗試刪除這次選取及裁切的 App 私有快取副本。Android 強制終止可能留下系統可清的暫存檔。不要將照片或 EXIF 放進 Git。
- 只針對一般深字淺紙的**印刷**題目。嚴重反光、摺痕、多盤並排、斷線、手寫及其他字體不保證能讀對。分數用於排序與提示，不是校準過的機率。

## 資料來源及授權

Baptiste Wicht、Jean Hennebert，*Camera-based Sudoku recognition with deep belief network* (SoCPaR, 2014)，[Sudoku dataset](https://github.com/wichtounet/sudoku_dataset/tree/0db6de036b80b4e8e4574abe6e15026331bd5c2c)，照片及標註依 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 提供。使用 V2 印刷訓練集 160 張，訓練專用程式將七張轉正以對齊標註，抽取數字特徵並訓練新權重；未採用原作者程式。V2 測試集 40 張不參與訓練；推論程式不讀檔名、標籤或參考角點。Lars (@panexe) 公開角點僅用於開發診斷，非模型輸入。本專案不分發原始相片。模型與改作的署名要求請保留在發行物中。

## 重現

由儲存庫根目錄切入 `flutter_app`，先 `flutter pub get`。下列命令的資料及模型重訓皆非一般執行或建置所需；使用已核對的壓縮檔，切勿將測試集混入重訓。

```bash
base=https://raw.githubusercontent.com/wichtounet/sudoku_dataset/0db6de036b80b4e8e4574abe6e15026331bd5c2c/datasets
mkdir -p /tmp/still-photos
curl -fL "$base/v2_train.tar.bz2" -o /tmp/still-photos/v2_train.tar.bz2
curl -fL "$base/v2_test.tar.bz2" -o /tmp/still-photos/v2_test.tar.bz2
sha256sum /tmp/still-photos/v2_*.tar.bz2
tar -xjf /tmp/still-photos/v2_train.tar.bz2 -C /tmp/still-photos
tar -xjf /tmp/still-photos/v2_test.tar.bz2 -C /tmp/still-photos
dart tool/photo_audit.dart /tmp/still-photos/v2_test > /tmp/still-photos/test.ndjson
uv run --no-project ../tools/check_photos.py < /tmp/still-photos/test.ndjson
dart tool/photo_audit.dart /tmp/still-photos/v2_train --align-training > /tmp/still-photos/train.ndjson
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 uv run ../tools/train_digits.py /tmp/still-photos/train.ndjson /tmp/still-photos/digits.bin --validate
```

SHA-256：訓練集 `125d5617be1d09f81e37c1b6e537b8707252d8c4824e2a63bc540dc4acfa484f`；測試集 `0465ccf13101cd9a362395742a6fd94212290357157eaa92102353a4a07fbf98`。

發行權重 `assets/digits.bin`：`SSD1` 4 位元組標頭，其後是 little-endian float32，按輸出單元依序排列：64×320、64、10×64、10。共 84,780 位元組，SHA-256 `f510641882d673e6c16acef5ce1597be5144bc37ca3071a61eff808e71fa37db`。不同 BLAS/CPU 的重訓權重未必逐位元一致，發行時使用已驗證的檔案。

## 基線測試

原始 V2 測試集：40 張定位成功，36 張整盤完全正確，39 張最多改一格。1,156 個題目數字漏讀兩格，另多讀四個空格，沒有把已讀到的題目數字分類為另一數字。18 格低信心或衝突標記涵蓋六個錯格。這是指定資料集的結果，不推估其他相機成功率。首次保留集測量後另加入低分拒絕與雜訊提示，重跑成績相同。

| 照片 | 正確校正（行、列由 1 起算） |
|---|---|
| image25 | r1c1 補 6 |
| image31 | r2c9 補 5 |
| image1024 | 清除 r8c3 |
| image1088 | 清除 r5c8、r6c4、r7c3 |

### 網頁版

網頁解題器共用 Dart 的 `geometry`、`features`、`classifier`、`reader` 和同一份權重，在 Worker 內處理。使用瀏覽器的解碼器（實際支援檔案格式依裝置而異），讀不到時提供四角拖曳重試。首次載入完整快取後，Chrome 在切斷網路的狀態下，40 張測試照片也有 36 張完全正確，錯格與上表一致；19 格需檢查。瀏覽器檔案選擇器是否可直接啟動鏡頭取決於裝置，仍可選取既有照片。

從儲存庫根目錄執行（完整保留集，另需 Chrome 或 Chromium）：

```bash
uv run --no-project --with playwright python tools/web_acceptance.py --photos /tmp/still-photos/v2_test --batch --output /tmp/still-photos/report
uv run --no-project tools/check_photos.py < /tmp/still-photos/report/browser-ocr.ndjson
```
