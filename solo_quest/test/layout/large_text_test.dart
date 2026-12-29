import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'sweep.dart';

void main() {
  setUpAll(loadFonts);
  testWidgets('360×800 text 1.5×', (t) => sweep(t, size: const Size(360, 800), text: 1.5, settings: en));
  testWidgets('360×800 Arabic text 1.5×', (t) => sweep(t, size: const Size(360, 800), text: 1.5, settings: ar));
}
