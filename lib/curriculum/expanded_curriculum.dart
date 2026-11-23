import '../models/lesson.dart';
import 'english/nani_english.dart';
import 'expanded/supplementary_domains.dart';
import 'expanded/math_upper_primary.dart';
import 'expanded/chinese_upper_primary.dart';
import 'grade3/grade3_domains.dart';
import 'grade4/grade4_domains.dart';
import 'grade5/grade5_domains.dart';
import 'grade6/grade6_domains.dart';

/// 108 課綱擴充：英語與社會、綜合 1～6 年級；自然 2～6 年級；數學 3～6 年級；國語 5～6 年級（皆含上下學期單元）。
/// 三到六年級的英語、自然、社會改由康軒、翰林、南一的單元提供。
final List<Lesson> kExpanded108Lessons = [
  ...buildSupplementaryDomainLessons(),
  ...buildMathUpperPrimaryLessons(),
  ...buildChineseUpperPrimaryLessons(),
  ...kGrade3DomainLessons,
  ...kGrade4DomainLessons,
  ...kGrade5DomainLessons,
  ...kGrade6DomainLessons,
  ...kNaniEnglishLessons,
];
