import 'criterion_factor.dart';
import 'preferences.dart';

enum ResultTier {
  open('Open to possibilities', 'cat_open', 'A lazy tail flick.'),
  selective(
    'A selective little list',
    'cat_selective',
    'One very curious ear perk.',
  ),
  growingPantry(
    'The cat pantry is growing',
    'cat_pantry',
    'A little peek over the pantry shelf.',
  ),
  fullyStocked(
    'Fully stocked cat pantry',
    'cat_stocked',
    'Two paws up for a full pantry!',
  );

  const ResultTier(this.caption, this.assetName, this.reaction);
  final String caption;
  final String assetName;
  final String reaction;
}

/// The rounded score and its explanation, frozen at calculation time.
class CalculationResult {
  CalculationResult({
    required this.preferences,
    required List<CriterionFactor> factors,
    required this.matchTenths,
    required this.catTenths,
    required this.bagCount,
    required this.tier,
  }) : factors = List.unmodifiable(factors);

  final Preferences preferences;
  final List<CriterionFactor> factors;
  final int matchTenths;
  final int catTenths;
  final int bagCount;
  final ResultTier tier;

  String get matchPercentage => '${(matchTenths / 10).toStringAsFixed(1)}%';
  String get catPercentage => '${(catTenths / 10).toStringAsFixed(1)}%';
  String get bagLabel => '$bagCount / 10 bags';
}
