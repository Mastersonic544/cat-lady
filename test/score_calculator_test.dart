import 'package:cat_lady/models/calculation_result.dart';
import 'package:cat_lady/models/preferences.dart';
import 'package:cat_lady/services/score_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = ScoreCalculator();

  test('defaults and the worked example match the specification', () {
    final defaults = calculator.calculate(Preferences.defaults());
    expect(
      (
        defaults.matchPercentage,
        defaults.catPercentage,
        defaults.bagCount,
        defaults.tier,
      ),
      ('100.0%', '0.0%', 0, ResultTier.open),
    );
    final example = calculator.calculate(
      Preferences(
        minAge: 25,
        maxAge: 35,
        minHeightCm: 180,
        minIncome: MinIncome.usd80,
        interests: {Interest.fitness, Interest.travel},
      ),
    );
    expect(
      (
        example.matchPercentage,
        example.catPercentage,
        example.bagCount,
        example.tier,
      ),
      ('8.3%', '91.7%', 10, ResultTier.fullyStocked),
    );
  });

  test('strictest legal choices retain in-range complementary scores', () {
    final strict = calculator.calculate(
      Preferences(
        minAge: 80,
        maxAge: 80,
        minHeightCm: 200,
        minIncome: MinIncome.usd150,
        education: Education.postgraduate,
        smoking: SmokingPreference.doesNotSmoke,
        drinking: DrinkingPreference.doesNotDrink,
        relationshipGoal: RelationshipGoal.marriage,
        interests: Interest.values.toSet(),
        requireAllInterests: true,
      ),
    );
    expect(strict.matchPercentage, '0.1%');
    expect(strict.matchTenths + strict.catTenths, 1000);
    expect(strict.bagCount, 10);
  });

  test('rounding precedes bag thresholds and tiers', () {
    for (var bags = 1; bags <= 10; bags++) {
      expect(ScoreCalculator.bagsFor(bags * 100 - 99), bags);
      expect(ScoreCalculator.bagsFor(bags * 100), bags);
    }
    expect(ScoreCalculator.bagsFor(0), 0);
    for (final (bags, tier) in [
      (0, ResultTier.open),
      (2, ResultTier.open),
      (3, ResultTier.selective),
      (5, ResultTier.selective),
      (6, ResultTier.growingPantry),
      (8, ResultTier.growingPantry),
      (9, ResultTier.fullyStocked),
      (10, ResultTier.fullyStocked),
    ]) {
      expect(ScoreCalculator.tierFor(bags), tier);
    }
    final height = calculator.calculate(Preferences(minHeightCm: 170));
    expect((height.catPercentage, height.bagCount), ('20.0%', 2));
  });

  test('every stricter criterion is monotone', () {
    final p = Preferences.defaults();
    final chains = [
      [
        for (var height = 150; height <= 200; height++)
          p.copyWith(minHeightCm: height),
      ],
      [for (final income in MinIncome.values) p.copyWith(minIncome: income)],
      [
        for (final education in Education.values)
          p.copyWith(education: education),
      ],
      [
        for (final goal in RelationshipGoal.values)
          p.copyWith(relationshipGoal: goal),
      ],
      [p, p.copyWith(minAge: 19), p.copyWith(minAge: 19, maxAge: 79)],
      [
        for (var n = 0; n <= 4; n++)
          p.copyWith(interests: Interest.values.take(n).toSet()),
        p.copyWith(
          interests: Interest.values.toSet(),
          requireAllInterests: true,
        ),
      ],
    ];
    for (final chain in chains) {
      var previous = 1000;
      for (final draft in chain) {
        final result = calculator.calculate(draft);
        expect(result.matchTenths, lessThanOrEqualTo(previous));
        expect(result.matchTenths + result.catTenths, 1000);
        previous = result.matchTenths;
      }
    }
  });

  test(
    'height anchors and lifestyle habits use the documented fictional weights',
    () {
      for (final (height, score) in [
        (150, '100.0%'),
        (170, '80.0%'),
        (180, '55.0%'),
        (190, '25.0%'),
        (200, '20.0%'),
      ]) {
        expect(
          calculator
              .calculate(Preferences(minHeightCm: height))
              .matchPercentage,
          score,
        );
      }
      final first = calculator.calculate(
        Preferences(
          smoking: SmokingPreference.smokes,
          drinking: DrinkingPreference.drinks,
        ),
      );
      final opposite = calculator.calculate(
        Preferences(
          smoking: SmokingPreference.doesNotSmoke,
          drinking: DrinkingPreference.doesNotDrink,
        ),
      );
      expect(first.matchPercentage, '81.0%');
      expect(opposite.matchTenths, first.matchTenths);
      expect(
        calculator
            .calculate(
              Preferences(relationshipGoal: RelationshipGoal.shortTerm),
            )
            .matchPercentage,
        '80.0%',
      );
    },
  );

  test('calculator rejects malformed snapshots', () {
    expect(
      () => calculator.calculate(Preferences(minAge: 17)),
      throwsArgumentError,
    );
    expect(
      () => calculator.calculate(Preferences(requireAllInterests: true)),
      throwsArgumentError,
    );
  });
}
