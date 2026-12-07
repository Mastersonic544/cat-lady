import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'illustrated_background.dart';

class FoodBagGrid extends StatelessWidget {
  const FoodBagGrid({
    super.key,
    required this.count,
    required this.reveal,
    required this.squash,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
  });
  final int count;
  final Animation<double> reveal;
  final Animation<double> squash;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GridView.builder(
      key: const Key('food-bag-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: constraints.maxWidth < 264 ? 4 : 5,
        mainAxisExtent: 58,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: 10,
      itemBuilder: (context, index) {
        final filled = index < count;
        final asset = CatIllustration(
          'cat_food_bag',
          cacheWidth: 256,
          key: ValueKey(filled ? 'bag-filled-$index' : 'bag-empty-$index'),
        );
        final tile = AnimatedBuilder(
          animation: Listenable.merge([reveal, squash]),
          child: filled ? asset : Opacity(opacity: .22, child: asset),
          builder: (_, child) {
            final progress = const Interval(
              .20,
              .88,
              curve: Curves.easeOut,
            ).transform(reveal.value);
            final stagger = (progress * 1.43 - index * .045).clamp(0.0, 1.0);
            final bounce = index == 0 ? squash.value : 0.0;
            final tilt = filled
                ? math.sin(stagger * math.pi * 2) *
                      (1 - stagger) *
                      (index.isEven ? .14 : -.14)
                : 0.0;
            return Transform.rotate(
              angle: tilt,
              child: Transform.scale(
                scaleX: (filled ? .40 + .60 * stagger : 1) * (1 + .13 * bounce),
                scaleY: (filled ? .40 + .60 * stagger : 1) * (1 - .20 * bounce),
                child: Padding(padding: const EdgeInsets.all(4), child: child),
              ),
            );
          },
        );
        return Container(
          decoration: BoxDecoration(
            color: filled ? AppTheme.paper : null,
            border: Border.all(color: AppTheme.rule),
            borderRadius: BorderRadius.circular(12),
          ),
          child: index == 0
              ? Semantics(
                  container: true,
                  label: filled
                      ? 'Interactive cat food bag'
                      : 'Interactive empty bag slot',
                  hint: 'Activate to see a reaction',
                  button: true,
                  onTap: onTap,
                  onLongPress: onLongPress,
                  child: GestureDetector(
                    key: const Key('bag-gesture-target'),
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    onDoubleTap: onDoubleTap,
                    onLongPress: onLongPress,
                    child: tile,
                  ),
                )
              : tile,
        );
      },
    ),
  );
}
