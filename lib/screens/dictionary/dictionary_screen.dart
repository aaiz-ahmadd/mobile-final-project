// The Dictionary tab, which is the main page of this build.
// In this first step it shows the page header and a small preview grid of
// sign cards. The search box, the filters and the full A-Z grid are added
// in the next step, together with the sign data.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_card.dart';

/// The ASL Dictionary page.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  /// The few labels shown in the preview grid of this step.
  final List<String> _previewLabels = ['A', 'B', 'C', 'D', 'E', 'F'];

  /// The label of the card the user tapped last, or '' when none is selected.
  String _selectedLabel = '';

  /// Remembers which preview card was tapped and highlights it.
  void _onCardTapped(String label) {
    setState(() {
      _selectedLabel = label;
    });
  }

  /// Builds the three column grid of preview sign cards.
  Widget _buildPreviewGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _previewLabels.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (BuildContext context, int index) {
        String label = _previewLabels[index];
        return SignCard(
          label: label,
          isSelected: label == _selectedLabel,
          onTap: () => _onCardTapped(label),
        );
      },
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Sign cards'),
          const SizedBox(height: 8),
          const Text(
            'Search, filters and the full A-Z grid are coming next.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 12),
          _buildPreviewGrid(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AslHeader(title: 'ASL Dictionary', pageKey: 'dictionary'),
        Expanded(child: _buildBody()),
      ],
    );
  }
}
