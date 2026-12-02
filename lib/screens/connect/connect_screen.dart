// The gate of the Connect tab. It shows the sign-in form while nobody is
// signed in and the Communication Hub once somebody is. The other five
// tabs work without an account, which is why only this tab has a gate.

import 'package:flutter/material.dart';

import 'package:final_project/data/auth_store.dart';
import 'package:final_project/screens/connect/connect_home_screen.dart';
import 'package:final_project/screens/connect/login_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';

/// The Connect tab, with or without an account.
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

/// Redraws the Connect tab when the user signs in or out.
class _ConnectScreenState extends State<ConnectScreen> {
  /// Redraws the tab after a sign-in, so the chats appear.
  void _onSignedIn() {
    setState(() {});
  }

  /// Redraws the tab when the user comes back from the Profile page,
  /// because the Sign out button lives there.
  void _onProfileClosed() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  /// Builds the page shown while nobody is signed in.
  Widget _buildSignInPage() {
    return Column(
      children: [
        AslHeader(
          title: 'Communication Hub',
          pageKey: 'connect',
          onProfileClosed: _onProfileClosed,
        ),
        Expanded(child: LoginScreen(onSignedIn: _onSignedIn)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthStore.instance.isSignedIn) {
      return Container(color: AppColors.background, child: _buildSignInPage());
    }
    return ConnectHomeScreen(onProfileClosed: _onProfileClosed);
  }
}
