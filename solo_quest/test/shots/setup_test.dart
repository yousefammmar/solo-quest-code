@Tags(['shots'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'shots.dart';

// flutter test --run-skipped -t shots test/shots
void main() {
  setUpAll(loadFonts);
  for (var i = 0; i < 7; i++) {
    testWidgets('setup $i', (t) => setup(t, i), timeout: long);
  }
  testWidgets('empty quests', empty, timeout: long);
}
