// The one shared record of how the user is doing in the Learn quizzes.
// The quiz tab writes one attempt here when a quiz ends and counts a
// mistake for every sign the user got wrong. The Progress tab reads it all
// back. It lives in memory only, so it starts empty after a restart.

/// One finished quiz.
class QuizAttempt {
  const QuizAttempt({
    required this.category,
    required this.difficulty,
    required this.score,
    required this.total,
  });

  /// 'alphabet', 'greetings' or 'everyday'.
  final String category;

  /// 'beginner' or 'intermediate'.
  final String difficulty;

  /// How many questions the user answered correctly.
  final int score;

  /// How many questions the quiz had.
  final int total;
}

/// Keeps the finished quizzes and the mistakes per sign.
class ProgressStore {
  // The one shared copy of the progress for the whole app.
  static final ProgressStore instance = ProgressStore._internal();
  ProgressStore._internal();

  /// Every quiz the user finished, oldest first.
  final List<QuizAttempt> attempts = [];

  /// How many times each sign was answered wrongly, keyed by sign id.
  final Map<String, int> mistakesBySignId = {};

  /// Saves one finished quiz.
  void addAttempt(QuizAttempt attempt) {
    attempts.add(attempt);
  }

  /// Counts one more wrong answer for this sign.
  void addMistake(String signId) {
    int currentCount = mistakeCountFor(signId);
    mistakesBySignId[signId] = currentCount + 1;
  }

  /// Returns how many times this sign was answered wrongly.
  int mistakeCountFor(String signId) {
    int? count = mistakesBySignId[signId];
    if (count != null) {
      return count;
    }
    return 0;
  }

  /// Returns the best score of all attempts, or 0 when there are none.
  int bestScore() {
    int best = 0;
    for (QuizAttempt attempt in attempts) {
      if (attempt.score > best) {
        best = attempt.score;
      }
    }
    return best;
  }

  /// Returns the average accuracy over every attempt, as a percentage.
  int averageAccuracyPercent() {
    int totalScore = 0;
    int totalQuestions = 0;
    for (QuizAttempt attempt in attempts) {
      totalScore = totalScore + attempt.score;
      totalQuestions = totalQuestions + attempt.total;
    }
    if (totalQuestions == 0) {
      return 0;
    }
    return (totalScore * 100 / totalQuestions).round();
  }

  /// Returns the sign ids with the most wrong answers, worst first, at most
  /// howMany of them. A plain selection sort is used, because the list is
  /// never longer than the 46 signs of the dictionary.
  List<String> weakestSignIds(int howMany) {
    List<String> signIds = [];
    for (String signId in mistakesBySignId.keys) {
      signIds.add(signId);
    }
    for (int outer = 0; outer < signIds.length; outer++) {
      int worstIndex = outer;
      for (int inner = outer + 1; inner < signIds.length; inner++) {
        if (mistakeCountFor(signIds[inner]) >
            mistakeCountFor(signIds[worstIndex])) {
          worstIndex = inner;
        }
      }
      String moved = signIds[outer];
      signIds[outer] = signIds[worstIndex];
      signIds[worstIndex] = moved;
    }
    List<String> worst = [];
    for (int index = 0; index < signIds.length && index < howMany; index++) {
      worst.add(signIds[index]);
    }
    return worst;
  }

  /// Forgets every attempt and every mistake. The Reset progress button and
  /// the tests both use this.
  void clearAll() {
    attempts.clear();
    mistakesBySignId.clear();
  }
}
