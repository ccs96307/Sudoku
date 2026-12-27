import 'package:flutter/material.dart';

import 'labels.dart';

/// Embedded text is readable even on first launch in airplane mode.
Future<void> showPrivacyDialog(
  BuildContext context,
  Labels t,
) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: Text(t('Privacy policy', '隱私權政策')),
    scrollable: true,
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Still Sudoku  ·  1.0.0'),
        const SizedBox(height: 12),
        Text(
          t(
            'The Android app works offline. It does not collect, send or share your data. There are no accounts, ads, analytics or cloud sync.',
            'Android 版全程離線，不收集、傳送或分享你的資料。沒有帳號、廣告、使用分析或雲端同步。',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(
            'The app keeps puzzles, digits, notes, time, favorites, history and settings in private storage on this device. Clear app storage or uninstall to delete them. They cannot be restored from a server.',
            '題目、數字、筆記、時間、收藏、紀錄和設定只存在這台裝置的 App 私有空間。清除 App 資料或解除安裝即可刪除，無法從伺服器復原。',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(
            'Scanning reads only the picture you take or choose. Recognition runs locally. Recognized digits and review marks are saved automatically, never the image. The photo is available to compare until you solve or switch puzzles. We try to remove temporary copies after use; clearing the app cache removes leftovers. The system camera and photo provider manage their own copies separately.',
            '拍照辨識只讀取你拍攝或選擇的圖片，並在本機運算。辨識的數字與待核對標記會自動存檔，圖片不存入題庫。原圖可在解題或換題前對照。用後會嘗試清除暫存副本，殘留檔案可清除 App 快取移除。系統相機與相簿另行管理自己的副本。',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(
            'Developer: ccs96307. Public inquiries only; do not post photos or personal details.',
            '開發者：ccs96307。以下為公開聯絡管道，請勿張貼照片或個人資料。',
          ),
        ),
        const SelectableText('https://github.com/ccs96307/Sudoku/issues'),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(dialogContext),
        child: Text(t('Close', '關閉')),
      ),
    ],
  ),
);
