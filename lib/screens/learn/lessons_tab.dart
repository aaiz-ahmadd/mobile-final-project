// The Lessons tab of the Learn page: one card per lesson category with the
// number of signs inside it. Tapping a card opens the lesson pages.

import 'package:flutter/material.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/learn/lesson_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';

/// The list of lessons the user can open.
class LessonsTab extends StatelessWidget {
  const LessonsTab({super.key});

  /// Counts the signs of one lesson category.
  int _countSigns(String category) {
    int count = 0;
    for (Sign sign in allSigns) {
      if (sign.category == category) {
        count = count + 1;
      }
    }
    return count;
  }

  /// Opens the lesson pages of one category.
  void _openLesson(BuildContext context, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return LessonScreen(category: category);
        },
      ),
    );
  }

  /// Returns the one line description of a lesson.
  String _lessonDescription(String category) {
    if (category == 'greetings') {
      return 'Hello, thank you and the other polite signs.';
    }
    if (category == 'everyday') {
      return 'The words you need most often in a day.';
    }
    return 'Fingerspell the 26 letters of the alphabet.';
  }

  /// Builds one tappable lesson card.
  Widget _buildLessonCard(BuildContext context, String category) {
    int signCount = _countSigns(category);
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _openLesson(context, category),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(
                Icons.menu_book_outlined,
                color: AppColors.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lessonTitleFor(category),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _lessonDescription(category),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$signCount signs',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLessonCard(context, 'alphabet'),
          const SizedBox(height: 12),
          _buildLessonCard(context, 'greetings'),
          const SizedBox(height: 12),
          _buildLessonCard(context, 'everyday'),
        ],
      ),
    );
  }
}
