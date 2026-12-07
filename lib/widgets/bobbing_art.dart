import 'dart:math' as math;

import 'package:flutter/material.dart';

class BobbingArt extends StatefulWidget {
  const BobbingArt({super.key, required this.child});
  final Widget child;

  @override
  State<BobbingArt> createState() => _BobbingArtState();
}

class _BobbingArtState extends State<BobbingArt>
    with SingleTickerProviderStateMixin {
  late final _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _phase.stop();
      _phase.value = 0;
    } else if (!_phase.isAnimating) {
      _phase.repeat();
    }
  }

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _phase,
    child: widget.child,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, math.sin(_phase.value * math.pi * 2) * 5),
      child: child,
    ),
  );
}
