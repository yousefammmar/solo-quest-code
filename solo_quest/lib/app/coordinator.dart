import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../companion/resolver.dart';
import '../core/dates.dart';
import '../core/platform.dart';
import '../data/db.dart';
import '../domain/progress.dart';
import '../l10n/app_localizations.dart';
import '../services/calendar_sync.dart';
import '../services/emails.dart';
import '../services/google.dart';
import '../services/home_widgets.dart';
import '../services/notifications.dart';
import '../services/sound.dart';
import 'providers.dart';

final soundsProvider = Provider((ref) {
  final s = Sounds();
  ref.onDispose(s.dispose);
  return s;
});

/// Null while unknown, false when the system blocks alerts.
class PermissionNotifier extends Notifier<bool?> {
  @override
  bool? build() => null;
  Future<void> refresh() async {
    try {
      final p = await ref.read(portProvider).permission();
      state = switch (p) {
        Permission.granted => true,
        Permission.denied => false,
        Permission.unknown => null,
      };
    } catch (_) {
      state = null;
    }
  }
}

final notifyAllowedProvider = NotifierProvider<PermissionNotifier, bool?>(PermissionNotifier.new);

class SyncState {
  const SyncState({this.busy = false, this.error, this.needsConsent = false});
  final bool busy, needsConsent;
  final String? error;
}

/// Google Calendar connection for the signed-in account.
class SyncNotifier extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState();

  SettingsNotifier get _settings => ref.read(settingsProvider.notifier);

  CalendarSync? _engine() {
    final account = ref.read(settingsProvider).googleAccount;
    if (account == null) return null;
    return CalendarSync(
      ref.read(dbProvider),
      CalendarApi(
        ref.read(httpProvider),
        ({required write, expired}) => ref.read(authProvider).token(write ? writeScopes : readScopes, expired: expired),
      ),
      ref.read(clockProvider),
      ref.read(zoneProvider),
      account,
    );
  }

  /// Identity first, calendar consent second. Either can be declined.
  Future<bool> connect() async {
    state = const SyncState(busy: true);
    try {
      final auth = ref.read(authProvider);
      final a = await auth.restore() ?? await auth.signIn();
      await auth.token(readScopes, ask: true);
      final old = ref.read(settingsProvider).googleAccount;
      if (old != null && old != a.id) await CalendarSync.forget(ref.read(dbProvider), old);
      await _settings.put({'googleAccount': a.id, 'googleEmail': a.email});
      await refresh();
      return true;
    } catch (e) {
      state = SyncState(error: '$e');
      return false;
    }
  }

  Future<bool> enableExport() async {
    try {
      await ref.read(authProvider).token(writeScopes, ask: true);
      await _settings.put({'calExport': true});
      return true;
    } catch (e) {
      state = SyncState(error: '$e', needsConsent: e is NeedsConsent);
      return false;
    }
  }

  Future<void>? _run;
  Future<void> refresh() => _run ??= _refresh().whenComplete(() => _run = null);

  Future<void> _refresh() async {
    final e = _engine();
    if (e == null) return;
    state = const SyncState(busy: true);
    final s = ref.read(settingsProvider), now = ref.read(clockProvider)().millisecondsSinceEpoch;
    try {
      if (s.calRead) await e.pull();
      final today = ref.read(todayProvider);
      await e.queueExports(ref.read(rangeProvider((today, addDays(today, 60)))), enabled: s.calExport);
      await e.push();
      await _settings.put({'lastSync': now, 'lastSyncError': null});
      state = const SyncState();
    } catch (err) {
      // Saved changes wait in the outbox. The last good time stays visible.
      await _settings.put({'lastSyncError': '$err'});
      state = SyncState(error: '$err', needsConsent: err is NeedsConsent || (err is ApiError && (err.status == 401 || err.status == 403)));
    }
  }

  Future<void> resolve(OutboxItem o, {required bool mine}) async {
    try {
      await _engine()?.resolve(o, mine: mine, repo: ref.read(repoProvider));
    } catch (e) {
      state = SyncState(error: '$e');
    }
  }

  Future<void> disconnect({bool revoke = true}) async {
    final account = ref.read(settingsProvider).googleAccount;
    if (account != null) await CalendarSync.forget(ref.read(dbProvider), account);
    await _settings.put({'googleAccount': null, 'googleEmail': null, 'lastSync': null, 'lastSyncError': null, 'calExport': false});
    state = const SyncState();
    try {
      final auth = ref.read(authProvider);
      revoke ? await auth.revokeCalendar() : await auth.signOut();
    } catch (_) {
      // Offline: local data is already gone; the grant can be removed at Google.
    }
  }
}

final syncProvider = NotifierProvider<SyncNotifier, SyncState>(SyncNotifier.new);

