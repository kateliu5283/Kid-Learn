import '../../../models/lesson_block.dart';

/// 分數、通分這類單元附上可直接看的圖，不只有文字。
List<LessonBlock> fractionPictureBlocks(String title, String method) {
  final aboutFraction = title.contains('分數') ||
      title.contains('通分') ||
      title.contains('分母') ||
      title.contains('約分') ||
      title.contains('擴分') ||
      title.contains('幾分之') ||
      title.contains('等值') ||
      (method.contains('分數') &&
          method.contains('分子') &&
          method.contains('分母'));
  if (!aboutFraction) return const [];
  final text = '$title $method';

  final aboutCommon = text.contains('通分') ||
      text.contains('異分母') ||
      text.contains('等值') ||
      text.contains('擴分');
  if (aboutCommon) {
    return const [
      LessonBlock(
        kind: LessonBlockKind.figure,
        leading: 'common',
        title: '通分再相加',
        text: '1/2 和 1/4 的格子不一樣大，不能直接把分子相加。先把 1/2 切成 2/4，兩條都變成 4 格，2 格加 1 格是 3/4。',
      ),
      LessonBlock(
        kind: LessonBlockKind.figure,
        leading: 'equal',
        title: '一樣大的分數',
        text: '1/2 塗滿一半，2/4 塗滿兩格。兩條一樣長，塗色的長度也一樣，所以 1/2 等於 2/4。',
      ),
    ];
  }
  return const [
    LessonBlock(
      kind: LessonBlockKind.figure,
      leading: 'parts',
      title: '平分再塗色',
      text: '下面這條平分成 4 格，塗 1 格，就是 1/4。分母是切成幾格，分子是塗了幾格。',
    ),
    LessonBlock(
      kind: LessonBlockKind.figure,
      leading: 'size',
      title: '一格不一定一樣大',
      text: '1/2 和 1/4 都只塗 1 格，可是 1/2 的一格比較大。份數愈多，每一份就愈小。',
    ),
  ];
}
