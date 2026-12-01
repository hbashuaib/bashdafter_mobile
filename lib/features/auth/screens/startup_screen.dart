import 'package:flutter/material.dart';

import '../../../core/storage/app_preferences.dart';
import '../../settings/screens/language_selection_screen.dart';
import 'splash_screen.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  @override
  void initState() {
    super.initState();
    checkStartup();
  }

  Future<void> checkStartup() async {
    final languageSelected = await AppPreferences.isLanguageSelected();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => languageSelected
            ? const SplashScreen()
            : const LanguageSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
