enum MinIncome {
  any('Any', 1),
  usd40(r'$40k+', .85),
  usd80(r'$80k+', .55),
  usd150(r'$150k+', .25);

  const MinIncome(this.label, this.factor);
  final String label;
  final double factor;
}

enum Education {
  any('Any', 1),
  bachelors("Bachelor’s+", .75),
  postgraduate('Postgraduate', .50);

  const Education(this.label, this.factor);
  final String label;
  final double factor;
}

enum Interest {
  fitness('Fitness'),
  travel('Travel'),
  creative('Creative hobbies'),
  social('Similar social habits');

  const Interest(this.label);
  final String label;
}

enum SmokingPreference {
  any('Any smoking habits'),
  smokes('Smokes'),
  doesNotSmoke('Doesn’t smoke');

  const SmokingPreference(this.label);
  final String label;
}

enum DrinkingPreference {
  any('Any drinking habits'),
  drinks('Drinks'),
  doesNotDrink('Doesn’t drink');

  const DrinkingPreference(this.label);
  final String label;
}

enum RelationshipGoal {
  any('Open to anything', 1),
  shortTerm('Short-term fun', .80),
  longTerm('Long-term relationship', .80),
  marriage('Marriage', .70);

  const RelationshipGoal(this.label, this.factor);
  final String label;
  final double factor;
}

/// An immutable snapshot of the answers used to calculate a result.
class Preferences {
  Preferences({
    this.minAge = lowestAge,
    this.maxAge = highestAge,
    this.minHeightCm = lowestHeightCm,
    this.minIncome = MinIncome.any,
    this.education = Education.any,
    Set<Interest> interests = const {},
    this.smoking = SmokingPreference.any,
    this.drinking = DrinkingPreference.any,
    this.relationshipGoal = RelationshipGoal.any,
    this.requireAllInterests = false,
  }) : interests = Set.unmodifiable(interests);

  factory Preferences.defaults() => Preferences();
  static const lowestAge = 18;
  static const highestAge = 80;
  static const lowestHeightCm = 150;
  static const highestHeightCm = 200;

  final int minAge;
  final int maxAge;
  final int minHeightCm;
  final MinIncome minIncome;
  final Education education;
  final Set<Interest> interests;
  final SmokingPreference smoking;
  final DrinkingPreference drinking;
  final RelationshipGoal relationshipGoal;
  final bool requireAllInterests;

  Map<String, String> validate() => {
    if (minAge < lowestAge || maxAge > highestAge || minAge > maxAge)
      'age': 'Choose an age range from 18 to 80.',
    if (minHeightCm < lowestHeightCm || minHeightCm > highestHeightCm)
      'height': 'Choose a minimum height from 150 to 200 cm.',
    if (requireAllInterests && interests.length < 2)
      'interests': 'Choose at least two interests to require all of them.',
  };

  Preferences copyWith({
    int? minAge,
    int? maxAge,
    int? minHeightCm,
    MinIncome? minIncome,
    Education? education,
    Set<Interest>? interests,
    SmokingPreference? smoking,
    DrinkingPreference? drinking,
    RelationshipGoal? relationshipGoal,
    bool? requireAllInterests,
  }) => Preferences(
    minAge: minAge ?? this.minAge,
    maxAge: maxAge ?? this.maxAge,
    minHeightCm: minHeightCm ?? this.minHeightCm,
    minIncome: minIncome ?? this.minIncome,
    education: education ?? this.education,
    interests: interests ?? this.interests,
    smoking: smoking ?? this.smoking,
    drinking: drinking ?? this.drinking,
    relationshipGoal: relationshipGoal ?? this.relationshipGoal,
    requireAllInterests: requireAllInterests ?? this.requireAllInterests,
  );
}
