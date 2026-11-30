// The root widget of ASL Coms. It creates the MaterialApp, gives it the
// app theme and opens the app shell, which holds the six tabs.

import 'package:flutter/material.dart';

import 'package:final_project/screens/shell/home_shell.dart';
import 'package:final_project/theme/app_theme.dart';

/// The MaterialApp of ASL Coms.
class AslComsApp extends StatelessWidget {
  const AslComsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASL Coms',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(),
      home: const HomeShell(),
    );
  }
}
