import 'package:cat_lady/app.dart';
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

void main() {
  testWidgets('Home explanation and rapid navigation keep one route', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    final about = find.text('How it works');
    await reveal(tester, about);
    await tester.tap(about);
    await tester.tap(about, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('From checklist to pantry'), findsOneWidget);
    expect(find.text('Your scoring factors'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Start the quiz'), findsOneWidget);
  });

  testWidgets(
    'calculate, About, edit, and start over preserve or clear draft appropriately',
    (tester) async {
      await tester.pumpWidget(const CatLadyApp());
      await press(tester, find.text('Start the quiz'));
      await tester.enterText(find.byType(TextField), 'Miso');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await press(tester, find.text('190+ cm'));

      final calculate = find.text('Calculate my result');
      await reveal(tester, calculate);
      await tester.tap(calculate);
      await tester.tap(calculate, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(find.text('Miso’s checklist'), findsOneWidget);
      expect(find.text('25.0%'), findsOneWidget);
      await press(tester, find.text('See the math'));
      expect(find.text('Your scoring factors'), findsOneWidget);
      expect(find.text('190+ cm'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await press(tester, find.text('Edit preferences'));
      expect(find.text('Your checklist'), findsOneWidget);
      expect(find.text('Nickname: Miso'), findsOneWidget);
      await press(tester, calculate);
      await press(tester, find.text('Start over'));
      expect(find.text('Start the quiz'), findsOneWidget);
      await press(tester, find.text('Start the quiz'));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );

  testWidgets('nickname limit, interest rule, and reset confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(const CatLadyApp());
    await press(tester, find.text('Start the quiz'));
    await tester.enterText(find.byType(TextField), 'a' * 30);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'a' * 24,
    );
    final rule = find.widgetWithText(
      CheckboxListTile,
      'Must share all my selected interests',
    );
    final fitness = find.text('Fitness');
    await press(tester, fitness);
    await reveal(tester, rule);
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
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Travel'),
          )
          .value,
      isTrue,
    );
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Travel'),
          )
          .value,
      isFalse,
    );
  });
}
