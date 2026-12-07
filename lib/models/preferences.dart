import 'package:characters/characters.dart';

enum MinHeight {
  any('Any', 1),
  cm170('170+ cm', .80),
  cm180('180+ cm', .55),
  cm190('190+ cm', .25);

  const MinHeight(this.label, this.factor);
  final String label;
  final double factor;
}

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

enum RelationshipGoal {
  any('Any', 1),
  committed('Committed relationship', .80),
  marriage('Marriage-minded', .70);

  const RelationshipGoal(this.label, this.factor);
  final String label;
  final double factor;
}

/// An immutable snapshot of the checklist with a trimmed optional nickname.
class Preferences {
  Preferences({
    String nickname = '',
    this.minAge = lowestAge,
    this.maxAge = highestAge,
    this.minHeight = MinHeight.any,
    this.minIncome = MinIncome.any,
    this.education = Education.any,
    Set<Interest> interests = const {},
    this.relationshipGoal = RelationshipGoal.any,
    this.requireAllInterests = false,
  }) : nickname = nickname.trim(),
       interests = Set.unmodifiable(interests);

  factory Preferences.defaults() => Preferences();
  static const lowestAge = 18;
  static const highestAge = 80;
  static const nicknameLimit = 24;

  final String nickname;
  final int minAge;
  final int maxAge;
  final MinHeight minHeight;
  final MinIncome minIncome;
  final Education education;
  final Set<Interest> interests;
  final RelationshipGoal relationshipGoal;
  final bool requireAllInterests;

  Map<String, String> validate() => {
    if (nickname.characters.length > nicknameLimit)
      'nickname': 'Use 24 characters or fewer.',
    if (minAge < lowestAge || maxAge > highestAge || minAge > maxAge)
      'age': 'Choose an age range from 18 to 80.',
    if (requireAllInterests && interests.length < 2)
      'interests': 'Choose at least two interests to require all of them.',
  };

  Preferences copyWith({
    String? nickname,
    int? minAge,
    int? maxAge,
    MinHeight? minHeight,
    MinIncome? minIncome,
    Education? education,
    Set<Interest>? interests,
    RelationshipGoal? relationshipGoal,
    bool? requireAllInterests,
  }) => Preferences(
    nickname: nickname ?? this.nickname,
    minAge: minAge ?? this.minAge,
    maxAge: maxAge ?? this.maxAge,
    minHeight: minHeight ?? this.minHeight,
    minIncome: minIncome ?? this.minIncome,
    education: education ?? this.education,
    interests: interests ?? this.interests,
    relationshipGoal: relationshipGoal ?? this.relationshipGoal,
    requireAllInterests: requireAllInterests ?? this.requireAllInterests,
  );
}
