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
    this.onProfileClosed,
  });

  /// The large page title, for example "ASL Dictionary".
  final String title;

  /// Which Quick help tips to show, for example 'dictionary'.
  final String pageKey;

  /// True on pushed screens that need a back arrow.
  final bool showBackButton;

  /// False on the Profile screen itself, because we are already there.
  final bool showProfileButton;

  /// Called after the Profile page is closed again. A page that shows
  /// profile data, such as the SOS badge, passes a method that calls
  /// setState here, so the page does not keep showing the old values.
  final VoidCallback? onProfileClosed;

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

  /// Opens the Profile screen on top of the current page and tells the page
  /// underneath once the user comes back.
  Future<void> _openProfile(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return const ProfileScreen();
        },
      ),
    );
    if (onProfileClosed != null) {
      // The page that owns this header asked to be told, so it is called
      // here. The page itself checks whether it is still on screen.
      onProfileClosed!();
    }
  }

  /// Builds one small white outlined pill button for the header.
  Widget _buildPillButton(String label, VoidCallback onPressed) {
    return ConstrainedBox(
      // A header button never grows wider than 110, so the back arrow and
      // both buttons still fit on one row on a small phone, or when the
      // phone is set to a very large text size.
      constraints: const BoxConstraints(maxWidth: 110),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white70),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          // The pill looks 40 high, but Material keeps a 48 high tap area
          // around it, so it still passes the minimum touch target size.
          minimumSize: const Size(0, 40),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  /// Builds the top row of the header: the back arrow and the app label on
  /// the left, the two pill buttons on the right, all on one line.
  Widget _buildTopRow(BuildContext context) {
    return Row(
      children: [
        if (showBackButton)
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            tooltip: 'Back',
          ),
        // Expanded gives the label every pixel the buttons do not need,
        // which pushes the buttons to the right edge of the row.
        const Expanded(
          child: Text(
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
        ),
        _buildPillButton('Quick help', () => _openQuickHelp(context)),
        const SizedBox(width: 8),
        if (showProfileButton)
          _buildPillButton('Profile', () => _openProfile(context)),
      ],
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
        // The title is already 28 pixels tall. withClampedTextScaling lets
        // it grow with the system text size, but only up to 1.3 times, so
        // the header can never swallow the whole screen on a phone whose
        // text size is turned all the way up.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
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
      ),
    );
  }
}
