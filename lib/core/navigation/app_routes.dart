import 'package:flutter/material.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const preferences = '/preferences';
  static const results = '/results';
  static const about = '/about';

  static Future<void> push(
    BuildContext context,
    String name,
    Widget screen,
  ) async {
    // The first push makes the source route inactive for subsequent taps.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        settings: RouteSettings(name: name),
        builder: (_) => screen,
      ),
    );
  }
}
