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
    final interestLabels = Interest.values
        .where(p.interests.contains)
        .map((interest) => interest.label)
        .join(', ');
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
        p.minHeight.label,
        p.minHeight.factor,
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
        'Interests',
        p.interests.isEmpty
            ? 'Any'
            : '$interestLabels (${p.requireAllInterests ? 'require all' : 'flexible'})',
        math
            .pow(p.requireAllInterests ? .75 : .90, p.interests.length)
            .toDouble(),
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

  static int bagsFor(int catTenths) => (catTenths / 100).ceil().clamp(0, 10);

  static ResultTier tierFor(int bagCount) => switch (bagCount) {
    <= 2 => ResultTier.open,
    <= 5 => ResultTier.selective,
    <= 8 => ResultTier.growingPantry,
    _ => ResultTier.fullyStocked,
  };
}
