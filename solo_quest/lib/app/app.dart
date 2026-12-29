import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/browser_native.dart' if (dart.library.js_interop) '../core/browser_web.dart';
import '../features/settings.dart' show openRoute;
import '../l10n/app_localizations.dart';
import '../ui/theme.dart';
import 'coordinator.dart';
import 'providers.dart';
import 'router.dart';

const appDelegates = [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate];

class SoloQuestApp extends ConsumerStatefulWidget {
  const SoloQuestApp({super.key, this.initial, this.sideEffects = true, this.onReady});
  final String? initial;

  /// Off in widget tests that only look at pages.
  final bool sideEffects;

  /// Hands the coordinator to main, which wires notification taps to it.
  final void Function(Coordinator)? onReady;
  @override
  ConsumerState<SoloQuestApp> createState() => _SoloQuestAppState();
}

class _SoloQuestAppState extends ConsumerState<SoloQuestApp> {
  late final GoRouter _router = buildRouter(onboarded: ref.read(settingsProvider).onboarded, initial: widget.initial);
  Coordinator? _coordinator;

  @override
  void initState() {
    super.initState();
    if (!widget.sideEffects) return;
    final c = _coordinator = Coordinator(ref, open: (r) => ref.read(settingsProvider).onboarded ? openRoute(_router, r) : null);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await c.start();
      if (mounted) widget.onReady?.call(c);
    });
  }

  @override
  void dispose() {
    _coordinator?.stop();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    return MaterialApp.router(
      title: 'Solo Quest',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: s.locale == null ? null : Locale(s.locale!),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appDelegates,
      theme: buildTheme(s, Brightness.light),
      builder: (context, child) {
        final media = MediaQuery.of(context), ar = Localizations.localeOf(context).languageCode == 'ar';
        final theme = buildTheme(s, media.platformBrightness, highContrast: media.highContrast, arabic: ar);
        final dark = theme.extension<Tokens>()!.dark;
        final edge = EdgeInsets.only(bottom: browserBottom());
        browserColor(theme.extension<Tokens>()!.bg.toARGB32());
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent),
          child: MediaQuery(
            data: media.copyWith(
              disableAnimations: media.disableAnimations || s.reduceMotion,
              padding: media.viewInsets.bottom > 0 ? null : media.padding + edge,
              viewPadding: media.viewPadding + edge,
            ),
            child: Theme(
              data: theme,
              child: demoBuild
                  ? Stack(
                      children: [
                        child!,
                        const Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: IgnorePointer(
                              child: Text(
                                'DEMO DATA',
                                style: TextStyle(fontSize: 8, color: Color(0xFF7A8099), decoration: TextDecoration.none),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : child!,
            ),
          ),
        );
      },
    );
  }
}
