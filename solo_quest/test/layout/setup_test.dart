import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';

/// Every first-run step, opened directly as it is when setup is resumed.
void main() {
  setUpAll(loadFonts);
  for (final (lang, size, text) in [('en', const Size(390, 844), 1.0), ('en', const Size(360, 640), 1.5), ('ar', const Size(360, 800), 1.3)]) {
    testWidgets('setup $lang ${size.width.toInt()}×${size.height.toInt()} text $text×', (t) async {
      for (var step = 0; step < 7; step++) {
        final h = Harness(t);
        await h.start(size: size, text: text, settings: {'locale': lang, 'setupStep': step, 'onboarded': false}, demo: false, route: '/welcome');
        expect(t.takeException(), isNull, reason: 'step $step');
        await h.stop();
        expect(t.takeException(), isNull, reason: 'leaving step $step');
      }
    });
  }
}
