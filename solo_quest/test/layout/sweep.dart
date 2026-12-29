import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/app/shell.dart';
import 'package:solo_quest/ui/kit.dart';

import '../app_harness.dart';

const en = {'locale': 'en'}, ar = {'locale': 'ar'};

/// Every page, scrolled to its end, must lay out without a single exception.
Future<void> sweep(WidgetTester tester, {required Size size, double text = 1, Map<String, Object?> settings = const {}, bool demo = true}) async {
  final h = Harness(tester);
  await h.start(size: size, text: text, settings: settings, demo: demo);
  final bad = <String>[];
  void check(String where) {
    for (Object? e = tester.takeException(); e != null; e = tester.takeException()) {
      bad.add('$where: ${'$e'.split('\n').first}');
    }
  }

  check('start');
  for (final r in demo ? allRoutes : allRoutes.where((r) => !r.contains('/view/'))) {
    await h.go(r);
    check(r);
    if (r == '/calendar') {
      for (final v in ['week', 'month']) {
        tester.widget<Pills<String>>(find.byType(Pills<String>)).onChanged(v);
        await h.settle();
        check('$r $v');
      }
    }
    final nav = find.byType(NavBar);
    if (nav.evaluate().isNotEmpty && tester.getSize(nav).height > 140) bad.add('$r: navigation bar is ${tester.getSize(nav).height} tall');
    final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
    if (lists.evaluate().isNotEmpty) {
      final p = tester.state<ScrollableState>(lists.first).position;
      for (var i = 0; i < 40 && p.hasContentDimensions && p.pixels < p.maxScrollExtent - 1; i++) {
        p.jumpTo((p.pixels + 400).clamp(0, p.maxScrollExtent));
        await tester.pump(const Duration(milliseconds: 50));
        check('$r (scrolled)');
      }
    }
  }
  await h.stop();
  check('stop');
  expect(bad.toSet(), isEmpty);
}

