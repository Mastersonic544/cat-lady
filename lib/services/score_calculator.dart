import 'dart:math' as math;

import '../models/calculation_result.dart';
import '../models/criterion_factor.dart';
import '../models/preferences.dart';

class ScoreCalculator {
  const ScoreCalculator();

  CalculationResult calculate(Preferences preferences) {
    final errors = preferences.validate();
    if (errors.isNotEmpty) {
      throw ArgumentError(errors.values.join(' '));
    }
    final p = preferences;
    final lifestyleChoices = [
      if (p.interests.isNotEmpty)
        '${Interest.values.where(p.interests.contains).map((interest) => interest.label).join(', ')} (${p.requireAllInterests ? 'require all' : 'flexible'})',
      if (p.smoking != SmokingPreference.any) p.smoking.label,
      if (p.drinking != DrinkingPreference.any) p.drinking.label,
    ];
    final lifestyleFactor =
        math
            .pow(p.requireAllInterests ? .75 : .90, p.interests.length)
            .toDouble() *
        (p.smoking == SmokingPreference.any ? 1.0 : .90) *
        (p.drinking == DrinkingPreference.any ? 1.0 : .90);
    final factors = [
      CriterionFactor(
        Criterion.age,
        'Age range',
        '${p.minAge}–${p.maxAge}',
        .20 + .80 * (p.maxAge - p.minAge + 1) / 63,
      ),
      CriterionFactor(
        Criterion.height,
        'Minimum height',
        '${p.minHeightCm}+ cm',
        _heightFactor(p.minHeightCm),
      ),
      CriterionFactor(
        Criterion.income,
        'Annual income (USD)',
        p.minIncome.label,
        p.minIncome.factor,
      ),
      CriterionFactor(
        Criterion.education,
        'Education',
        p.education.label,
        p.education.factor,
      ),
      CriterionFactor(
        Criterion.interests,
        'Lifestyle and interests',
        lifestyleChoices.isEmpty ? 'Any' : lifestyleChoices.join(' · '),
        lifestyleFactor,
      ),
      CriterionFactor(
        Criterion.goal,
        'Relationship goal',
        p.relationshipGoal.label,
        p.relationshipGoal.factor,
      ),
    ];
    final rawMatch =
        100 *
        factors.fold(1.0, (product, factor) => product * factor.multiplier);
    final matchTenths = (rawMatch.clamp(0, 100) * 10).round();
    final catTenths = 1000 - matchTenths;
    final bagCount = bagsFor(catTenths);
    return CalculationResult(
      preferences: p,
      factors: factors,
      matchTenths: matchTenths,
      catTenths: catTenths,
      bagCount: bagCount,
      tier: tierFor(bagCount),
    );
  }

  // Keep the previous preset weights at 170, 180 and 190 cm.
  static double _heightFactor(int heightCm) => switch (heightCm) {
    <= 170 => 1.0 - (heightCm - 150) * .01,
    <= 180 => .80 - (heightCm - 170) * .025,
    <= 190 => .55 - (heightCm - 180) * .03,
    _ => .25 - (heightCm - 190) * .005,
  };

  static int bagsFor(int catTenths) => (catTenths / 100).ceil().clamp(0, 10);

  static ResultTier tierFor(int bagCount) => switch (bagCount) {
    <= 2 => ResultTier.open,
    <= 5 => ResultTier.selective,
    <= 8 => ResultTier.growingPantry,
    _ => ResultTier.fullyStocked,
  };
}
