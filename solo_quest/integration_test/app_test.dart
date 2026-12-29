import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:solo_quest/main.dart' as app;

/// The real app with its real database, on a phone or simulator:
///   flutter test integration_test -d DEVICE
/// Uses English. It adds one quest per run and never clears existing data.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest sets up, adds a quest, completes it and undoes it', (tester) async {
    Future<void> until(Finder f) async {
      for (var i = 0; i < 150; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (f.evaluate().isNotEmpty) return;
      }
      final seen = [for (final t in tester.widgetList<Text>(find.byType(Text))) t.data];
      fail('$f did not appear. On screen: $seen');
    }

    Future<void> tap(String text) async {
      final f = find.text(text);
      await until(f);
      await tester.ensureVisible(f.last);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(f.last);
      await tester.pump(const Duration(milliseconds: 500));
    }

    app.main();
    final start = find.text('Get started'), home = find.text('Quick add task');
    await until(find.byWidgetPredicate((w) => w is Text && (w.data == 'Get started' || w.data == 'Quick add task')));
    if (home.evaluate().isEmpty && start.evaluate().isNotEmpty) {
      await tap('Get started');
      await tap('Next');
      await tap('Continue');
      await until(find.byType(TextField));
      await tester.enterText(find.byType(TextField).first, 'Guest');
      await tap('Continue');
      await tap('Use without an account');
      await tap('Not now');
      await tap('Choose city by hand');
      await tap('Amman, Jordan');
      await tap('Finish setup');
    }

    final name = 'Check ${DateTime.now().millisecondsSinceEpoch % 100000}';
    await tap('Quick add task');
    await until(find.text('New quest'));
    await tester.enterText(find.byType(TextField).first, name);
    await tap('Save quest');
    await tap('Quests');
    await until(find.text(name));
    final done = find.bySemanticsLabel('Complete $name'), undo = find.bySemanticsLabel('Undo $name');
    await until(done);
    await tester.ensureVisible(done);
    await tester.tap(done);
    await until(undo);
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await until(done);

    for (final tab in ['Calendar', 'Prayer', 'Hero', 'Home']) {
      await tap(tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
