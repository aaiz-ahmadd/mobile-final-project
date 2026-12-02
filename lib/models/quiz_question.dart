// The plain data class for one quiz question.
// It carries the sign whose picture is shown, the four answer labels in the
// order they appear on screen, and which of those answers is the right one.

import 'package:final_project/models/sign.dart';

/// One question of a Learn quiz.
class QuizQuestion {
  const QuizQuestion({
    required this.sign,
    required this.options,
    required this.correctIndex,
  });

  /// The sign the question shows a picture of.
  final Sign sign;

  /// The four answer labels, already shuffled.
  final List<String> options;

  /// Which answer in options is the correct one, counting from 0.
  final int correctIndex;

  /// Returns the label of the correct answer.
  String correctLabel() {
    return options[correctIndex];
  }
}
