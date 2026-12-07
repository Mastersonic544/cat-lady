import 'package:cat_lady/models/preferences.dart';
import 'package:cat_lady/screens/results_screen.dart';
import 'package:cat_lady/services/score_calculator.dart';
import 'package:cat_lady/services/share_service.dart';
import 'package:cat_lady/widgets/illustrated_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'navigation_test.dart' show press, reveal;

class FakeShareService extends ShareService {
  FakeShareService(this.outcome);
  ShareOutcome outcome;
  String? sent;

  @override
  Future<ShareOutcome> share(String message, {Rect? origin}) async {
    sent = message;
    return outcome;
  }
}

final example = Preferences(
  minAge: 25,
  maxAge: 35,
  minHeightCm: 180,
  minIncome: MinIncome.usd80,
  interests: {Interest.fitness, Interest.travel},
);

Future<void> mount(
  WidgetTester tester,
  Preferences preferences, {
  FakeShareService? share,
  double scale = 1,
  bool reduced = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduced,
        ),
        child: child!,
      ),
      home: ResultsScreen(
        preferences: preferences,
        result: const ScoreCalculator().calculate(preferences),
        shareService: share ?? const ShareService(),
      ),
    ),
  );
  if (reduced) await tester.pumpAndSettle();
}

void main() {
  testWidgets('zero and ten bags use ten distinct accessible slots', (
    tester,
  ) async {
    await mount(tester, Preferences.defaults());
    await reveal(tester, find.byKey(const Key('food-bag-grid')));
    expect(find.byKey(const Key('bag-empty-0')), findsOneWidget);
    expect(find.byKey(const Key('bag-empty-9')), findsOneWidget);
    expect(find.text('0 / 10 bags'), findsOneWidget);
    expect(find.bySemanticsLabel('0 of 10 bags'), findsOneWidget);
    expect(find.bySemanticsLabel('Interactive empty bag slot'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await mount(tester, example);
    expect(
      find.bySemanticsLabel('You’re 8.3% likely to find your dream partner'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('You’re 91.7% likely to become a Cat Lady'),
      findsOneWidget,
    );
    await reveal(tester, find.byKey(const Key('food-bag-grid')));
    for (var index = 0; index < 10; index++) {
      expect(find.byKey(ValueKey('bag-filled-$index')), findsOneWidget);
    }
  });

  testWidgets('tap, double tap, long press, and accessible explanation', (
    tester,
  ) async {
    await mount(tester, example);
    final bag = find.byKey(const Key('bag-gesture-target'));
    await reveal(tester, bag);
    await tester.tap(bag);
    await tester.pump(const Duration(milliseconds: 310));
    await tester.pumpAndSettle();
    expect(find.text('Crinkle! One bag accounted for.'), findsOneWidget);
    await tester.tap(bag);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(bag);
    await tester.pumpAndSettle();
    expect(find.text('Two paws up for a full pantry!'), findsOneWidget);
    await tester.longPress(bag);
    await tester.pumpAndSettle();
    expect(find.text('What the bags mean'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    await press(tester, find.text('What do the bags mean?'));
    expect(find.text('What the bags mean'), findsOneWidget);
  });

  testWidgets(
    'share sends dynamic private text and handles cancel or failure',
    (tester) async {
      final share = FakeShareService(ShareOutcome.dismissed);
      await mount(tester, example, share: share);
      final button = find.text('Share result');
      await press(tester, button);
      expect(
        share.sent,
        'My Cat Lady score: 91.7% (10/10 cat food bags)!\n'
        'Illustrative match score: 8.3%.\nCat Lady is a fictional entertainment calculator, not dating statistics.',
      );
      expect(find.text('Native sharing is unavailable.'), findsNothing);
      share.outcome = ShareOutcome.unavailable;
      await press(tester, button);
      expect(find.text('Native sharing is unavailable.'), findsOneWidget);
      expect(find.text('Copy text'), findsOneWidget);
    },
  );

  testWidgets(
    'the result mascot bobs and filled bags wiggle within a small range',
    (tester) async {
      await mount(tester, example, reduced: false);
      await tester.pump(const Duration(milliseconds: 1000));
      final cat = find.byWidgetPredicate(
        (widget) => widget is CatIllustration && widget.name == 'cat_stocked',
      );
      final initialCat = tester.getCenter(cat);
      await tester.pump(const Duration(milliseconds: 330));
      expect(
        (tester.getCenter(cat).dy - initialCat.dy).abs(),
        inInclusiveRange(.1, 10),
      );

      final grid = find.byKey(const Key('food-bag-grid'));
      await tester.scrollUntilVisible(
        grid,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      final bag = find.byKey(const ValueKey('bag-filled-0'));
      final initialBag = tester.getTopLeft(bag);
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        (tester.getTopLeft(bag) - initialBag).distance,
        inInclusiveRange(.1, 12),
      );
    },
  );

  for (final width in [360.0, 412.0]) {
    testWidgets(
      'short viewport at ${width.toInt()} dp supports large text and reduced motion',
      (tester) async {
        tester.view.physicalSize = Size(width, 560);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await mount(tester, example, scale: 1.65, reduced: true);
        final bag = find.byKey(const Key('bag-gesture-target'));
        await reveal(tester, bag);
        await tester.tap(bag);
        await tester.pump(const Duration(milliseconds: 320));
        await tester.pump();
        expect(find.text('Crinkle! One bag accounted for.'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await press(tester, find.text('What do the bags mean?'));
        expect(find.text('Got it'), findsOneWidget);
      },
    );
  }
}
