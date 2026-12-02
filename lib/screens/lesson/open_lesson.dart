import 'package:flutter/material.dart';
import '../../models/lesson.dart';
import '../lesson_detail_screen.dart';
import 'preview_screen.dart';

/// 進入單元時先放好步驟選單，再立刻打開預習。
/// 孩子第一眼是預習；按返回仍能看到學習、手寫、測驗、複習。
void openLesson(BuildContext context, Lesson lesson) {
  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => LessonDetailScreen(lesson: lesson),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: const Duration(milliseconds: 250),
    ),
  );
  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => PreviewScreen(lesson: lesson),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: const Duration(milliseconds: 250),
    ),
  );
}
