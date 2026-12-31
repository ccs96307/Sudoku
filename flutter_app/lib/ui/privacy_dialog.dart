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
            'Still Sudoku works offline. The app does not collect or share your data. There are no accounts, ads, analytics or in-app cloud sync.',
            'Still Sudoku 可離線使用，不收集或分享你的資料。沒有帳號、廣告、使用分析或 App 內雲端同步。',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(
            'The app keeps puzzles, digits, notes, time, favorites, history and settings in private storage on this device. Delete the app and its data to erase the local copy. Device backups are managed separately by your operating system.',
            '題目、數字、筆記、時間、收藏、紀錄和設定存在裝置的 App 私有空間。刪除 App 與資料即可清除本機副本，裝置備份則由作業系統另行管理。',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(
            'Scanning reads only the picture you take or choose. Recognition runs locally. Recognized digits and review marks are saved automatically, never the image. The photo is available to compare until you solve or switch puzzles. We try to remove temporary copies after use. The system camera and photo provider manage their own copies separately.',
            '拍照辨識只讀取你拍攝或選擇的圖片，並在本機運算。辨識的數字與待核對標記會自動存檔，圖片不存入題庫。原圖可在解題或換題前對照。用後會嘗試清除暫存副本。系統相機與相簿另行管理自己的副本。',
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
