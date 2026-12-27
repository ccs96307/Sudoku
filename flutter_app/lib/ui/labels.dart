import '../storage/game_record.dart';

class Labels {
  const Labels(this.zh);
  final bool zh;
  String call(String en, String chinese) => zh ? chinese : en;

  String level(String key) => switch (key) {
    'easy' => call('Easy', '簡單'),
    'medium' => call('Medium', '中等'),
    'hard' => call('Hard', '困難'),
    'expert' => call('Expert', '專家'),
    _ => call('Your puzzle', '自訂題目'),
  };

  String technique(String key) => switch (key) {
    'easy' => call('Naked singles', '唯一候選數'),
    'medium' => call('Hidden singles', '隱性單數'),
    'hard' => call('Locked candidates or naked pairs', '區塊排除或裸數對'),
    _ => call('Advanced logic or branching', '進階推理或分支搜尋'),
  };

  String kind(GameKind kind) => switch (kind) {
    GameKind.daily => call('Daily', '每日挑戰'),
    GameKind.practice => call('Practice', '自由練習'),
    GameKind.manual => call('Solver', '解題器'),
    GameKind.scan => call('Photo', '拍照解題'),
  };

  String status(GameStatus status) => switch (status) {
    GameStatus.completed => call('Completed', '已完成'),
    GameStatus.playing => call('In progress', '進行中'),
    GameStatus.revealed => call('Revealed', '已看解答'),
  };

  String shelf(Shelf shelf) => switch (shelf) {
    Shelf.recent => call('Recent', '最近'),
    Shelf.unfinished => call('Unfinished', '未完成'),
    Shelf.completed => call('Completed', '已完成'),
    Shelf.favorites => call('Favorites', '收藏'),
  };

  String get daily => call('Daily challenge', '每日挑戰');
  String get library => call('My puzzles', '我的題目');
  String get cancel => call('Cancel', '取消');
  String get tryAgain => call('Try again', '再試一次');
  String get loadError => call(
    'Could not open this game. Your other puzzles are safe.',
    '無法開啟這題，其他題目不受影響。',
  );
  String get saveError => call(
    'Could not save. Check available storage and try again.',
    '無法儲存，請確認剩餘空間後重試。',
  );
  String get photo => call('Scan photo', '拍照辨識');
  String get viewPhoto => call('View photo', '對照原圖');
  String get crop => call('Crop or rotate', '重新裁切或旋轉');
  String get edit => call('Edit clues', '繼續校正');
  String photoGuide(int marked) => marked > 0
      ? call(
          'Check $marked highlighted ${marked == 1 ? 'cell' : 'cells'}, then tap Solve.',
          '請核對標記的 $marked 格，再按「一鍵解題」。',
        )
      : call('Edit any clue, then tap Solve.', '已自動填入。修改後按「一鍵解題」。');
  String get solve => call('Solve', '一鍵解題');
  String get undo => call('Undo', '復原');
  String get erase => call('Erase', '清除');
  String get notes => call('Notes', '筆記');
  String get hint => call('Hint', '提示');
  String get today => call('Today', '今天');
  String get gallery => call('Choose a photo', '從相簿選取');
  String get camera => call('Take a photo', '拍攝題目');
  String get newGame => call('New puzzle', '新的練習');
  String get settings => call('Settings', '設定');
  String get saved => call('Continue where you left off.', '已接續上次進度。');
  String get check => call('Check the highlighted clues.', '請校正標示的數字。');
  String get blank => call('Enter clues, then tap Solve.', '輸入題目數字後，按「一鍵解題」。');
  String get multiple =>
      call('Multiple solutions. Add more clues.', '有多組解，請再補上題目數字。');
  String get noSolution =>
      call('No solution. Check your clues.', '這題無解，請檢查題目數字。');
  String get solved =>
      call('Solution shown. Undo restores your entries.', '已顯示解答。按「復原」可回到解題前。');
  String get completed => call('Puzzle complete', '解題完成');
  String get loading => call('Preparing your puzzle…', '正在準備題目…');
}
