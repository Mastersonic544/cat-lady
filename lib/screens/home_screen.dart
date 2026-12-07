import 'package:flutter/material.dart';

import '../core/app_copy.dart';
import '../core/navigation/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../models/preferences.dart';
import '../widgets/illustrated_background.dart';
import 'about_screen.dart';
import 'preferences_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: IllustratedBackground(
        textured: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final artHeight = (constraints.maxHeight * .36).clamp(166.0, 318.0);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              children: [
                Semantics(
                  header: true,
                  child: Text.rich(
                    const TextSpan(
                      children: [
                        TextSpan(text: 'cat lady'),
                        TextSpan(
                          text: '.',
                          style: TextStyle(color: AppTheme.rose),
                        ),
                      ],
                    ),
                    style: text.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'A little dating math. A lot of cat food.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: artHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.center,
                    children: [
                      Center(
                        child: Container(
                          width: artHeight * .86,
                          height: artHeight * .86,
                          decoration: const BoxDecoration(
                            color: AppTheme.paleSage,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 650),
                        curve: Curves.easeOutBack,
                        builder: (_, position, child) => Transform.translate(
                          offset: Offset(0, (1 - position) * 20),
                          child: Transform.scale(
                            scale: .92 + .08 * position,
                            child: child,
                          ),
                        ),
                        child: const CatIllustration('cat_hero'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  'How selective is your dream guy checklist?',
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  scoreDisclaimer,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: AppTheme.muted),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => AppRoutes.push(
                    context,
                    AppRoutes.preferences,
                    PreferencesScreen(initial: Preferences.defaults()),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  iconAlignment: IconAlignment.end,
                  label: const Text('Start the quiz'),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => AppRoutes.push(
                    context,
                    AppRoutes.about,
                    const AboutScreen(),
                  ),
                  child: const Text('How it works'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
