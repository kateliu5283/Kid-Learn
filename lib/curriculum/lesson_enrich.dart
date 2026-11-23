import '../models/lesson.dart';
import '../models/lesson_block.dart';
import '../services/lesson_content_parser.dart';
import '../services/lesson_content_quality.dart';

/// 補上課綱短課缺少的學習目標、重點、摘要和圖文區塊。
/// 已經有教學區塊的版本課保持原樣。
Lesson enrichStoredLesson(Lesson lesson) {
  if (lesson.publisher != null &&
      lesson.teachingBlocks.isNotEmpty &&
      lesson.objectives.length >= 2) {
    return lesson;
  }

  final keyPoints = _keyPoints(lesson);
  final objectives = _objectives(lesson, keyPoints);
  final summary = _summary(lesson);
  final draft = Lesson(
    id: lesson.id,
    subjectId: lesson.subjectId,
    grade: lesson.grade,
    title: lesson.title,
    summary: summary,
    content: lesson.content,
    questions: lesson.questions,
    estimatedMinutes: lesson.estimatedMinutes,
    track: lesson.track,
    semester: lesson.semester,
    unit: lesson.unit,
    objectives: objectives,
    keyPoints: keyPoints,
    vocabulary: lesson.vocabulary,
    teachingBlocks: lesson.teachingBlocks,
    publisher: lesson.publisher,
    part: lesson.part,
    unitLabel: lesson.unitLabel,
    writingPractice: lesson.writingPractice,
  );
  if (draft.teachingBlocks.isNotEmpty) return draft;
  final blocks = LessonContentParser.blocksFor(draft);
  return Lesson(
    id: draft.id,
    subjectId: draft.subjectId,
    grade: draft.grade,
    title: draft.title,
    summary: draft.summary,
    content: draft.content,
    questions: draft.questions,
    estimatedMinutes: draft.estimatedMinutes,
    track: draft.track,
    semester: draft.semester,
    unit: draft.unit,
    objectives: draft.objectives,
    keyPoints: draft.keyPoints,
    vocabulary: draft.vocabulary,
    teachingBlocks: blocks.isEmpty
        ? [LessonBlock(kind: LessonBlockKind.intro, text: summary)]
        : blocks,
    publisher: draft.publisher,
    part: draft.part,
    unitLabel: draft.unitLabel,
    writingPractice: draft.writingPractice,
  );
}

List<String> _keyPoints(Lesson lesson) {
  final kept = LessonContentQuality.filterKeyPoints(lesson.keyPoints);
  if (kept.length >= 2) return kept;
  final fromContent = <String>[];
  for (final raw in lesson.content.split(RegExp(r'[。！？\n]'))) {
    final line = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (line.length < 8 || line.length > 42) continue;
    if (line.startsWith('重點') ||
        line.startsWith('練習') ||
        line.startsWith('生字')) {
      continue;
    }
    fromContent.add(line);
    if (fromContent.length == 3) break;
  }
  if (fromContent.length >= 2) return fromContent;
  return [
    '「${lesson.title}」要先看例子，再用自己的話說一次',
    '做完練習後，檢查自己有沒有說對',
  ];
}

List<String> _objectives(Lesson lesson, List<String> keyPoints) {
  final kept = LessonContentQuality.filterObjectives(lesson.objectives);
  if (kept.length >= 2) return kept;
  return [
    '能說出「${lesson.title}」的重點：${keyPoints.first}',
    '能舉一個和「${lesson.title}」有關的例子',
    if (keyPoints.length > 1) '能用自己的話說明：${keyPoints[1]}',
  ];
}

String _summary(Lesson lesson) {
  final summary = lesson.summary.trim();
  if (summary.isEmpty ||
      summary.contains('之概念與應用') ||
      summary.contains('實際用語可能因學校')) {
    return '學會「${lesson.title}」，並能在生活裡用一次。';
  }
  return summary;
}
