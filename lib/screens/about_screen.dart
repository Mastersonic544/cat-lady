import 'package:flutter/material.dart';

import '../core/app_copy.dart';
import '../core/theme/app_theme.dart';
import '../models/calculation_result.dart';
import '../widgets/factor_tile.dart';
import '../widgets/illustrated_background.dart';
import '../widgets/preference_section.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.result});
  final CalculationResult? result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final calculation = result;
    return Scaffold(
      appBar: AppBar(
        title: const Text('How it works'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: IllustratedBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
          children: [
            Semantics(
              header: true,
              child: Text(
                'From checklist to pantry',
                style: text.headlineMedium,
              ),
            ),
            const SizedBox(height: 12),
            const Text(scoreDisclaimer),
            const SizedBox(height: 22),
            if (calculation != null)
              PreferenceSection(
                title: 'Your scoring factors',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final factor in calculation.factors) ...[
                      FactorTile(factor: factor),
                      const Divider(height: 1),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      'Illustrative match score: ${calculation.matchPercentage}',
                    ),
                    Text('Cat Lady score: ${calculation.catPercentage}'),
                  ],
                ),
              ),
            const PreferenceSection(
              title: 'Multiply the weights',
              child: Text(
                'The fictional model starts at 100 and multiplies it by one weight for each of six criteria. The nickname has no weight. The age weight starts at 0.20 and adds 0.80 × the share of the adult age range covered. With selected interests, the weight is 0.90 per interest, or 0.75 per interest when you require all of them.',
              ),
            ),
            PreferenceSection(
              title: 'Round, subtract, fill',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.paleSage,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Match = 100 × all six weights, rounded to one decimal.\nCat Lady = 100.0% − the rounded match.\nBags = Cat Lady ÷ 10, rounded up.',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '0.0% gives 0 bags. 10.0% gives 1 bag and 10.1% gives 2. A full pantry begins at 90.1%.',
                  ),
                ],
              ),
            ),
            const PreferenceSection(
              title: 'A worked example',
              child: Text(
                r'Age 25–35 (×0.33968), 180+ cm (×0.55), USD $80k+ (×0.55), and two flexible interests (×0.81) give 8.3% illustrative match and 91.7% Cat Lady, or 10 bags. Education and goal are both Any (×1.00).',
              ),
            ),
            const PreferenceSection(
              title: 'What the weights mean',
              child: Text(
                'The project uses invented weights to make the checklist more selective as you narrow it. The weights measure no population, demographic frequency, or relationship outcome. Unrestricted choices simply leave all six weights at 1.00.',
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}
