// The page shown after the last quiz question: the score, the list of
// mistakes and the three buttons. Retry closes this page with a result the
// quiz tab understands, and Open dictionary jumps to the Dictionary tab.

import 'package:flutter/material.dart';

import 'package:final_project/data/tab_navigator.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/primary_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';

/// The result this page returns when the user wants another quiz.
const String quizRetryResult = 'retry';

/// Which tab of the app shell holds the dictionary.
const int dictionaryTabIndex = 3;

/// The result page of one finished quiz.
class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.mistakes,
  });

  /// How many questions the user answered correctly.
  final int score;

  /// How many questions the quiz had.
  final int total;

  /// The questions the user answered wrongly.
  final List<QuizQuestion> mistakes;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

/// Holds whether the list of mistakes is open.
class _QuizResultScreenState extends State<QuizResultScreen> {
  /// True while the list of mistakes is open.
  bool _showMistakes = false;

  /// Opens and closes the list of mistakes.
  void _toggleMistakes() {
    setState(() {
      _showMistakes = !_showMistakes;
    });
  }

  /// Closes this page and asks the quiz tab for a new quiz.
  void _retryQuiz() {
    Navigator.pop(context, quizRetryResult);
  }

  /// Goes back to the first page of the app and opens the Dictionary tab.
  void _openDictionary() {
    Navigator.popUntil(context, (Route<dynamic> route) => route.isFirst);
    void Function(int index)? goToTab = TabNavigator.instance.goToTab;
    if (goToTab != null) {
      // The app shell put its tab switching method here when it started.
      goToTab(dictionaryTabIndex);
    }
  }

  /// Returns the short line under the score.
  String _scoreComment() {
    if (widget.score == widget.total) {
      return 'Every answer was right. Well done.';
    }
    if (widget.score * 2 >= widget.total) {
      return 'Good work. Review the mistakes below.';
    }
    return 'Keep practising. Review the mistakes below.';
  }

  /// Builds the big score card.
  Widget _buildScoreCard() {
    return AppCard(
      child: Column(
        children: [
          const SectionLabel(text: 'Your score'),
          const SizedBox(height: 8),
          Text(
            'Score ${widget.score} / ${widget.total}',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _scoreComment(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// Builds one row of the mistake list. A plain Row is used instead of a
  /// ListTile, because a ListTile gives its leading widget a fixed height
  /// and the small sign picture is a little taller than that.
  Widget _buildMistakeRow(QuizQuestion question) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: SignPlaceholderImage(
              label: question.sign.label,
              isCompact: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Correct answer: ${question.correctLabel()}',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Open this sign in the dictionary to practise it.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the list of wrong answers.
  Widget _buildMistakeList() {
    if (widget.mistakes.isEmpty) {
      return AppCard(
        child: const Text(
          'No mistakes in this quiz.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
      );
    }
    return AppCard(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.mistakes.length,
        separatorBuilder: (BuildContext listContext, int index) {
          return const Divider();
        },
        itemBuilder: (BuildContext listContext, int index) {
          return _buildMistakeRow(widget.mistakes[index]);
        },
      ),
    );
  }

  /// Returns the text of the review button.
  String _reviewButtonLabel() {
    if (_showMistakes) {
      return 'Hide mistakes';
    }
    return 'Review mistakes';
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScoreCard(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: _reviewButtonLabel(),
              icon: Icons.fact_check_outlined,
              onPressed: _toggleMistakes,
            ),
          ),
          if (_showMistakes) const SizedBox(height: 12),
          if (_showMistakes) _buildMistakeList(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Retry',
              icon: Icons.replay,
              onPressed: _retryQuiz,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Open dictionary',
              icon: Icons.menu_book_outlined,
              onPressed: _openDictionary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AslHeader(
            title: 'Quiz Result',
            pageKey: 'learn',
            showBackButton: true,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
