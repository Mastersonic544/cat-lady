import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class IllustratedBackground extends StatelessWidget {
  const IllustratedBackground({
    super.key,
    required this.child,
    this.textured = false,
  });
  final Widget child;
  final bool textured;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (textured)
        Opacity(
          opacity: .48,
          child: Image.asset(
            'assets/backgrounds/paper_pattern.webp',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: child,
          ),
        ),
      ),
    ],
  );
}

/// The labeled fallback is visible only when an illustration is missing.
class CatIllustration extends StatelessWidget {
  const CatIllustration(this.name, {super.key, this.cacheWidth});
  final String name;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/illustrations/$name.png',
    fit: BoxFit.contain,
    cacheWidth: cacheWidth,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const Center(
      child: Text(
        'Art pending',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppTheme.muted, fontSize: 11),
      ),
    ),
  );
}
