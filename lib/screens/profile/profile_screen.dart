// The Profile page, opened from the Profile button in the page header.
// In this first step it is only the page frame with a back button.
// The form, the badge preview and the settings are added in a later step.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/coming_soon_view.dart';

/// The Profile page of ASL Coms.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // This page is pushed on top of the shell, so it shows a back
          // button and hides the Profile button we arrived from.
          const AslHeader(
            title: 'Profile',
            pageKey: 'profile',
            showBackButton: true,
            showProfileButton: false,
          ),
          const Expanded(
            child: ComingSoonView(
              icon: Icons.person_outline,
              description: 'Your name, ID badge and app settings live here.',
            ),
          ),
        ],
      ),
    );
  }
}
