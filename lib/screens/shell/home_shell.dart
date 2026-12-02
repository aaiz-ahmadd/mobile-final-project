// The main screen of the app. It holds the six-tab bottom navigation bar
// and swaps the body when the user taps a tab. The app starts on the
// Dictionary tab. It also lends its tab switching method to TabNavigator,
// so a pushed screen can send the user to another tab.

import 'package:flutter/material.dart';

import 'package:final_project/data/tab_navigator.dart';
import 'package:final_project/screens/dictionary/dictionary_screen.dart';
import 'package:final_project/screens/sos/sos_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/coming_soon_view.dart';

/// The app shell with the six tabs of ASL Coms.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// Which tab is open. 3 is the Dictionary tab, where the app starts.
  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
    // Other screens cannot reach this state object, so the tab switching
    // method is handed to TabNavigator, which every screen can read.
    TabNavigator.instance.goToTab = _onTabSelected;
  }

  @override
  void dispose() {
    // The method belongs to a state object that is going away, so it must
    // not be left behind in TabNavigator.
    TabNavigator.instance.goToTab = null;
    super.dispose();
  }

  /// Remembers the tab the user tapped and rebuilds the body.
  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Builds one of the five tabs that are not finished yet.
  Widget _buildPlaceholderPage(
    String title,
    String pageKey,
    IconData icon,
    String description,
  ) {
    return Column(
      children: [
        AslHeader(title: title, pageKey: pageKey),
        Expanded(
          child: ComingSoonView(icon: icon, description: description),
        ),
      ],
    );
  }

  /// Returns the page that belongs to the tab the user selected.
  Widget _buildCurrentPage() {
    if (_selectedIndex == 0) {
      return _buildPlaceholderPage(
        'Communication Hub',
        'connect',
        Icons.forum_outlined,
        'Chat and video calls with live sign captions.',
      );
    }
    if (_selectedIndex == 1) {
      return _buildPlaceholderPage(
        'Live Translator',
        'translate',
        Icons.sign_language,
        'Live camera sign-to-text translation.',
      );
    }
    if (_selectedIndex == 2) {
      return _buildPlaceholderPage(
        'Learn & Practice',
        'learn',
        Icons.school_outlined,
        'Lessons, quizzes and camera practice.',
      );
    }
    if (_selectedIndex == 3) {
      return const DictionaryScreen();
    }
    if (_selectedIndex == 4) {
      return const SosScreen();
    }
    return _buildPlaceholderPage(
      'Sound Alerts',
      'alerts',
      Icons.hearing,
      'Sound alerts for alarms, sirens and doorbells.',
    );
  }

  /// Builds the six destinations of the bottom navigation bar.
  List<NavigationDestination> _buildDestinations() {
    return const [
      NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Connect'),
      NavigationDestination(
        icon: Icon(Icons.sign_language),
        label: 'Translate',
      ),
      NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Learn'),
      NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        label: 'Dictionary',
      ),
      // The SOS icon stays red in every state, so it is easy to find fast.
      NavigationDestination(
        icon: Icon(Icons.sos, color: AppColors.danger),
        selectedIcon: Icon(Icons.sos, color: AppColors.danger),
        label: 'SOS',
      ),
      NavigationDestination(icon: Icon(Icons.hearing), label: 'Alerts'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildCurrentPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _buildDestinations(),
      ),
    );
  }
}
