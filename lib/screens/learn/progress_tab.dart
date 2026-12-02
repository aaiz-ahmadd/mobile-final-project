// The Progress tab of the Learn page. It reads the finished quizzes out of
// ProgressStore and shows how many quizzes were taken, the best score, the
// average accuracy and the signs that go wrong most often.

import 'package:flutter/material.dart';

import 'package:final_project/data/progress_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';

/// How many weak signs the list shows.
const int weakestSignsShown = 5;

/// The progress tab of the Learn page.
class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

/// Redraws the progress numbers after the user resets them.
class _ProgressTabState extends State<ProgressTab> {
  /// Asks the user to confirm, then forgets every quiz result.
  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset progress?'),
          content: const Text(
            'This forgets every quiz score and every mistake.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _resetProgress(dialogContext),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }

  /// Closes the dialog and empties the progress store.
  void _resetProgress(BuildContext dialogContext) {
    Navigator.pop(dialogContext);
    ProgressStore.instance.clearAll();
    // The numbers come from the store, so an empty setState redraws them.
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Progress reset')));
  }

  /// Builds one row of the numbers card.
  Widget _buildNumberRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the card with the three numbers.
  Widget _buildNumbersCard() {
    ProgressStore store = ProgressStore.instance;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Your quizzes'),
          _buildNumberRow('Quizzes taken', '${store.attempts.length}'),
          _buildNumberRow('Best score', '${store.bestScore()} / 5'),
          _buildNumberRow(
            'Average accuracy',
            '${store.averageAccuracyPercent()} %',
          ),
        ],
      ),
    );
  }

  /// Builds one row of the weakest signs list.
  Widget _buildWeakSignRow(String signId) {
    Sign? sign = findSignById(signId);
    String label = signId;
    if (sign != null) {
      // The sign is in the dictionary, so its own label is shown.
      label = sign.label;
    }
    int mistakes = ProgressStore.instance.mistakeCountFor(signId);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.primaryLight,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(label),
      trailing: Text('$mistakes wrong'),
    );
  }

  /// Builds the card with the signs that go wrong most often.
  Widget _buildWeakSignsCard(List<String> weakestSignIds) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Weakest signs'),
          const SizedBox(height: 4),
          if (weakestSignIds.isEmpty)
            const Text(
              'No wrong answers yet.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          if (weakestSignIds.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: weakestSignIds.length,
              separatorBuilder: (BuildContext listContext, int index) {
                return const Divider();
              },
              itemBuilder: (BuildContext listContext, int index) {
                return _buildWeakSignRow(weakestSignIds[index]);
              },
            ),
        ],
      ),
    );
  }

  /// Builds the message shown before the first quiz is finished.
  Widget _buildEmptyState() {
    return AppCard(
      child: Column(
        children: [
          const Icon(Icons.insights, size: 44, color: AppColors.textMuted),
          const SizedBox(height: 10),
          const Text(
            'No quizzes yet. Take a quiz to see your progress here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ProgressStore store = ProgressStore.instance;
    bool hasAttempts = store.attempts.isNotEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasAttempts) _buildEmptyState(),
          if (hasAttempts) _buildNumbersCard(),
          if (hasAttempts) const SizedBox(height: 12),
          if (hasAttempts)
            _buildWeakSignsCard(store.weakestSignIds(weakestSignsShown)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Reset progress',
              icon: Icons.delete_outline,
              onPressed: _confirmReset,
            ),
          ),
        ],
      ),
    );
  }
}
