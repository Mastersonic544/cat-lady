import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_copy.dart';
import '../models/calculation_result.dart';

enum ShareOutcome { shared, dismissed, unavailable }

class ShareService {
  const ShareService();

  static String messageFor(CalculationResult result) =>
      'My Cat Lady score: ${result.catPercentage} (${result.bagCount}/10 cat food bags)!\n'
      'Illustrative match score: ${result.matchPercentage}.\n'
      '$shareDisclaimer';

  Future<ShareOutcome> share(String message, {Rect? origin}) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      return ShareOutcome.unavailable;
    }
    try {
      final response = await SharePlus.instance.share(
        ShareParams(text: message, sharePositionOrigin: origin),
      );
      return switch (response.status) {
        ShareResultStatus.success => ShareOutcome.shared,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
        ShareResultStatus.unavailable => ShareOutcome.unavailable,
      };
    } on PlatformException {
      return ShareOutcome.unavailable;
    } on MissingPluginException {
      return ShareOutcome.unavailable;
    }
  }
}
