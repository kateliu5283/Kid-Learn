import '../../models/lesson.dart';
import '../../models/question.dart';

/// 題幹是不是在考除法。平分的文字題不算，要等課本出現除法符號再練。
bool promptUsesDivision(String prompt) {
  return prompt.contains('÷') || prompt.contains('除以') || prompt.contains('除法');
}

/// 進度還沒走到該版本的除法課時，先把除法題拿掉。
List<Question> gateDivisionQuestions(
  List<Question> questions, {
  required bool allowDivision,
}) {
  if (allowDivision) return questions;
  return [
    for (final question in questions)
      if (!promptUsesDivision(question.prompt)) question,
  ];
}

/// 這一課是不是該版本的除法或平分單元。
bool lessonIntroducesDivision(Lesson lesson) {
  return _divisionLessonTitles.contains(lesson.title);
}

/// 這個版本裡，哪一課開始算學過除法。
/// 二年級各版的平分單元位置不同；三年級以後才有正式的除法單元。
const _divisionLessonTitles = {
  '分分看',
  '分東西',
  '分裝與平分',
  '除法',
  '整數的除法',
  '乘法與除法',
  '乘與除',
  '乘除的應用',
  '多位數的乘與除',
};

/// 依孩子實際在讀的版本，看進度有沒有走到該版的除法課。
/// 還沒選過任何版本課，或停在除法課之前，就不算出過除法。
bool hasReachedDivision({
  required Iterable<Lesson> lessons,
  required int grade,
  required bool Function(String lessonId) hasStudied,
}) {
  final math = lessons.where(
    (lesson) =>
        lesson.subjectId == 'math' &&
        lesson.grade == grade &&
        lesson.publisher != null,
  );
  final studied = math.where((lesson) => hasStudied(lesson.id)).toList();
  final publishers = _dominantPublishers(studied);
  if (publishers.isEmpty) return false;

  for (final publisher in publishers) {
    final own = math.where((lesson) => lesson.publisher == publisher);
    final gates =
        own.where((lesson) => _divisionLessonTitles.contains(lesson.title));
    for (final gate in gates) {
      if (hasStudied(gate.id)) return true;
      final unit = gate.unit;
      if (unit == null) continue;
      final furthest = own
          .where(
            (lesson) =>
                lesson.semester == gate.semester &&
                lesson.unit != null &&
                hasStudied(lesson.id),
          )
          .fold<int>(0, (maxUnit, lesson) => max(maxUnit, lesson.unit!));
      if (furthest >= unit) return true;
    }
  }
  return false;
}

int max(int a, int b) => a > b ? a : b;

/// 學過最多課的版本。平手時都保留，避免漏掉已經走到除法的那一版。
Set<TextbookPublisher> _dominantPublishers(List<Lesson> studied) {
  final counts = <TextbookPublisher, int>{};
  for (final lesson in studied) {
    final publisher = lesson.publisher;
    if (publisher == null) continue;
    counts[publisher] = (counts[publisher] ?? 0) + 1;
  }
  if (counts.isEmpty) return {};
  var most = 0;
  for (final count in counts.values) {
    if (count > most) most = count;
  }
  return {
    for (final entry in counts.entries)
      if (entry.value == most) entry.key,
  };
}
