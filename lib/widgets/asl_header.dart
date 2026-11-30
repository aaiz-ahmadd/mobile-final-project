// The dark teal gradient header shown at the top of every page.
// It carries the small "ASL COMS" label, the Quick help and Profile buttons
// and the large page title, so every screen looks the same.

import 'package:flutter/material.dart';

import 'package:final_project/data/quick_help_data.dart';
import 'package:final_project/screens/profile/profile_screen.dart';
import 'package:final_project/theme/app_colors.dart';

/// The gradient page header used by every screen of ASL Coms.
class AslHeader extends StatelessWidget {
  const AslHeader({
    super.key,
    required this.title,
    required this.pageKey,
    this.showBackButton = false,
    this.showProfileButton = true,
  });

  /// The large page title, for example "ASL Dictionary".
  final String title;

  /// Which Quick help tips to show, for example 'dictionary'.
  final String pageKey;

  /// True on pushed screens that need a back arrow.
  final bool showBackButton;

  /// False on the Profile screen itself, because we are already there.
  final bool showProfileButton;

  /// Shows the Quick help tips of this page in a dialog.
  void _openQuickHelp(BuildContext context) {
    List<String> tips = quickHelpTipsFor(pageKey);
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Quick help'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildTipRows(tips),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  /// Builds one bullet row for every Quick help tip.
  List<Widget> _buildTipRows(List<String> tips) {
    List<Widget> rows = [];
    for (String tip in tips) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  '),
              Expanded(child: Text(tip)),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  /// Opens the Profile screen on top of the current page.
  void _openProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const ProfileScreen();
        },
      ),
    );
  }

  /// Builds one small white outlined pill button for the header.
  Widget _buildPillButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white70),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        // The pill looks 40 high, but Material keeps a 48 high tap area
        // around it, so it still passes the minimum touch target size.
        minimumSize: const Size(0, 40),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }

  /// Builds the left side of the header: the back arrow and the app label.
  Widget _buildAppLabel(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBackButton)
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            tooltip: 'Back',
          ),
        const Text(
          'ASL COMS',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  /// Builds the right side of the header: the two pill buttons.
  Widget _buildHeaderButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPillButton('Quick help', () => _openQuickHelp(context)),
        const SizedBox(width: 8),
        if (showProfileButton)
          _buildPillButton('Profile', () => _openProfile(context)),
      ],
    );
  }

  /// Builds the top row of the header. It is a Wrap, so on a very narrow
  /// phone the two buttons move to their own line instead of overflowing.
  Widget _buildTopRow(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [_buildAppLabel(context), _buildHeaderButtons(context)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.headerDark, AppColors.headerLight],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopRow(context),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
