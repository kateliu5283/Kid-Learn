import 'dart:math';

import '../models/question.dart';

/// 課後練習每一次進入固定抽出的題數。
const int kLessonQuizSessionSize = 5;

/// 這一課課後練習實際會出幾題（題庫不足時全出）。
int lessonQuizSessionSize(int bankSize) {
  if (bankSize <= 0) return 0;
  return min(kLessonQuizSessionSize, bankSize);
}

/// 從課題庫隨機抽出一次練習用的題目；不足 [kLessonQuizSessionSize] 則全出。
List<Question> sampleLessonQuizQuestions(
  List<Question> bank, {
  int count = kLessonQuizSessionSize,
  Random? random,
}) {
  if (bank.isEmpty || count <= 0) return const [];
  final take = min(count, bank.length);
  if (take >= bank.length) return List<Question>.from(bank);
  final shuffled = List<Question>.from(bank)..shuffle(random ?? Random());
  return shuffled.take(take).toList(growable: false);
}
