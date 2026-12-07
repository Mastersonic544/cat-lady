import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/calculation_result.dart';

class ScoreReveal extends StatelessWidget {
  const ScoreReveal({super.key, required this.result, required this.reveal});
  final CalculationResult result;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final text = Theme.of(context).textTheme;
      final stacked =
          constraints.maxWidth < 280 ||
          MediaQuery.textScalerOf(context).scale(16) > 21;
      Widget tile(String label, String percentage, Color color) => Semantics(
        container: true,
        label: '$label $percentage',
        excludeSemantics: true,
        child: AnimatedBuilder(
          animation: reveal,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            child: Column(
              children: [
                Text(
                  percentage,
                  style: text.displayMedium?.copyWith(fontSize: 39),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: text.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          builder: (_, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(
                AppTheme.paper,
                color,
                const Interval(.16, .68).transform(reveal.value),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: child,
          ),
        ),
      );
      final cat = tile('Cat Lady score:', result.catPercentage, AppTheme.blush);
      final match = tile(
        'Illustrative match score:',
        result.matchPercentage,
        AppTheme.paleSage,
      );
      return stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cat, const SizedBox(height: 8), match],
            )
          : Row(
              children: [
                Expanded(child: cat),
                const SizedBox(width: 10),
                Expanded(child: match),
              ],
            );
    },
  );
}
