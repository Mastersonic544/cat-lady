import 'package:cat_lady/models/preferences.dart';
import 'package:cat_lady/services/score_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adult range validates both endpoints and order', () {
    for (final (min, max) in [(18, 18), (80, 80), (18, 80)]) {
      expect(Preferences(minAge: min, maxAge: max).validate(), isEmpty);
    }
    for (final (min, max) in [(17, 18), (80, 81), (32, 31)]) {
      expect(Preferences(minAge: min, maxAge: max).validate(), contains('age'));
    }
  });

  test('height slider boundaries are validated', () {
    for (final height in [150, 200]) {
      expect(Preferences(minHeightCm: height).validate(), isEmpty);
    }
    for (final height in [149, 201]) {
      expect(Preferences(minHeightCm: height).validate(), contains('height'));
    }
  });

  test('requiring all interests needs two choices', () {
    expect(
      Preferences(
        requireAllInterests: true,
        interests: {Interest.fitness},
      ).validate(),
      contains('interests'),
    );
    expect(
      Preferences(
        requireAllInterests: true,
        interests: {Interest.fitness, Interest.travel},
      ).validate(),
      isEmpty,
    );
  });

  test('input sets, factor lists and result snapshots cannot be edited', () {
    final original = {Interest.fitness};
    final draft = Preferences(interests: original);
    final result = const ScoreCalculator().calculate(draft);
    original.add(Interest.travel);
    final updated = draft.copyWith(interests: original);
    expect(updated.interests.length, 2);
    expect(result.preferences.interests, {Interest.fitness});
    expect(result.matchPercentage, '90.0%');
    expect(() => result.preferences.interests.clear(), throwsUnsupportedError);
    expect(() => result.factors.clear(), throwsUnsupportedError);
  });
}
