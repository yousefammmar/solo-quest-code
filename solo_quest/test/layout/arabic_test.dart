import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'sweep.dart';

void main() {
  setUpAll(loadFonts);
  testWidgets('430×932 Arabic', (t) => sweep(t, size: const Size(430, 932), settings: ar));
  testWidgets('360×800 Arabic', (t) => sweep(t, size: const Size(360, 800), settings: ar));
}
