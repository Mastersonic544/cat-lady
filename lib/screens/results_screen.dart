import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_copy.dart';
import '../core/theme/app_theme.dart';
import '../models/calculation_result.dart';
import '../models/preferences.dart';
import '../services/share_service.dart';
import '../widgets/food_bag_grid.dart';
import '../widgets/illustrated_background.dart';
import '../widgets/press_motion.dart';
import '../widgets/score_reveal.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.preferences,
    required this.result,
    this.shareService = const ShareService(),
  });
  final Preferences preferences;
  final CalculationResult result;
  final ShareService shareService;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with TickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 920),
  );
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  late final _gesture = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );
  late final _squash = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 35),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 65,
    ),
  ]).animate(_gesture);
  String? _reaction;
  bool _doubleReaction = false;
  bool _sharing = false;
  bool _explaining = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
      _gesture.value = 0;
      _idle.stop();
      _idle.value = 0;
    } else {
      if (_reveal.isDismissed) _reveal.forward();
      if (!_idle.isAnimating) _idle.repeat();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    _gesture.dispose();
    _idle.dispose();
    super.dispose();
  }

  void _react({required bool doubleTap}) {
    setState(() {
      _doubleReaction = doubleTap;
      _reaction = doubleTap
          ? widget.result.tier.reaction
          : widget.result.bagCount == 0
          ? 'An empty shelf, for now.'
          : 'Crinkle! One bag accounted for.';
    });
    if (!MediaQuery.disableAnimationsOf(context)) _gesture.forward(from: 0);
  }

  Future<void> _explainBags() async {
    if (_explaining) return;
    _explaining = true;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      backgroundColor: AppTheme.paper,
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 25, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What the bags mean',
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Each bag represents up to 10 percentage points of your Cat Lady score. Partial bags round up. A score of 0.0% gives an empty shelf.',
              ),
              const SizedBox(height: 8),
              const Text(scoreDisclaimer),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(sheet),
                child: const Text('Got it'),
              ),
            ],
          ),
        ),
      ),
    );
    _explaining = false;
  }

  Future<void> _share(BuildContext buttonContext) async {
    if (_sharing) return;
    final message = ShareService.messageFor(widget.result);
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _sharing = true);
    final outcome = await widget.shareService.share(message, origin: origin);
    if (!mounted) return;
    setState(() => _sharing = false);
    if (outcome != ShareOutcome.unavailable ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Native sharing is unavailable.'),
        action: SnackBarAction(
          label: 'Copy text',
          onPressed: () async {
            try {
              await Clipboard.setData(ClipboardData(text: message));
              if (mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Result copied.')),
                );
              }
            } on PlatformException {
              if (mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Could not copy the result.')),
                );
              }
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final text = Theme.of(context).textTheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: IllustratedBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            Semantics(
              header: true,
              child: Text(
                'The cat food reveal',
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 142,
              child: AnimatedBuilder(
                animation: Listenable.merge([_reveal, _squash, _idle]),
                child: CatIllustration(result.tier.assetName, cacheWidth: 480),
                builder: (_, child) => Transform.translate(
                  offset: Offset(
                    0,
                    (1 - Curves.easeOut.transform(_reveal.value)) * 16 -
                        (_doubleReaction ? 15 * _squash.value : 0) +
                        math.sin(_idle.value * math.pi * 2) * 5,
                  ),
                  child: Transform.rotate(
                    angle:
                        math.sin(_reveal.value * math.pi * 3) *
                            (1 - _reveal.value) *
                            .12 -
                        (_doubleReaction ? .13 * _squash.value : 0),
                    child: child,
                  ),
                ),
              ),
            ),
            Text(
              result.tier.caption,
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ScoreReveal(result: result, reveal: _reveal),
            const SizedBox(height: 12),
            Text(
              scoreDisclaimer,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppTheme.muted),
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Semantics(
              header: true,
              child: Text('Your cat pantry', style: text.titleLarge),
            ),
            Semantics(
              label: '${result.bagCount} of 10 bags',
              excludeSemantics: true,
              child: Text(result.bagLabel),
            ),
            const SizedBox(height: 10),
            FoodBagGrid(
              count: result.bagCount,
              reveal: _reveal,
              squash: _squash,
              idle: _idle,
              onTap: () => _react(doubleTap: false),
              onDoubleTap: () => _react(doubleTap: true),
              onLongPress: _explainBags,
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: AnimatedSwitcher(
                switchInCurve: Curves.easeInOut,
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 170),
                child: Text(
                  _reaction ?? 'Tap the first slot to see what happens.',
                  key: ValueKey(_reaction),
                  style: text.bodyMedium?.copyWith(color: AppTheme.muted),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _explainBags,
                child: const Text('What do the bags mean?'),
              ),
            ),
            const SizedBox(height: 8),
            Builder(
              builder: (buttonContext) => PressMotion(
                enabled: !_sharing,
                child: ElevatedButton.icon(
                  onPressed: _sharing ? null : () => _share(buttonContext),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Share result'),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Edit preferences'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text('Go home'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
