import 'package:cat_lady/app.dart';
import 'package:cat_lady/models/preferences.dart';
import 'package:cat_lady/screens/preferences_screen.dart';
import 'package:cat_lady/screens/results_screen.dart';
import 'package:cat_lady/widgets/illustrated_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> reveal(
  WidgetTester tester,
  Finder target, {
  double step = 250,
}) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      step,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await Scrollable.ensureVisible(tester.element(target), alignment: .5);
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder target) async {
  await reveal(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> advance(WidgetTester tester, int steps) async {
  for (var step = 0; step < steps; step++) {
    await press(tester, find.text('Next'));
  }
}

Future<void> mountApp(WidgetTester tester) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(const CatLadyApp());
}

void main() {
  testWidgets('rapid Start opens one quiz and the age question comes first', (
    tester,
  ) async {
    await mountApp(tester);
    final start = find.text('Start the quiz');
    await reveal(tester, start);
    await tester.tap(start);
    await tester.tap(start, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(PreferencesScreen), findsOneWidget);
    expect(find.text('Question 1 of 7'), findsOneWidget);
    expect(find.byType(RangeSlider), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await advance(tester, 1);
    expect(find.text('Question 2 of 7'), findsOneWidget);
    expect(find.byType(RangeSlider), findsNothing);
    final height = tester.widget<Slider>(find.byType(Slider));
    expect(
      (height.min, height.max, height.value, height.divisions),
      (150, 200, 150, 50),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 7'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(start, findsOneWidget);
  });

  testWidgets(
    'height and income sliders preserve values through Results edits',
    (tester) async {
      await mountApp(tester);
      await press(tester, find.text('Start the quiz'));
      await advance(tester, 1);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(190);
      await tester.pumpAndSettle();
      expect(find.text('190 cm or taller'), findsOneWidget);
      await advance(tester, 1);

      final slider = find.byType(Slider);
      expect(find.text('Question 3 of 7'), findsOneWidget);
      expect(tester.widget<Slider>(slider).divisions, 3);
      final track = tester.getRect(slider);
      await tester.tapAt(Offset(track.right - 20, track.center.dy));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, 3);
      await advance(tester, 4);
      expect(find.text('Short-term fun'), findsOneWidget);
      expect(find.text('Long-term relationship'), findsOneWidget);
      expect(find.text('Marriage'), findsOneWidget);

      final calculate = find.text('Calculate my result');
      await reveal(tester, calculate);
      await tester.tap(calculate);
      await tester.tap(calculate, warnIfMissed: false);
      await tester.pumpAndSettle();
      final result = tester.widget<ResultsScreen>(find.byType(ResultsScreen));
      expect(result.preferences.minIncome, MinIncome.usd150);
      expect(result.preferences.minHeightCm, 190);
      expect(find.text('6.3%'), findsOneWidget);

      await press(tester, find.text('Edit preferences'));
      expect(find.text('Question 7 of 7'), findsOneWidget);
      expect(find.text('Your checklist'), findsNothing);
      for (var step = 0; step < 4; step++) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(tester.widget<Slider>(slider).value, 3);
      await advance(tester, 4);
      await press(tester, calculate);
      await press(tester, find.text('Go home'));
      expect(find.text('Start the quiz'), findsOneWidget);
      await press(tester, find.text('Start the quiz'));
      expect(find.byType(RangeSlider), findsOneWidget);
    },
  );

  testWidgets('habit options are exclusive and resetting clears preferences', (
    tester,
  ) async {
    await mountApp(tester);
    await press(tester, find.text('Start the quiz'));
    await advance(tester, 4);

    await press(tester, find.text('Smokes'));
    await press(tester, find.text('Doesn’t smoke'));
    await press(tester, find.text('Drinks'));
    await press(tester, find.text('Doesn’t drink'));
    final smoking = find.byType(RadioGroup<SmokingPreference>);
    final drinking = find.byType(RadioGroup<DrinkingPreference>);
    expect(
      tester.widget<RadioGroup<SmokingPreference>>(smoking).groupValue,
      SmokingPreference.doesNotSmoke,
    );
    expect(
      tester.widget<RadioGroup<DrinkingPreference>>(drinking).groupValue,
      DrinkingPreference.doesNotDrink,
    );

    await advance(tester, 1);
    final rule = find.widgetWithText(
      CheckboxListTile,
      'Must share all my selected interests',
    );
    final fitness = find.text('Fitness');
    final helper = find.text('Pick at least two interests to turn this on.');
    expect(helper, findsOneWidget);
    final ruleTitle = tester.widget<Text>(
      find.text('Must share all my selected interests'),
    );
    expect(ruleTitle.style?.color, const Color(0xFF302321));
    await press(tester, fitness);
    expect(tester.widget<CheckboxListTile>(rule).onChanged, isNull);
    await press(tester, find.text('Travel'));
    await press(tester, rule);
    expect(tester.widget<CheckboxListTile>(rule).value, isTrue);
    await press(tester, fitness);
    expect(tester.widget<CheckboxListTile>(rule).value, isFalse);
    expect(tester.widget<CheckboxListTile>(rule).onChanged, isNull);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Reset preferences?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    final travel = find.widgetWithText(CheckboxListTile, 'Travel');
    expect(tester.widget<CheckboxListTile>(travel).value, isTrue);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset').last);
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 7'), findsOneWidget);
    await advance(tester, 4);
    expect(
      tester.widget<RadioGroup<SmokingPreference>>(smoking).groupValue,
      SmokingPreference.any,
    );
    expect(
      tester.widget<RadioGroup<DrinkingPreference>>(drinking).groupValue,
      DrinkingPreference.any,
    );
    await advance(tester, 1);
    expect(tester.widget<CheckboxListTile>(travel).value, isFalse);
  });

  testWidgets(
    'paper themes alternate at 360 dp with enlarged text and reduced motion',
    (tester) async {
      tester.view.physicalSize = const Size(360, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.65),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: PreferencesScreen(initial: Preferences.defaults()),
        ),
      );
      await tester.pumpAndSettle();
      final next = find.text('Next');
      expect(Theme.of(tester.element(next)).brightness, Brightness.light);
      await advance(tester, 1);
      expect(Theme.of(tester.element(next)).brightness, Brightness.dark);
      await advance(tester, 1);
      expect(Theme.of(tester.element(next)).brightness, Brightness.light);
      await reveal(tester, find.text('Any income'));
      expect(find.text('Any income'), findsOneWidget);
      await advance(tester, 3);
      expect(Theme.of(tester.element(next)).brightness, Brightness.dark);
      await reveal(tester, find.text('Must share all my selected interests'));
      expect(tester.takeException(), isNull);
      await advance(tester, 1);
      expect(find.text('Calculate my result'), findsOneWidget);
    },
  );

  testWidgets('the welcome cat gently moves when motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    final cat = find.byWidgetPredicate(
      (widget) => widget is CatIllustration && widget.name == 'cat_hero',
    );
    await tester.pump(const Duration(milliseconds: 850));
    final startingCenter = tester.getCenter(cat);
    await tester.pump(const Duration(milliseconds: 500));
    final offset = (tester.getCenter(cat).dy - startingCenter.dy).abs();
    expect(offset, inInclusiveRange(.1, 10));
  });
}
