// The Learn tab: the page header, a tab bar with four tabs and the body of
// the tab that is open. It owns the TabController so it can rebuild when
// the tab changes, which is what makes the Progress tab show the numbers of
// the quiz the user just finished.

import 'package:flutter/material.dart';

import 'package:final_project/screens/learn/camera_practice_view.dart';
import 'package:final_project/screens/learn/lessons_tab.dart';
import 'package:final_project/screens/learn/progress_tab.dart';
import 'package:final_project/screens/learn/quiz_tab.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';

/// The Learn and Practice page.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

// SingleTickerProviderStateMixin is required by Flutter for a TabController,
// because the tab indicator is an animation that needs a ticker.
class _LearnScreenState extends State<LearnScreen>
    with SingleTickerProviderStateMixin {
  /// The controller behind the tab bar and the tab bodies.
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // late is used here, because the controller needs this state object.
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  /// Rebuilds the page when another tab opens, so each tab reads fresh data.
  void _onTabChanged() {
    setState(() {});
  }

  /// Builds one tab title. The text may use two lines and is kept small,
  /// so all four tabs fit on a phone screen without scrolling the tab bar.
  Widget _buildTab(String title) {
    return Tab(
      child: Text(
        title,
        textAlign: TextAlign.center,
        maxLines: 2,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Builds the four tab titles.
  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.primary,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        tabs: [
          _buildTab('Lessons'),
          _buildTab('Quiz'),
          _buildTab('Camera Practice'),
          _buildTab('Progress'),
        ],
      ),
    );
  }

  /// Builds the body of the four tabs.
  Widget _buildTabBodies() {
    return TabBarView(
      controller: _tabController,
      children: const [
        LessonsTab(),
        QuizTab(),
        CameraPracticeView(initialLetter: 'A'),
        ProgressTab(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AslHeader(title: 'Learn & Practice', pageKey: 'learn'),
        _buildTabBar(),
        Expanded(child: _buildTabBodies()),
      ],
    );
  }
}
