// One lesson: a PageView that walks through every sign of a category, one
// sign per page, with the picture, the tags, the notes and the steps. The
// PageController is disposed when the page closes.

import 'package:flutter/material.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/learn/camera_practice_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The lesson page of one category.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.category});

  /// 'alphabet', 'greetings' or 'everyday'.
  final String category;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

/// Holds the page controller and which sign of the lesson is on screen.
class _LessonScreenState extends State<LessonScreen> {
  /// Moves the PageView when the Previous and Next buttons are tapped.
  final PageController _pageController = PageController();

  /// The signs of this lesson.
  List<Sign> _signs = [];

  /// Which sign is on screen, counting from 0.
  int _signIndex = 0;

  @override
  void initState() {
    super.initState();
    _signs = _signsOfCategory(widget.category);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Returns every sign of this lesson category.
  List<Sign> _signsOfCategory(String category) {
    List<Sign> signs = [];
    for (Sign sign in allSigns) {
      if (sign.category == category) {
        signs.add(sign);
      }
    }
    return signs;
  }

  /// Keeps the page number after a swipe.
  void _onPageChanged(int index) {
    setState(() {
      _signIndex = index;
    });
  }

  /// Slides to the sign before this one.
  void _showPreviousSign() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// Slides to the sign after this one.
  void _showNextSign() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// Returns the Previous action, or null on the first sign.
  VoidCallback? _previousSignAction() {
    if (_signIndex <= 0) {
      return null;
    }
    return _showPreviousSign;
  }

  /// Returns the Next action, or null on the last sign.
  VoidCallback? _nextSignAction() {
    if (_signIndex >= _signs.length - 1) {
      return null;
    }
    return _showNextSign;
  }

  /// Opens the camera practice page for a letter. Words have no practice
  /// page yet, because the sign model only knows the 26 letters.
  void _practiseThisSign() {
    Sign sign = _signs[_signIndex];
    if (sign.category != 'alphabet') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Practice is available for letters only')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return CameraPracticeScreen(letter: sign.label);
        },
      ),
    );
  }

  /// Builds one numbered row for every step of a sign.
  List<Widget> _buildStepRows(Sign sign) {
    List<Widget> rows = [];
    for (int index = 0; index < sign.steps.length; index++) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${index + 1}.  ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Expanded(child: Text(sign.steps[index])),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  /// Builds the page of one sign.
  Widget _buildSignPage(Sign sign) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: Center(child: SignPlaceholderImage(label: sign.label)),
                ),
                const SizedBox(height: 10),
                Text(
                  sign.label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TagPill(text: categoryTagLabel(sign.category)),
              TagPill(text: handsTagLabel(sign.hands)),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(text: 'How to sign'),
                const SizedBox(height: 8),
                Text(
                  sign.notes,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildStepRows(sign),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the swipeable list of sign pages.
  Widget _buildPageView() {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: _onPageChanged,
      itemCount: _signs.length,
      itemBuilder: (BuildContext pageContext, int index) {
        return _buildSignPage(_signs[index]);
      },
    );
  }

  /// Builds the counter and the three buttons under the pages.
  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Text(
            '${_signIndex + 1} of ${_signs.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedActionButton(
                  label: 'Previous',
                  onPressed: _previousSignAction(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedActionButton(
                  label: 'Next',
                  onPressed: _nextSignAction(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Practice this sign',
              icon: Icons.camera_alt_outlined,
              onPressed: _practiseThisSign,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the message shown when a lesson has no signs at all.
  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No signs in this lesson yet.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AslHeader(
            title: lessonTitleFor(widget.category),
            pageKey: 'learn',
            showBackButton: true,
          ),
          if (_signs.isEmpty) Expanded(child: _buildEmptyState()),
          if (_signs.isNotEmpty) Expanded(child: _buildPageView()),
          if (_signs.isNotEmpty) _buildControls(),
        ],
      ),
    );
  }
}

/// Returns the page title of a lesson category.
String lessonTitleFor(String category) {
  if (category == 'greetings') {
    return 'Greetings';
  }
  if (category == 'everyday') {
    return 'Everyday Phrases';
  }
  return 'Alphabet';
}
