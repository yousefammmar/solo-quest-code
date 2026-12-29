import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Found with Chrome's accessibility tree: the + button had been merged into
/// the heading, so a screen reader could not press it.
void main() {
  setUpAll(loadFonts);
  testWidgets('heading and + are separate for screen readers', (tester) async {
    final handle = tester.ensureSemantics(), h = Harness(tester);
    await h.start(size: const Size(390, 844), settings: {'locale': 'en'}, demo: true);
    await h.go('/quests');
    final plus = tester.getSemantics(find.bySemanticsLabel('New quest')).getSemanticsData();
    expect(plus.flagsCollection.isButton, isTrue);
    expect(plus.flagsCollection.isHeader, isFalse);
    expect(plus.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
    await h.stop();
  });
}
