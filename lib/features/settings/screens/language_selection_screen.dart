import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/locale_provider.dart';
import '../../../core/storage/app_preferences.dart';
import '../../auth/screens/splash_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.read<LocaleProvider>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.language, size: 100, color: Colors.blue),

              const SizedBox(height: 30),

              const Text(
                'Choose Language',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                'اختر اللغة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22),
              ),

              const SizedBox(height: 40),

              ElevatedButton(
                onPressed: () async {
                  await localeProvider.setLanguage('en');

                  await AppPreferences.setLanguageSelected();

                  if (!context.mounted) return;

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SplashScreen()),
                  );
                },

                child: const Text('🇺🇸 English'),
              ),

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () async {
                  await localeProvider.setLanguage('ar');

                  await AppPreferences.setLanguageSelected();

                  if (!context.mounted) return;

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SplashScreen()),
                  );
                },

                child: const Text('🇾🇪 العربية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
