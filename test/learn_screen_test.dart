// Widget tests for the Learn page: the lesson pages, a full five question
// quiz in both difficulties, the result page with its mistake list, the
// progress numbers and the camera practice letter stepper.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/progress_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/learn/camera_practice_screen.dart';
import 'package:final_project/screens/learn/camera_practice_view.dart';
import 'package:final_project/screens/learn/learn_screen.dart';
import 'package:final_project/screens/learn/lesson_screen.dart';
import 'package:final_project/screens/learn/lessons_tab.dart';
import 'package:final_project/screens/learn/progress_tab.dart';
import 'package:final_project/screens/learn/quiz_result_screen.dart';
import 'package:final_project/screens/learn/quiz_tab.dart';
import 'package:final_project/theme/app_colors.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    clearAllStores();
    ProgressStore.instance.clearAll();
  });

  group('Lessons', () {
    testWidgets('shows the three lessons with their sign counts', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const LessonsTab()));
      await tester.pumpAndSettle();

      expect(find.text('Alphabet'), findsOneWidget);
      expect(find.text('Greetings'), findsOneWidget);
      expect(find.text('Everyday Phrases'), findsOneWidget);
      expect(find.text('26 signs'), findsOneWidget);
      expect(find.text('6 signs'), findsOneWidget);
      expect(find.text('14 signs'), findsOneWidget);
    });

    testWidgets('opens a lesson and walks through the signs', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const LessonsTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alphabet'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonScreen), findsOneWidget);
      expect(find.text('1 of 26'), findsOneWidget);
      expect(isButtonEnabled(tester, 'Previous'), isFalse);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 26'), findsOneWidget);
      expect(isButtonEnabled(tester, 'Previous'), isTrue);

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 26'), findsOneWidget);
    });

    testWidgets('Practice this sign opens the camera page for a letter', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const LessonScreen(category: 'alphabet')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice this sign'));
      await tester.pumpAndSettle();
      expect(find.byType(CameraPracticeScreen), findsOneWidget);
      expect(find.text('A'), findsWidgets);
    });

    testWidgets('Practice this sign refuses a word sign', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const LessonScreen(category: 'greetings')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice this sign'));
      await tester.pump();
      expect(
        find.text('Practice is available for letters only'),
        findsOneWidget,
      );
      expect(find.byType(CameraPracticeScreen), findsNothing);
      await clearSnackBars(tester);
    });
  });

  group('Camera practice', () {
    testWidgets('steps through the letters and wraps around after Z', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const CameraPracticeView(initialLetter: 'A')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Letter 1 of 26'), findsOneWidget);
      expect(find.text('Camera off'), findsOneWidget);
      expect(find.text('Camera practice coming soon'), findsOneWidget);
      expect(isButtonEnabled(tester, 'Previous letter'), isFalse);

      await tester.tap(find.text('Next letter'));
      await tester.pumpAndSettle();
      expect(find.text('Letter 2 of 26'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Letter 3 of 26'), findsOneWidget);

      await tester.tap(find.text('Previous letter'));
      await tester.pumpAndSettle();
      expect(find.text('Letter 2 of 26'), findsOneWidget);
    });

    testWidgets('starts on the letter it was given', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const CameraPracticeView(initialLetter: 'Z')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Letter 26 of 26'), findsOneWidget);
      expect(isButtonEnabled(tester, 'Next letter'), isFalse);

      // Skip starts again at A, so practising never runs into a dead end.
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Letter 1 of 26'), findsOneWidget);
    });
  });

  group('Quiz', () {
    testWidgets('runs five beginner questions and saves the attempt', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      expect(find.text('Start a quiz'), findsOneWidget);
      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of 5'), findsOneWidget);
      expect(
        find.text('Which letter does this sign represent?'),
        findsOneWidget,
      );
      // The label of the sign is hidden, so the picture cannot give the
      // answer away.
      expect(find.text('?'), findsOneWidget);

      int expectedScore = await answerWholeQuiz(tester);
      expect(find.byType(QuizResultScreen), findsOneWidget);
      expect(find.text('Score $expectedScore / 5'), findsOneWidget);

      expect(ProgressStore.instance.attempts.length, 1);
      expect(ProgressStore.instance.attempts[0].score, expectedScore);
      expect(ProgressStore.instance.attempts[0].total, 5);
      expect(ProgressStore.instance.attempts[0].difficulty, 'beginner');
      expect(countMistakes(), 5 - expectedScore);
    });

    testWidgets('runs an intermediate quiz with look-alike answers', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Beginner'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intermediate').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();

      int expectedScore = await answerWholeQuiz(tester);
      expect(find.text('Score $expectedScore / 5'), findsOneWidget);
      expect(ProgressStore.instance.attempts[0].difficulty, 'intermediate');
    });

    testWidgets('asks for an answer before Submit works', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit answer'));
      await tester.pump();
      expect(find.text('Pick an answer first'), findsOneWidget);
      expect(find.text('Question 1 of 5'), findsOneWidget);
      await clearSnackBars(tester);
    });

    testWidgets('colors the right answer green and a wrong pick red', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      await tester.tap(answerButtons().at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();

      int greenCount = 0;
      int redCount = 0;
      for (int index = 0; index < 4; index++) {
        Color color = answerButtonColor(tester, index);
        if (color == AppColors.success) {
          greenCount = greenCount + 1;
        }
        if (color == AppColors.danger) {
          redCount = redCount + 1;
        }
      }
      expect(greenCount, 1);
      expect(redCount <= 1, isTrue);
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('Retry starts a new quiz from the result page', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      await answerWholeQuiz(tester);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizResultScreen), findsNothing);
      expect(find.text('Question 1 of 5'), findsOneWidget);
    });

    testWidgets('going back from the result page shows the setup card', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const QuizTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      await answerWholeQuiz(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Start a quiz'), findsOneWidget);
    });
  });

  group('Quiz result page', () {
    testWidgets('lists the mistakes when Review mistakes is tapped', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(
          QuizResultScreen(
            score: 3,
            total: 5,
            mistakes: [buildTestQuestion('k'), buildTestQuestion('p')],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Score 3 / 5'), findsOneWidget);
      expect(find.text('Correct answer: K'), findsNothing);

      await tester.tap(find.text('Review mistakes'));
      await tester.pumpAndSettle();
      expect(find.text('Correct answer: K'), findsOneWidget);
      expect(find.text('Correct answer: P'), findsOneWidget);

      await tester.tap(find.text('Hide mistakes'));
      await tester.pumpAndSettle();
      expect(find.text('Correct answer: K'), findsNothing);
    });

    testWidgets('says so when there were no mistakes', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(
        wrapPage(const QuizResultScreen(score: 5, total: 5, mistakes: [])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Every answer was right. Well done.'), findsOneWidget);
      await tester.tap(find.text('Review mistakes'));
      await tester.pumpAndSettle();
      expect(find.text('No mistakes in this quiz.'), findsOneWidget);
    });
  });

  group('Progress', () {
    testWidgets('shows the empty state before the first quiz', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const ProgressTab()));
      await tester.pumpAndSettle();

      expect(
        find.text('No quizzes yet. Take a quiz to see your progress here.'),
        findsOneWidget,
      );
    });

    testWidgets('shows the numbers and the weakest signs', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      ProgressStore.instance.addAttempt(
        const QuizAttempt(
          category: 'alphabet',
          difficulty: 'beginner',
          score: 4,
          total: 5,
        ),
      );
      ProgressStore.instance.addAttempt(
        const QuizAttempt(
          category: 'alphabet',
          difficulty: 'beginner',
          score: 2,
          total: 5,
        ),
      );
      ProgressStore.instance.addMistake('m');
      ProgressStore.instance.addMistake('m');
      ProgressStore.instance.addMistake('n');

      await tester.pumpWidget(wrapPage(const ProgressTab()));
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
      expect(find.text('4 / 5'), findsOneWidget);
      expect(find.text('60 %'), findsOneWidget);
      expect(find.text('2 wrong'), findsOneWidget);
      expect(find.text('1 wrong'), findsOneWidget);
    });

    testWidgets('Reset progress asks first and then clears everything', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      ProgressStore.instance.addAttempt(
        const QuizAttempt(
          category: 'alphabet',
          difficulty: 'beginner',
          score: 4,
          total: 5,
        ),
      );
      ProgressStore.instance.addMistake('m');

      await tester.pumpWidget(wrapPage(const ProgressTab()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reset progress'));
      await tester.pumpAndSettle();
      expect(find.text('Reset progress?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(ProgressStore.instance.attempts.length, 1);

      await tester.tap(find.text('Reset progress'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(ProgressStore.instance.attempts, isEmpty);
      expect(ProgressStore.instance.mistakesBySignId, isEmpty);
      expect(
        find.text('No quizzes yet. Take a quiz to see your progress here.'),
        findsOneWidget,
      );
      await clearSnackBars(tester);
    });
  });

  group('Learn page', () {
    testWidgets('switches between the four tabs', (WidgetTester tester) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const LearnScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Learn & Practice'), findsOneWidget);
      expect(find.text('26 signs'), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Start a quiz'), findsOneWidget);

      await tester.tap(find.text('Camera Practice'));
      await tester.pumpAndSettle();
      expect(find.text('Letter 1 of 26'), findsOneWidget);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(
        find.text('No quizzes yet. Take a quiz to see your progress here.'),
        findsOneWidget,
      );
    });

    testWidgets('the Progress tab shows a quiz finished on the Quiz tab', (
      WidgetTester tester,
    ) async {
      useTallTestScreen(tester);
      await tester.pumpWidget(wrapPage(const LearnScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      int expectedScore = await answerWholeQuiz(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('Quizzes taken'), findsOneWidget);
      expect(find.text('$expectedScore / 5'), findsOneWidget);
    });
  });
}

/// Returns the finder of the four answer buttons of the running question.
Finder answerButtons() {
  return find.descendant(
    of: find.byType(GridView),
    matching: find.byType(ElevatedButton),
  );
}

/// Returns the background color of one answer button, so a test can see
/// which answer the quiz marked as right or wrong.
Color answerButtonColor(WidgetTester tester, int index) {
  ElevatedButton button = tester.widget<ElevatedButton>(
    answerButtons().at(index),
  );
  ButtonStyle? style = button.style;
  if (style == null) {
    return Colors.transparent;
  }
  WidgetStateProperty<Color?>? background = style.backgroundColor;
  if (background == null) {
    return Colors.transparent;
  }
  Color? color = background.resolve(<WidgetState>{});
  if (color == null) {
    return Colors.transparent;
  }
  return color;
}

/// Answers all five questions by always tapping the first answer, and
/// returns how many of those answers were right. The quiz is built with a
/// fresh Random every time, so the test cannot know the answers in advance
/// and reads the green color of the correct button instead.
Future<int> answerWholeQuiz(WidgetTester tester) async {
  int score = 0;
  for (int question = 0; question < 5; question++) {
    await tester.tap(answerButtons().at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();
    if (answerButtonColor(tester, 0) == AppColors.success) {
      score = score + 1;
    }
    if (question < 4) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
  }
  await tester.tap(find.text('See result'));
  await tester.pumpAndSettle();
  return score;
}

/// Counts every wrong answer saved in the progress store.
int countMistakes() {
  int total = 0;
  for (String signId in ProgressStore.instance.mistakesBySignId.keys) {
    total = total + ProgressStore.instance.mistakeCountFor(signId);
  }
  return total;
}

/// Builds one question about a sign id, for the result page tests.
QuizQuestion buildTestQuestion(String signId) {
  Sign? sign = findSignById(signId);
  Sign questionSign = sign!;
  return QuizQuestion(
    sign: questionSign,
    options: [questionSign.label, 'X', 'Y', 'Z'],
    correctIndex: 0,
  );
}

/// Tells whether the button with this label can be tapped.
bool isButtonEnabled(WidgetTester tester, String label) {
  Finder buttonFinder = find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((Widget widget) {
      return widget is OutlinedButton || widget is ElevatedButton;
    }),
  );
  Widget button = tester.widget(buttonFinder.first);
  if (button is OutlinedButton) {
    return button.onPressed != null;
  }
  ElevatedButton elevatedButton = button as ElevatedButton;
  return elevatedButton.onPressed != null;
}
