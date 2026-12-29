import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'app/app.dart';
import 'app/coordinator.dart';
import 'app/demo.dart';
import 'app/providers.dart';
import 'data/db.dart';
import 'data/memory_native.dart' if (dart.library.js_interop) 'data/memory_web.dart';
import 'data/settings.dart';
import 'features/onboarding.dart';
import 'l10n/app_localizations.dart';
import 'services/notifications.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  LicenseRegistry.addLicense(() async* {
    for (final f in const ['Fredoka', 'Nunito', 'Cairo']) {
      yield LicenseEntryWithLineBreaks([f], await rootBundle.loadString('assets/fonts/OFL-$f.txt'));
    }
  });
  runApp(const Boot());
}

/// Opens the database behind the splash, then hands over at once.
class Boot extends StatefulWidget {
  const Boot({super.key});
  @override
  State<Boot> createState() => _BootState();
}

class _BootState extends State<Boot> {
  double _progress = .1;
  bool _failed = false;
  Widget? _app;
  Coordinator? _coordinator;
  final _early = <(String?, String?)>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _tap(String? action, String? payload) => _coordinator == null ? _early.add((action, payload)) : _coordinator!.onNotification(action, payload);

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      await initZone();
      setState(() => _progress = .45);
      final db = demoBuild ? AppDb(memoryDatabase()) : AppDb();
      final demo = demoBuild ? await seedDemo(db) : null;
      final settings = await AppSettings.load(db);
      setState(() => _progress = .8);
      final port = demoBuild
          ? SilentPort()
          // Browsers cannot schedule alerts, so the app reports them as off.
          : kIsWeb
          ? (SilentPort()..allowed = Permission.denied)
          : LocalNotifications();
      if (port is LocalNotifications) {
        await port.init(onTap: (r) => _tap(r.actionId, r.payload), l: lookupAppLocalizations(Locale(settings.locale ?? deviceLanguage())));
        final launch = await port.launchResponse();
        if (launch != null) _early.add((launch.actionId, launch.payload));
      }
      setState(() {
        _progress = 1;
        _app = ProviderScope(
          overrides: [
            dbProvider.overrideWithValue(db),
            initialSettings.overrideWithValue(settings),
            portProvider.overrideWithValue(port),
            if (demo != null) ...[clockProvider.overrideWithValue(demo.clock), zoneProvider.overrideWithValue(() => demo.zone)],
          ],
          child: SoloQuestApp(
            onReady: (c) {
              _coordinator = c;
              for (final (a, p) in _early) {
                c.onNotification(a, p);
              }
              _early.clear();
            },
          ),
        );
      });
    } catch (e, s) {
      debugPrint('start failed: $e\n$s');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 260),
    child:
        _app ??
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(const AppSettings(), Brightness.light),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appDelegates,
          // No navigator here: a deep link is for the real app to open.
          builder: (c, _) => SplashPage(progress: _progress, failed: _failed ? AppLocalizations.of(c).startFailed : null, onRetry: _load),
        ),
  );
}
