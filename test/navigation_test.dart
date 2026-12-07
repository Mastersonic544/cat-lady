import 'package:cat_lady/app.dart';
import 'package:cat_lady/models/preferences.dart';
import 'package:cat_lady/screens/preferences_screen.dart';
import 'package:cat_lady/screens/results_screen.dart';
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

void main() {
  testWidgets('rapid Start opens one quiz and each question has its own step', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    final start = find.text('Start the quiz');
    await reveal(tester, start);
    await tester.tap(start);
    await tester.tap(start, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(PreferencesScreen), findsOneWidget);
    expect(find.text('Question 1 of 7'), findsOneWidget);
    expect(find.byType(RangeSlider), findsNothing);
    expect(find.text('How it works'), findsNothing);
    await advance(tester, 1);
    expect(find.text('Question 2 of 7'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(RangeSlider), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 7'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(start, findsOneWidget);
  });

  testWidgets('income slider and previous answers survive editing a result', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    await press(tester, find.text('Start the quiz'));
    await tester.enterText(find.byType(TextField), 'Miso');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await advance(tester, 2);
    await press(tester, find.text('190+ cm'));
    await advance(tester, 1);

    final incomeSlider = find.byType(Slider);
    expect(find.text('Question 4 of 7'), findsOneWidget);
    expect(tester.widget<Slider>(incomeSlider).divisions, 3);
    final track = tester.getRect(incomeSlider);
    await tester.tapAt(Offset(track.right - 20, track.center.dy));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(incomeSlider).value, 3);
    await advance(tester, 3);

    final calculate = find.text('Calculate my result');
    await reveal(tester, calculate);
    await tester.tap(calculate);
    await tester.tap(calculate, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(ResultsScreen), findsOneWidget);
    final result = tester.widget<ResultsScreen>(find.byType(ResultsScreen));
    expect(result.preferences.minIncome, MinIncome.usd150);
    expect(result.preferences.minHeight, MinHeight.cm190);
    expect(find.text('Miso’s checklist'), findsOneWidget);
    expect(find.text('6.3%'), findsOneWidget);
    expect(find.text('See the math'), findsNothing);

    await press(tester, find.text('Edit preferences'));
    expect(find.text('Question 7 of 7'), findsOneWidget);
    expect(find.text('Your checklist'), findsNothing);
    for (var step = 0; step < 3; step++) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(tester.widget<Slider>(incomeSlider).value, 3);
    await advance(tester, 3);
    await press(tester, calculate);
    await press(tester, find.text('Start over'));
    expect(find.text('Start the quiz'), findsOneWidget);
    await press(tester, find.text('Start the quiz'));
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('nickname limit, interest rule, and reset confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    await press(tester, find.text('Start the quiz'));
    await tester.enterText(find.byType(TextField), 'a' * 30);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'a' * 24,
    );
    await advance(tester, 5);
    final rule = find.widgetWithText(
      CheckboxListTile,
      'Must share all my selected interests',
    );
    final fitness = find.text('Fitness');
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
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await advance(tester, 5);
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
      await advance(tester, 1);
      expect(Theme.of(tester.element(next)).brightness, Brightness.dark);
      await reveal(tester, find.text('Any income'));
      expect(find.text('Any income'), findsOneWidget);
      await advance(tester, 3);
      expect(find.text('Calculate my result'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
