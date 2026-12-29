import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'sweep.dart';

void main() {
  setUpAll(loadFonts);
  testWidgets('tablet and dark night theme', (t) => sweep(t, size: const Size(820, 1180), settings: {...en, 'theme': 'night'}));
  testWidgets('small phone, empty database', (t) => sweep(t, size: const Size(320, 640), settings: {...en, 'onboarded': true}, demo: false));
}
