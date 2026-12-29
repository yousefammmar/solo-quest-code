import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:solo_quest/app/app.dart';
import 'package:solo_quest/app/coordinator.dart';
import 'package:solo_quest/app/demo.dart';
import 'package:solo_quest/app/providers.dart';
import 'package:solo_quest/data/db.dart';
import 'package:solo_quest/data/settings.dart';
import 'package:solo_quest/services/emails.dart';
import 'package:solo_quest/services/notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'helpers.dart';

Future<void> loadFonts() async {
  for (final f in ['Fredoka', 'Nunito', 'Cairo']) {
    await (FontLoader(f)..addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())))).load();
  }
}

class Harness {
  Harness(this.tester);
  final WidgetTester tester;
  final db = AppDb(NativeDatabase.memory());
  final key = GlobalKey();

  Future<void> start({
    Size size = const Size(390, 844),
    double dpr = 1,
    double text = 1,
    Map<String, Object?> settings = const {},
    bool demo = true,
    String route = '/home',
    bool sideEffects = false,
    MailStore? mail,
  }) async {
    initZones();
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
    tester.view
      ..devicePixelRatio = dpr
      ..physicalSize = size * dpr
      ..padding = FakeViewPadding(top: 47 * dpr, bottom: 20 * dpr);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('hemanthraj/flutter_compass'), (_) async => null);
    late AppSettings s;
    DateTime Function() clock = () => DateTime.utc(2026, 12, 28, 8, 5);
    tz.Location zone = amman;
    await tester.runAsync(() async {
      if (demo) {
        final d = await seedDemo(db);
        // Frozen at the seeded minute so every run looks the same.
        final t = d.clock();
        clock = () => t;
        zone = d.zone;
      }
      s = (await AppSettings.load(db)).put(settings);
      await s.save(db);
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            dbProvider.overrideWithValue(db),
            initialSettings.overrideWithValue(s),
            portProvider.overrideWithValue(SilentPort()),
            clockProvider.overrideWithValue(clock),
            zoneProvider.overrideWithValue(() => zone),
            if (mail != null) ...[
              mailReadyProvider.overrideWithValue(true),
              mailStoreProvider.overrideWithValue(({ask = false}) async => (store: mail, email: 'someone@example.test')),
            ],
          ],
          child: SoloQuestApp(initial: route, sideEffects: sideEffects),
        ),
      ),
    );
    await settle();
  }

  /// Scenes never stop moving, so this pumps a fixed amount instead.
  Future<void> settle([int frames = 6]) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  BuildContext get context => tester.element(find.byType(Navigator).first);
  GoRouter get router => GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> go(String route) async {
    router.go(route);
    await settle();
  }

  Future<void> shot(String path) async {
    // Images decode outside the fake clock.
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pump(const Duration(milliseconds: 100));
    }
    final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final img = await b.toImage(pixelRatio: tester.view.devicePixelRatio);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(d!.buffer.asUint8List());
      img.dispose();
    });
  }

  Future<void> stop() async {
    await tester.pumpWidget(const SizedBox());
    // Stream clean-up runs on the fake clock, so awaiting close would hang.
    db.close().ignore();
    await tester.pump(const Duration(seconds: 9));
  }
}

const allRoutes = [
  '/home',
  '/quests',
  '/quests/view/thesis%40once',
  '/calendar',
  '/prayer',
  '/prayer/qibla',
  '/prayer/reminders',
  '/hero',
  '/hero?tab=collection',
  '/hero/character',
  '/hero/skills',
  '/hero/inventory',
  '/hero/achievements',
  '/hero/weekly',
  '/water',
  '/training',
  '/habits',
  '/focus',
  '/focus/full',
  '/journal',
  '/reflection',
  '/summary',
  '/notifications',
  '/settings',
  '/profile',
  '/companion',
  '/theme',
  '/notification-settings',
  '/reminders-off',
  '/place',
  '/google',
  '/sync-error',
  '/widgets',
  '/backup',
  '/emails',
  '/delete',
  '/level-up',
  '/rank-up?from=C&to=B',
];
