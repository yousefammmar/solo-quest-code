import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'sweep.dart';

void main() {
  setUpAll(loadFonts);
  testWidgets('360×800', (t) => sweep(t, size: const Size(360, 800), settings: en));
  testWidgets('390×844', (t) => sweep(t, size: const Size(390, 844), settings: en));
}
