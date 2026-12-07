enum Criterion { age, height, income, education, interests, goal }

/// A fictional scoring weight and the preference that produced it.
class CriterionFactor {
  const CriterionFactor(this.id, this.label, this.choice, this.multiplier);
  final Criterion id;
  final String label;
  final String choice;
  final double multiplier;
}
