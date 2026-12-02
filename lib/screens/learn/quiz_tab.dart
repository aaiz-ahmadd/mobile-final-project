// The Quiz tab of the Learn page. It shows the setup card first, then one
// question at a time with four answers. The questions come from
// quiz_builder.dart, and the finished quiz is saved in ProgressStore.

// Random comes from dart:math, so every quiz asks different questions.
import 'dart:math';

import 'package:flutter/material.dart';

import 'package:final_project/data/progress_store.dart';
import 'package:final_project/data/quiz_builder.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/screens/learn/quiz_result_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/primary_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';

/// The quiz tab of the Learn page.
class QuizTab extends StatefulWidget {
  const QuizTab({super.key});

  @override
  State<QuizTab> createState() => _QuizTabState();
}

/// Holds the quiz settings, the questions and the answers so far.
class _QuizTabState extends State<QuizTab> {
  /// The chosen category: 'alphabet', 'greetings' or 'everyday'.
  String _category = 'alphabet';

  /// The chosen difficulty: 'beginner' or 'intermediate'.
  String _difficulty = 'beginner';

  /// True while a quiz is being answered.
  bool _isRunning = false;

  /// The questions of the running quiz.
  List<QuizQuestion> _questions = [];

  /// The questions the user answered wrongly, for the result page.
  List<QuizQuestion> _mistakes = [];

  /// Which question is on screen, counting from 0.
  int _questionIndex = 0;

  /// How many answers were right so far.
  int _score = 0;

  /// Which answer the user tapped, or null before they tap one.
  int? _selectedOptionIndex;

  /// True once Submit answer was tapped for this question.
  bool _hasAnswered = false;

  /// Switches the category dropdown.
  void _onCategoryChanged(String? category) {
    if (category == null) {
      return;
    }
    setState(() {
      _category = category;
    });
  }

  /// Switches the difficulty dropdown.
  void _onDifficultyChanged(String? difficulty) {
    if (difficulty == null) {
      return;
    }
    setState(() {
      _difficulty = difficulty;
    });
  }

  /// Builds a new quiz and shows the first question.
  void _startQuiz() {
    // Random() without a seed gives a different quiz every time.
    List<QuizQuestion> questions = buildQuiz(
      _category,
      _difficulty,
      questionsPerQuiz,
      Random(),
    );
    setState(() {
      _questions = questions;
      _mistakes = [];
      _questionIndex = 0;
      _score = 0;
      _selectedOptionIndex = null;
      _hasAnswered = false;
      _isRunning = true;
    });
  }

  /// Remembers the answer the user tapped.
  void _onOptionTapped(int index) {
    if (_hasAnswered) {
      return;
    }
    setState(() {
      _selectedOptionIndex = index;
    });
  }

  /// Checks the answer, colors the buttons and counts the score.
  void _submitAnswer() {
    if (_selectedOptionIndex == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pick an answer first')));
      return;
    }
    QuizQuestion question = _questions[_questionIndex];
    // The index is not null here, because of the check above.
    bool isCorrect = _selectedOptionIndex! == question.correctIndex;
    if (!isCorrect) {
      ProgressStore.instance.addMistake(question.sign.id);
      _mistakes.add(question);
    }
    setState(() {
      _hasAnswered = true;
      if (isCorrect) {
        _score = _score + 1;
      }
    });
  }

  /// Moves to the next question, or ends the quiz after the last one.
  Future<void> _goToNextQuestion() async {
    if (_questionIndex >= _questions.length - 1) {
      await _finishQuiz();
      return;
    }
    setState(() {
      _questionIndex = _questionIndex + 1;
      _selectedOptionIndex = null;
      _hasAnswered = false;
    });
  }

