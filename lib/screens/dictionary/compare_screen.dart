// The Compare page: pick two signs with the dropdowns, or tap one of the
// preset pairs of look-alike signs, and see them next to each other.
// It is opened from the Dictionary page and from the detail page.

import 'package:flutter/material.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The page that shows two signs side by side.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.leftSign, this.rightSign});

  /// The sign to show on the left, or null when nothing is chosen yet.
  final Sign? leftSign;

  /// The sign to show on the right, or null when nothing is chosen yet.
  final Sign? rightSign;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

/// Holds the two signs the user picked to compare.
class _CompareScreenState extends State<CompareScreen> {
  /// The id chosen in the left dropdown, or null when it is still empty.
  String? _leftSignId;

  /// The id chosen in the right dropdown, or null when it is still empty.
  String? _rightSignId;

  @override
  void initState() {
    super.initState();
    if (widget.leftSign != null) {
      // The sign is not null here, so reading its id is safe.
      _leftSignId = widget.leftSign!.id;
    }
    if (widget.rightSign != null) {
      // The sign is not null here, so reading its id is safe.
      _rightSignId = widget.rightSign!.id;
    }
  }

  /// Stores the sign chosen in the left dropdown.
  void _onLeftSignChanged(String? signId) {
    setState(() {
      _leftSignId = signId;
    });
  }

  /// Stores the sign chosen in the right dropdown.
  void _onRightSignChanged(String? signId) {
    setState(() {
      _rightSignId = signId;
    });
  }

  /// Fills both dropdowns from a preset pair chip.
  void _applyPreset(ComparePreset preset) {
    setState(() {
      _leftSignId = preset.leftId;
      _rightSignId = preset.rightId;
    });
  }

  /// Returns the sign behind a dropdown value, or null when none is chosen.
  Sign? _signForId(String? signId) {
    if (signId == null) {
      return null;
    }
    return findSignById(signId);
  }

  /// Returns the chip text of a preset pair, for example "M / N".
  String _presetLabel(ComparePreset preset) {
    return '${preset.leftId.toUpperCase()} / ${preset.rightId.toUpperCase()}';
  }

  /// Builds the menu entries, one for every sign in the dictionary.
  List<DropdownMenuItem<String>> _buildSignItems() {
    List<DropdownMenuItem<String>> items = [];
    for (Sign sign in allSigns) {
      items.add(
        DropdownMenuItem<String>(value: sign.id, child: Text(sign.label)),
      );
    }
    return items;
  }

  /// Builds one labelled dropdown of signs.
  Widget _buildSignDropdown(
    String title,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(text: title),
        const SizedBox(height: 6),
        Container(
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
            items: _buildSignItems(),
            isExpanded: true,
            underline: const SizedBox.shrink(),
            hint: const Text('Choose a sign'),
          ),
        ),
      ],
    );
  }

  /// Builds the row of preset pair chips.
  Widget _buildPresetChips() {
    List<Widget> chips = [];
    for (ComparePreset preset in comparePresets) {
      chips.add(
        ActionChip(
          label: Text(_presetLabel(preset)),
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          onPressed: () => _applyPreset(preset),
        ),
      );
    }
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  /// Builds one side of the comparison.
  Widget _buildSignColumn(Sign sign) {
    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 110,
            // The compare cards are half a screen wide, so they use the
            // smaller version of the placeholder image.
            child: Center(
              child: SignPlaceholderImage(label: sign.label, isCompact: true),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            sign.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TagPill(text: handsTagLabel(sign.hands)),
          const SizedBox(height: 8),
          Text(
            sign.notes,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// Builds a short hint card for when the two signs are not ready yet.
  Widget _buildHintCard(String message) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
    );
  }

  /// Builds the card that will hold the real difference notes later.
  Widget _buildDifferenceCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'How to tell them apart'),
          const SizedBox(height: 8),
          const Text(
            'Comparison notes coming soon.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// Builds the comparison itself, or the hint that replaces it.
  Widget _buildComparison() {
    Sign? leftSign = _signForId(_leftSignId);
    Sign? rightSign = _signForId(_rightSignId);
    if (leftSign == null || rightSign == null) {
      return _buildHintCard('Pick two signs to compare.');
    }
    // Both signs exist here, so they can be read directly.
    if (leftSign.id == rightSign.id) {
      return _buildHintCard('Pick two different signs.');
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildSignColumn(leftSign)),
            const SizedBox(width: 12),
            Expanded(child: _buildSignColumn(rightSign)),
          ],
        ),
        const SizedBox(height: 12),
        _buildDifferenceCard(),
      ],
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSignDropdown('Left sign', _leftSignId, _onLeftSignChanged),
          const SizedBox(height: 12),
          _buildSignDropdown('Right sign', _rightSignId, _onRightSignChanged),
          const SizedBox(height: 12),
          const SectionLabel(text: 'Look-alike pairs'),
          const SizedBox(height: 8),
          _buildPresetChips(),
          const SizedBox(height: 12),
          _buildComparison(),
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
            title: 'Compare Signs',
            pageKey: 'dictionary',
            showBackButton: true,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
