@Tags(['shots'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'shots.dart';

// flutter test --run-skipped -t shots test/shots
void main() {
  setUpAll(loadFonts);
  testWidgets('pages ar', (t) => pages(t, 'ar'), timeout: long);
}
