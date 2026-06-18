import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:run_pace/shared/theme/app_colors.dart';
import 'package:run_pace/src/tracking/presentation/tracking_page.dart';

void main() {
  runApp(const ProviderScope(child: RunPaceApp()));
}

class RunPaceApp extends StatelessWidget {
  const RunPaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RunPace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.lime,
          brightness: Brightness.dark,
        ),
      ),
      home: const TrackingPage(),
    );
  }
}
