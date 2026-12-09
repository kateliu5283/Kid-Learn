import '../../models/lesson.dart';
import '../chinese/primer/primer_builder.dart';
import 'character_sets.dart';

/// 把課程裡的生字／複習符號轉成手寫字庫。
CharacterSet? writingSetFor(Lesson lesson) {
  if (lesson.writingPractice.isEmpty) return null;
  final publisher = lesson.publisher?.label;
  final name = publisher == null ? lesson.title : '$publisher・${lesson.title}';
  final unitLabel =
      isPrimerReviewLesson(lesson) ? '個複習符號' : '個生字';
  return CharacterSet(
    id: 'hw-${lesson.id}',
    name: name,
    description:
        '${lesson.editionLabel}　${lesson.writingPractice.length} $unitLabel',
    grade: lesson.grade,
    characters: [
      for (final glyph in lesson.writingPractice)
        CharacterItem(
          char: glyph.char,
          zhuyin: glyph.zhuyin,
          meaning: glyph.meaning,
          strokes: glyph.strokes,
        ),
    ],
  );
}

List<CharacterSet> writingSetsFor(Iterable<Lesson> lessons) {
  return [
    for (final lesson in lessons)
      if (writingSetFor(lesson) case final set?) set,
  ];
}
