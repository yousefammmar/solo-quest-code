@Tags(['shots'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/ui/theme.dart';

import '../app_harness.dart';
import 'shots.dart';

// flutter test --run-skipped -t shots test/shots
void main() {
  setUpAll(loadFonts);
  for (final id in themeIds) {
    testWidgets('theme $id', (t) => theme(t, id), timeout: long);
  }
}
