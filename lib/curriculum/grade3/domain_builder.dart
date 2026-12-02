import '../../models/lesson.dart';
import '../pictures/lesson_pictures.dart';
import '../../models/lesson_block.dart';
import '../../models/question.dart';

/// 三到六年級自然、社會、英語的一個單元。
///
/// 內容為自編，單元名稱對齊康軒、翰林、南一的課本，不摘錄教科書原文。
Lesson domainUnit({
  required String id,
  required String subjectId,
  required Semester semester,
  required int unit,
  required String title,
  required String summary,
  required String opening,
  required String method,
  required List<DomainPoint> points,
  required List<String> steps,
  required String tip,
  required List<String> objectives,
  required List<String> keyPoints,
  required List<VocabItem> vocabulary,
  required List<DomainQ> questions,
  TextbookPublisher? publisher,
  int grade = 3,
}) {
  if (unit < 1 || unit > 12) {
    throw StateError('$title 的單元編號要在 1 到 12');
  }
  if (points.length < 3) throw StateError('$title 的重點不足');
  if (steps.length < 3) throw StateError('$title 的步驟不足');
  if (objectives.length < 2) throw StateError('$title 的學習目標不足');
  if (keyPoints.length < 2) throw StateError('$title 的重點條列不足');
  if (questions.length < 6) throw StateError('$title 的題目不足');
  if (questions.map((q) => q.prompt).toSet().length != questions.length) {
    throw StateError('$title 有重複題目');
  }
  for (final vocab in vocabulary) {
    final example = vocab.example ?? '';
    if (!example.contains(vocab.term)) {
      throw StateError('$title 的例句沒有用到「${vocab.term}」');
    }
  }
  for (final q in questions) {
    if (q.options.length != 4 || q.options.toSet().length != 4) {
      throw StateError('$title 的選項需要 4 個不同答案：${q.prompt}');
    }
    if (q.correctIndex < 0 || q.correctIndex > 3) {
      throw StateError('$title 的正確答案超出範圍：${q.prompt}');
    }
    if (q.explanation.trim().isEmpty) {
      throw StateError('$title 缺少解析：${q.prompt}');
    }
  }

  final pointLines = points.map((p) => '${p.title}：${p.text}').join('\n');
  final stepLines = [
    for (var i = 0; i < steps.length; i++) '${i + 1}. ${steps[i]}',
  ].join('\n');
  final content = '''
$opening

$method

重點
$pointLines

練習
$stepLines

$tip
'''
      .trim();

  return Lesson(
    id: id,
    subjectId: subjectId,
    grade: grade,
    track: CurriculumTrack.core,
    semester: semester,
    unit: unit,
    publisher: publisher,
    title: title,
    summary: summary,
    estimatedMinutes: 12,
    objectives: objectives,
    keyPoints: keyPoints,
    vocabulary: vocabulary,
    content: content,
    questions: [
      for (var i = 0; i < questions.length; i++)
        Question(
          id: '$id-q${(i + 1).toString().padLeft(2, '0')}',
          type: QuestionType.multipleChoice,
          prompt: questions[i].prompt,
          options: questions[i].options,
          correctIndex: questions[i].correctIndex,
          explanation: questions[i].explanation,
        ),
    ],
    teachingBlocks: [
      LessonBlock(kind: LessonBlockKind.intro, text: opening),
      ...lessonPictureBlocks(subjectId: subjectId, title: title, text: method),
      LessonBlock(kind: LessonBlockKind.paragraph, text: method),
      for (final p in points)
        LessonBlock(
          kind: LessonBlockKind.bullet,
          leading: p.leading,
          title: p.title,
          text: p.text,
        ),
      for (var i = 0; i < steps.length; i++)
        LessonBlock(
          kind: LessonBlockKind.step,
          leading: '${i + 1}',
          text: steps[i],
        ),
      LessonBlock(kind: LessonBlockKind.tip, text: tip),
    ],
  );
}

class DomainPoint {
  final String leading;
  final String title;
  final String text;

  const DomainPoint(this.leading, this.title, this.text);
}

class DomainQ {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const DomainQ({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}
