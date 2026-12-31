# 紙本掃描｜離線數字辨識

## 產品行為

1. **解題器 → 拍照辨識 → 拍攝題目 / 從相簿選取**。拍清楚一個完整 9×9 盤面，壓平紙張，避開反光及手寫筆記。未找到可靠棋盤時可重拍或手動框選，裁切時將盤面轉正。
2. **自動填盤，不自動解題**。定位後直接把辨識出的數字寫到解題器對應格子，不用再按「載入題目」。空格保持空白；黃色數字或 `?` 表示待核對、紅色表示衝突。沒有標記也要核對。
3. 可按 **對照原圖**；Android 與 iOS 可放大、重裁或旋轉，Web 可按「調整四角」重框。換圖、重裁若取消，保留原本的盤。成功重辨識會另開新草稿。點格子後選數字可補字或覆寫，按「清除」去除多餘數字，「復原」可回退；快速填數模式也支援反過來先按數字再點格。
4. **一鍵解題 / Solve** 才檢查這份校正稿並顯示唯一解。衝突、無解、多解或檢查逾時時保留草稿。解題成功後按「復原」可回到按鍵前的數字。

- Android 與 iOS 使用系統相機及選圖器，不要求使用者登入。小型 JPEG 不二次壓縮；大型照片先在平台解碼縮放，最長邊 1,600 像素，輸入檔上限 32 MiB。系統相機或選圖器可能另存檔案，依各自設定而定。
- 自適應閾值 → 連通區與週期格線評分 → 四點透視校正 → 576×576 盤面 → 每格中心墨跡正規化至 16×20 → 64 個 ReLU 隱藏單元、10 類 softmax（含雜訊）。用多個方向的信心及衝突評分；不根據已知答案猜補格子。
- 資料庫保存初始辨識數字、可修改草稿、待核對的格子索引和進度，不保存圖檔或路徑。重新開啟草稿時仍可編輯，但不再有照片可比對。辨識全程不傳圖，僅在本次校正期間保留相片於記憶體；解題、換題或重啟後釋放參照。App 會嘗試清除選圖及裁切過程的私有快取副本。強制終止可能留下系統可清的暫存檔。iOS 中若拒絕相機權限，可改選相簿中的本機圖片或在系統設定重新允許。不要將照片或 EXIF 放進 Git。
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

### Android 正式版

在 API 36 離線模擬器，以正式 AAB 拆出的套件透過系統相簿依次讀入 40 張照片。直接檢查畫面上的 81 格和標記，之後才按標註修復差異、按 Solve，比對獨立求解結果。40 張均進入可編輯的解題器；初始 36 張全對、4 張共改 6 格，校正後 40 張解答一致。API 24 另測 image31 草稿於強制停止後保留 `?`、補 5、解題和復原；API 35 用相機模擬感光元件拍入 image1005，在相機前景時終止背景 App，返回到新程序後成功填盤，對照、取消重裁、解題、重開、復原均符合標註。**這是實際紙本照片和系統相機流程測試，不是實體手機鏡頭的成像實測。**

### 網頁版

網頁解題器共用 Dart 的 `geometry`、`features`、`classifier`、`reader` 和同一份權重，在 Worker 內處理。使用瀏覽器的解碼器（實際支援檔案格式依裝置而異），讀不到時提供四角拖曳重試。首次載入完整快取後，Chromium、Firefox 及 WebKit 在切斷網路的狀態下，各 40 張都定位，36 張整盤完全正確，錯格與上表一致；各有 19 格需檢查。在通常的解題器按鍵修正 6 格後，40 題均成功求得唯一解。瀏覽器檔案選擇器是否可直接啟動鏡頭取決於裝置，仍可選取既有照片。

從儲存庫根目錄執行（完整保留集，需安裝 Playwright 對應的瀏覽器和系統函式庫）：

```bash
uv run --no-project --with playwright python -m playwright install chromium firefox webkit
for engine in chromium firefox webkit; do
  uv run --no-project --with playwright python tools/web_acceptance.py --engine "$engine" --photos /tmp/still-photos/v2_test --batch --output "/tmp/still-photos/$engine"
  uv run --no-project tools/check_photos.py < "/tmp/still-photos/$engine/browser-ocr.ndjson"
done
```