/// The waiting emails of the signed-in account. Null when nobody is signed in;
/// [ask] may show the Google sheet, so only a tap passes it.
final mailStoreProvider = Provider<Future<({MailStore store, String? email})?> Function({bool ask})>(
  (ref) => ({ask = false}) async {
    final auth = ref.read(authProvider);
    if (ask) {
      await auth.firebaseInit(ios: isIOS);
      await auth.firebaseUid();
    }
    final u = await auth.firebaseUser(ios: isIOS);
    return u == null ? null : (store: FirestoreMail(u.uid), email: u.email);
  },
);

/// False until the sending function exists; the page then says so.
final mailReadyProvider = Provider<bool>((_) => GoogleConfig.email);
final mailSyncProvider = Provider((_) => MailSync());

/// Ids of every badge, sticker, outfit and skill node earned so far. Once
/// earned, always earned, even if the logs behind it are deleted later.
final earnedProvider = Provider<Set<String>>((ref) => {...metGoals(ref.watch(statsProvider)), for (final u in ref.rows(unlocksProvider)) u.id});

Set<String> metGoals(Stats s) => {
  for (final b in badges) if (s.met(b.goal)) 'badge:${b.id}',
  for (final x in stickers) if (s.met(x.goal)) 'sticker:${x.pose}',
  for (final o in outfits) if (s.met(o.goal)) 'outfit:${o.id}',
  for (final n in skillTrees.values.expand((t) => t)) if (s.nodeOpen(n)) 'node:${n.id}',
};

/// Reacts to data and lifecycle. The one place with side effects.
class Coordinator with WidgetsBindingObserver {
  Coordinator(this.ref, {required this.open});
  final WidgetRef ref;

  /// Navigates to a route from a notification or widget.
  final void Function(String route) open;

