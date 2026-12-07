import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/criterion_factor.dart';

class FactorTile extends StatelessWidget {
  const FactorTile({super.key, required this.factor});
  final CriterionFactor factor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final multiplier = factor.multiplier
        .toStringAsFixed(5)
        .replaceFirst(RegExp(r'0{1,3}$'), '');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(factor.label, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  factor.choice,
                  style: text.bodyMedium?.copyWith(color: AppTheme.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Semantics(
              label: 'Multiplier $multiplier',
              excludeSemantics: true,
              child: Text(
                '× $multiplier',
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.end,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
