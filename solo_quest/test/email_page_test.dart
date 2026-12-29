import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/companion/resolver.dart';
import 'package:solo_quest/data/settings.dart';

import 'app_harness.dart';
import 'emails_test.dart' show MapMail;

/// `SHOTS=<folder> flutter test test/email_page_test.dart` also saves pictures.
final _shots = Platform.environment['SHOTS'];

void main() {
  setUpAll(loadFonts);

  testWidgets('emails turn on, show the address, and clear when turned off', (t) async {
    final h = Harness(t), store = MapMail();
    await h.start(route: '/emails', mail: store);
    await t.tap(find.text('Daily'));
    await h.settle();
    late AppSettings s;
    Future<void> load() async => t.runAsync(() async => s = await AppSettings.load(h.db));
    await load();
    expect((s.mailRecord, s.mailTo), ('daily', 'someone@example.test'));
    expect(find.text('Sent to someone@example.test'), findsOneWidget);
    if (_shots != null) await h.shot('$_shots/emails.png');

    store.data['x'] = {'at': 0};
    store.offline = true;
    await t.tap(find.text('Off'));
    await h.settle();
    await load();
    expect(s.mailRecord, 'daily', reason: 'offline, so waiting mail could not be removed');
    store.offline = false;
    await t.pump(const Duration(seconds: 5));
    await t.tap(find.text('Off'));
    await h.settle();
    await load();
    expect((s.mailRecord, store.data.length), ('off', 0));
    await h.stop();
  });

  testWidgets('every companion can be chosen', (t) async {
    final h = Harness(t);
    await h.start(size: const Size(390, 1250), route: '/companion');
    for (final c in Companion.values.skip(1)) {
      expect(find.text(c.label), findsOneWidget, reason: c.label);
    }
    await t.tap(find.text('Anya'));
    await h.settle(8);
    late AppSettings s;
    await t.runAsync(() async => s = await AppSettings.load(h.db));
    expect(s.companion, 'anya');
    if (_shots != null) {
      await h.shot('$_shots/companions.png');
      await h.go('/home');
      await h.shot('$_shots/home_anya.png');
    }
    await h.stop();
  });
}