  StreamSubscription<Object?>? _db, _clicks;
  Timer? _debounce, _sessionEnd;
  final _widgets = HomeWidgets();
  ProviderSubscription<Object?>? _earned, _session, _sync;

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    _db = ref.read(dbProvider).tableUpdates().listen((_) => _soon());
    _earned = ref.listenManual<Set<String>>(earnedProvider, (_, now) => _unlock(now));
    _session = ref.listenManual<Session?>(sessionProvider, (_, s) => _armSession(s), fireImmediately: true);
    // New exports go out shortly after an edit.
    Timer? push;
    _sync = ref.listenManual(rangeProvider((ref.read(todayProvider), addDays(ref.read(todayProvider), 60))), (_, _) {
      if (!ref.read(settingsProvider).calExport) return;
      push?.cancel();
      push = Timer(const Duration(seconds: 4), () => ref.read(syncProvider.notifier).refresh());
    });
    if (!demoBuild && !kIsWeb) {
      if (defaultTargetPlatform == TargetPlatform.android) {
        HomeWidget.registerInteractivityCallback(onWidgetAction).ignore();
      }
      _clicks = HomeWidget.widgetClicked.listen(_link, onError: (_) {});
      HomeWidget.initiallyLaunchedFromHomeWidget().then(_link).ignore();
    }
    await resume();
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
    _db?.cancel();
    _clicks?.cancel();
    _debounce?.cancel();
    _sessionEnd?.cancel();
    _earned?.close();
    _session?.close();
    _sync?.close();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) resume();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _soon();

  Future<void> resume() async {
    if (!demoBuild) await refreshZone();
    ref.read(minuteProvider.notifier).refresh();
    await ref.read(repoProvider).settleSession();
    await ref.read(notifyAllowedProvider.notifier).refresh();
    _soon();
    final s = ref.read(settingsProvider);
    if (!demoBuild && s.googleAccount != null) unawaited(ref.read(syncProvider.notifier).refresh());
    // The browser keeps what it has loaded once, for opening without internet.
    if (kIsWeb) {
      for (final p in Pose.values) {
        rootBundle.load(poseAsset(Companion.of(s.companion), p)).ignore();
      }
    }
    // Follow travel only where the person chose automatic location.
    if (s.place?.auto ?? false) unawaited(_follow());
  }

  Future<void> _follow() async {
    final old = ref.read(settingsProvider).place!;
    final (p, _) = await ref.read(locateProvider)(old.name);
    if (p == null) return;
    final moved = (p.lat - old.lat).abs() + (p.lng - old.lng).abs() > .05 || p.zone != old.zone;
    if (moved) await ref.read(settingsProvider.notifier).put({'place': p.toJson()});
  }

  void _soon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => reconcile().ignore());
  }

  Future<void> reconcile() async {
    try {
      await ref.read(schedulerProvider).reconcile();
    } catch (e) {
      debugPrint('scheduler: $e');
    }
    if (demoBuild || kIsWeb) return;
    try {
      await _widgets.push(ref.read(dbProvider), ref.read(clockProvider), ref.read(zoneProvider)());
    } catch (e) {
      debugPrint('home widgets: $e');
    }
    unawaited(_mail());
  }

  /// Offline or signed out: the plan is rebuilt on the next change or launch.
  Future<void> _mail() async {
    if (!ref.read(settingsProvider).mailOn || !ref.read(mailReadyProvider) || !ref.read(statsReadyProvider)) return;
    try {
      final box = await ref.read(mailStoreProvider)();
      if (box == null) return;
      final input = await ref.read(schedulerProvider).input();
      final done = <String, List<String>>{}, badges = <String, List<String>>{};
      for (final v in ref.read(doneProvider)) {
        (done[v.row!.doneDay!] ??= []).add(v.title);
      }
      for (final u in ref.rows2(unlocksProvider)) {
        if (u.id.startsWith('badge:')) {
          (badges[localDay(DateTime.fromMillisecondsSinceEpoch(u.at), input.zone)] ??= []).add(u.id.substring(6));
        }
      }
      await ref.read(mailSyncProvider).run(box.store, planMail(input, ref.read(statsProvider), done: done, badges: badges), input.now);
    } catch (e) {
      debugPrint('emails: ${e.runtimeType}');
    }
  }

  /// The stored deadline decides; this timer only makes it prompt.
  void _armSession(Session? s) {
    _sessionEnd?.cancel();
    if (s?.status != 'running') return;
    final left = s!.endsAt! - ref.read(clockProvider)().millisecondsSinceEpoch;
    _sessionEnd = Timer(Duration(milliseconds: left < 0 ? 0 : left + 50), () async {
      final done = await ref.read(repoProvider).settleSession();
      if (done?.kind == 'focus' || done?.kind == 'walk' || done?.kind == 'workout') {
        ref.read(reactionProvider.notifier).trigger(Pose.happy);
      }
    });
  }

  Future<void> _unlock(Set<String> earned) async {
    if (!ref.read(statsReadyProvider)) return;
    final db = ref.read(dbProvider), old = {for (final u in ref.rows2(unlocksProvider)) u.id};
    final fresh = earned.difference(old);
    if (fresh.isEmpty) return;
    for (final id in fresh) {
      await ref.read(repoProvider).unlock(id);
    }
    final s = ref.read(settingsProvider);
    final l = lookupAppLocalizations(Locale(s.locale ?? 'en'));
    final news = fresh.where((f) => !f.endsWith(':everyday')).toList();
    if (news.isEmpty) return;
    ref.read(reactionProvider.notifier).trigger(news.contains('badge:streak9') ? Pose.celebrating : Pose.excited);
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    await db
        .into(db.inbox)
        .insert(
          InboxCompanion.insert(
            id: 'unlock:${news.join(',')}',
            kind: 'unlock',
            title: l.newUnlock,
            body: l.unlockCount(news.length),
            route: news.any((n) => n.startsWith('badge')) ? '/hero/achievements' : '/hero/inventory',
            at: now,
            read: const Value(false),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  // --- links ----------------------------------------------------------------

  /// `soloquest://quests`, or from the iOS water widget
  /// `soloquest://water?add=250`. Android adds water without a link, because
  /// it redelivers launch intents and would count a glass twice.
  Future<void> _link(Uri? u) async {
    if (u == null || u.scheme != 'soloquest') return;
    final ml = int.tryParse(u.queryParameters['add'] ?? '');
    if (defaultTargetPlatform == TargetPlatform.iOS && u.host == 'water' && ml != null && ml > 0 && ml <= 1000) {
      await ref.read(repoProvider).addWater(ml);
      ref.read(reactionProvider.notifier).trigger(Pose.drinkingWater);
    }
    const known = {'home', 'quests', 'calendar', 'prayer', 'hero', 'water', 'training', 'habits', 'focus'};
    if (known.contains(u.host)) open('/${u.host}');
  }

  Future<void> onNotification(String? action, String? payload) async {
    final Map data;
    try {
      data = jsonDecode(payload ?? '{}') as Map;
    } catch (_) {
      return;
    }
    if (data['k'] != null) await ref.read(repoProvider).readInboxKey(data['k'] as String);
    if (action != null && action.isNotEmpty) {
      await applyAction(ref.read(dbProvider), ref.read(clockProvider), action, data);
      return;
    }
    final route = data['r'];
    if (route is String && route.startsWith('/')) open(route);
  }
}

extension on WidgetRef {
  List<T> rows2<T>(StreamProvider<List<T>> p) => read(p).value ?? <T>[];
}
