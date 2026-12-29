import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/ui/kit.dart';

import '../app_harness.dart';

const long = Timeout(Duration(minutes: 4));

/// Every page of the demo day at the design's 390×844 size.
Future<void> pages(WidgetTester t, String lang) async {
  final h = Harness(t);
  await h.start(settings: {'locale': lang});
  for (final r in allRoutes) {
    await h.go(r);
    final name = r.substring(1).replaceAll(RegExp('[^a-zA-Z0-9]+'), '_');
    await h.shot('docs/screens/$lang/$name.png');
    if (r == '/calendar') {
      for (final v in ['week', 'month']) {
        t.widget<Pills<String>>(find.byType(Pills<String>)).onChanged(v);
        await h.settle();
        await h.shot('docs/screens/$lang/calendar_view_$v.png');
      }
    }
    if (r == '/quests') {
      await t.tap(find.bySemanticsLabel(lang == 'ar' ? 'مهمة جديدة' : 'New quest').first);
      await h.settle();
      await h.shot('docs/screens/$lang/quest_new.png');
      h.router.pop();
      await h.settle();
    }
  }
  await h.stop();
}

/// The five main pages in one theme.
Future<void> theme(WidgetTester t, String id) async {
  final h = Harness(t);
  await h.start(settings: {'locale': 'en', 'theme': id});
  for (final (r, name) in [('/home', 'home'), ('/quests', 'quests'), ('/prayer', 'prayer'), ('/hero?tab=collection', 'collection'), ('/hero', 'hero')]) {
    await h.go(r);
    await h.shot('docs/screens/themes/${id}_$name.png');
  }
  await h.stop();
}

/// One onboarding step on a new install.
Future<void> setup(WidgetTester t, int step) async {
  final h = Harness(t);
  await h.start(settings: {'locale': 'en', 'setupStep': step, 'onboarded': false}, demo: false, route: '/welcome');
  await h.shot('docs/screens/en/welcome_$step.png');
  await h.stop();
}

Future<void> empty(WidgetTester t) async {
  final h = Harness(t);
  await h.start(settings: {'locale': 'en'}, demo: false, route: '/quests');
  await h.shot('docs/screens/en/quests_empty.png');
  await h.stop();
}
