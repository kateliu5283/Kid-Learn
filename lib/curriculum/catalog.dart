import '../models/lesson.dart';
import 'chinese/chinese_lessons.dart';
import 'math/math_lessons.dart';
import 'lesson_enrich.dart';
import 'quiz_size.dart';
import 'science/science_g1_lessons.dart';
import 'expanded_curriculum.dart';

/// 全冊課程單元彙整：國語、數學、自然、社會（1～6 年含三版本單元；自然另有小一），
/// 英語為三到六年級的康軒、翰林、南一單元，以及依 108 課綱保留的核心與綜合單元。
/// 題數少於 20 的單元會在這裡補滿，版本課原本已有 20 到 24 題則保持不變。
final List<Lesson> kLessons = [
  ...kScienceG1Lessons,
  ...kChineseLessons,
  ...kMathLessons,
  ...kExpanded108Lessons,
].map(enrichStoredLesson).map(withAtLeast20Questions).toList();

/// 有版本課時，列表只顯示選中的版本，不再把課綱短課排在旁邊。
List<Lesson> lessonsForPublisherView(
  List<Lesson> lessons,
  TextbookPublisher? publisher,
) {
  final hasPublisher = lessons.any((lesson) => lesson.publisher != null);
  if (!hasPublisher || publisher == null) return lessons;
  return lessons.where((lesson) => lesson.publisher == publisher).toList();
}

List<CurriculumTrack> tracksFor({String? subjectId, int? grade}) {
  final set = <CurriculumTrack>{};
  for (final l in kLessons) {
    if (subjectId != null && l.subjectId != subjectId) continue;
    if (grade != null && l.grade != grade) continue;
    set.add(l.track);
  }
  final list = set.toList();
  list.sort((a, b) => a.index.compareTo(b.index));
  return list;
}

List<Lesson> lessonsFor(String subjectId, int grade) {
  return kLessons
      .where((l) => l.subjectId == subjectId && l.grade == grade)
      .toList();
}

List<Lesson> lessonsForSubject(String subjectId) {
  return kLessons.where((l) => l.subjectId == subjectId).toList();
}

Lesson? lessonById(String id) {
  try {
    return kLessons.firstWhere((l) => l.id == id);
  } catch (_) {
    return null;
  }
}

const List<String> kDailyQuotes = [
  '今天也要開開心心學習喔！',
  '失敗是成功之母，再試一次！',
  '閱讀是打開世界的鑰匙 🔑',
  '每一天，進步一點點！',
  '好習慣從今天開始養成 🌱',
  '相信自己，你可以的！',
];