  /// Saves the attempt and opens the result page. Retry starts a new quiz
  /// with the same settings, anything else goes back to the setup card.
  Future<void> _finishQuiz() async {
    ProgressStore.instance.addAttempt(
      QuizAttempt(
        category: _category,
        difficulty: _difficulty,
        score: _score,
        total: _questions.length,
      ),
    );
    String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return QuizResultScreen(
            score: _score,
            total: _questions.length,
            mistakes: _mistakes,
          );
        },
      ),
    );
    if (!mounted) {
      return;
    }
    if (result == quizRetryResult) {
      _startQuiz();
      return;
    }
    setState(() {
      _isRunning = false;
    });
  }

  /// Does what the big button under the answers says.
  Future<void> _onActionPressed() async {
    if (!_hasAnswered) {
      _submitAnswer();
      return;
    }
    await _goToNextQuestion();
  }

  /// Returns the text of the big button under the answers.
  String _actionButtonLabel() {
    if (!_hasAnswered) {
      return 'Submit answer';
    }
    if (_questionIndex >= _questions.length - 1) {
      return 'See result';
    }
    return 'Next';
  }

  /// Picks the background color of one answer button.
  Color _answerColor(int index) {
    if (_hasAnswered && index == _questions[_questionIndex].correctIndex) {
      return AppColors.success;
    }
    if (_hasAnswered && index == _selectedOptionIndex) {
      return AppColors.danger;
    }
    if (!_hasAnswered && index == _selectedOptionIndex) {
      return AppColors.primaryDark;
    }
    return AppColors.surface;
  }

  /// Picks the text color of one answer button.
  Color _answerTextColor(int index) {
    if (_answerColor(index) == AppColors.surface) {
      return AppColors.textPrimary;
    }
    return Colors.white;
  }

  /// Builds the menu entries of the category dropdown.
  List<DropdownMenuItem<String>> _buildCategoryItems() {
    List<DropdownMenuItem<String>> items = [];
    for (String category in quizCategories) {
      items.add(
        DropdownMenuItem<String>(
          value: category,
          child: Text(quizCategoryLabel(category)),
        ),
      );
    }
    return items;
  }

  /// Builds the menu entries of the difficulty dropdown.
  List<DropdownMenuItem<String>> _buildDifficultyItems() {
    List<DropdownMenuItem<String>> items = [];
    for (String difficulty in quizDifficulties) {
      items.add(
        DropdownMenuItem<String>(
          value: difficulty,
          child: Text(quizDifficultyLabel(difficulty)),
        ),
      );
    }
    return items;
  }

  /// Builds one labelled dropdown of the setup card.
  Widget _buildDropdownRow(
    String label,
    String value,
    List<DropdownMenuItem<String>> items,
    void Function(String?) onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              items: items,
              isExpanded: true,
              underline: const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the card that sets up a quiz.
  Widget _buildSetupCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Start a quiz'),
          const SizedBox(height: 4),
          const Text(
            'Five questions about the signs of one lesson.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          _buildDropdownRow(
            'Category',
            _category,
            _buildCategoryItems(),
            _onCategoryChanged,
          ),
          const SizedBox(height: 12),
          _buildDropdownRow(
            'Difficulty',
            _difficulty,
            _buildDifficultyItems(),
            _onDifficultyChanged,
          ),
          const SizedBox(height: 8),
          const Text(
            'Intermediate uses look-alike signs as the wrong answers.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(label: 'Start quiz', onPressed: _startQuiz),
          ),
        ],
      ),
    );
  }

  /// Builds the question counter, the score and the progress bar.
  Widget _buildProgressHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Question ${_questionIndex + 1} of ${_questions.length}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'Score $_score',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (_questionIndex + 1) / _questions.length,
          backgroundColor: AppColors.border,
          color: AppColors.primary,
        ),
      ],
    );
  }

  /// Builds the card with the picture of the sign and the question.
  Widget _buildQuestionCard() {
    QuizQuestion question = _questions[_questionIndex];
    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: Center(
              // showLabel is false, because the label is the answer.
              child: SignPlaceholderImage(
                label: question.sign.label,
                showLabel: false,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            quizPromptFor(_category),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds one answer button.
  Widget _buildAnswerButton(int index) {
    QuizQuestion question = _questions[_questionIndex];
    return ElevatedButton(
      onPressed: () => _onOptionTapped(index),
      style: ElevatedButton.styleFrom(
        backgroundColor: _answerColor(index),
        foregroundColor: _answerTextColor(index),
        elevation: 0,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(
        question.options[index],
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  /// Builds the two by two grid of answers.
  Widget _buildAnswerGrid() {
    QuizQuestion question = _questions[_questionIndex];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: question.options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.4,
      ),
      itemBuilder: (BuildContext gridContext, int index) {
        return _buildAnswerButton(index);
      },
    );
  }

  /// Builds the question view of a running quiz.
  Widget _buildQuestionView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressHeader(),
        const SizedBox(height: 12),
        _buildQuestionCard(),
        const SizedBox(height: 12),
        _buildAnswerGrid(),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: _actionButtonLabel(),
            onPressed: _onActionPressed,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_isRunning) _buildSetupCard(),
          if (_isRunning) _buildQuestionView(),
        ],
      ),
    );
  }
}
