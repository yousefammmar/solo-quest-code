import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../data/db.dart';
import '../domain/progress.dart';
import '../l10n/app_localizations.dart';
import '../l10n/names.dart';
import '../scenery/stage.dart';
import '../services/sound.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'health.dart' show remaining;

/// Rebuilds its text once a second from the stored deadline. Never the source
/// of truth, and silent while covered.
class SecondTicker extends StatefulWidget {
  const SecondTicker({super.key, required this.running, required this.builder});
  final bool running;
  final WidgetBuilder builder;
  @override
  State<SecondTicker> createState() => _SecondTickerState();
}

class _SecondTickerState extends State<SecondTicker> {
  Timer? _t;
  void _arm() {
    _t?.cancel();
    if (widget.running && TickerMode.valuesOf(context).enabled) _t = Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _arm();
  }

  @override
  void didUpdateWidget(SecondTicker old) {
    super.didUpdateWidget(old);
    if (old.running != widget.running) _arm();
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

const _training = {'walk', 'workout'};

String sessionKind(AppLocalizations l, String k) => switch (k) {
  'short' => l.shortBreak,
  'long' => l.longBreak,
  'reading' => l.reading,
  'meal' => l.mealBreak,
  'walk' => l.walk,
  'workout' => l.exercise,
  _ => l.focus,
};

String soundLabel(AppLocalizations l, String s) => switch (s) {
  'rain' => l.soundRain,
  'night' => l.soundNight,
  _ => l.none,
};

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key, this.quest, this.full = false});

  /// Occurrence id to link.
  final String? quest;
  final bool full;
  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  late String? _quest = widget.quest;
  String _kind = 'focus', _preset = 'focus';
  late int _minutes = ref.read(settingsProvider).focusMinutes;
  Sounds? _sounds;

  @override
  void initState() {
    super.initState();
    if (widget.full) SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void didUpdateWidget(FocusPage old) {
    super.didUpdateWidget(old);
    if (widget.quest != null && widget.quest != old.quest) _quest = widget.quest;
  }

  @override
  void dispose() {
    if (widget.full) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } else {
      _sounds?.ambience('none').ignore();
    }
    super.dispose();
  }

  Session? get _session {
    final s = ref.watch(sessionProvider);
    return s != null && !_training.contains(s.kind) ? s : null;
  }

  void _pick(String kind, String preset, int minutes) => setState(() {
    _kind = kind;
    _preset = preset;
    _minutes = minutes;
  });

  Future<void> _start() async {
    final l = context.l, repo = ref.read(repoProvider), other = ref.read(sessionProvider);
    if (other != null && !await confirm(context, l.replaceSession, l.replaceSessionBody, l.start)) return;
    final v = _quest == null ? null : ref.read(questViewProvider(_quest!));
    await repo.startSession(_kind, _minutes, occurrence: _kind == 'focus' ? _quest : null, title: _kind == 'focus' ? v?.title ?? '' : '');
    if (mounted) buzz(ref);
  }

  Future<void> _custom() async {
    final l = context.l;
    final kind = await choose(context, l.custom, {'focus': l.focus, 'reading': l.reading, 'meal': l.mealBreak, 'short': l.break_}, _kind);
    if (kind == null || !mounted) return;
    final m = await askNumber(context, sessionKind(l, kind), kind == 'meal' ? 30 : _minutes, max: 240, unit: l.minutes);
    if (m == null) return;
    _pick(kind, 'custom', m);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, set = ref.watch(settingsProvider), s = _session, today = ref.watch(todayProvider), repo = ref.read(repoProvider);
    final all = ref.rows(sessionsProvider), done = all.where((x) => x.kind == 'focus' && x.status == 'done' && x.day == today).toList();
    final running = s?.status == 'running', kind = s?.kind ?? _kind;
    final quest = s != null ? s.title : (_quest == null ? '' : ref.watch(questViewProvider(_quest!))?.title ?? '');
    final sounds = ref.read(soundsProvider);
    _sounds = sounds;
    sounds.ambience(running ? set.sound : 'none').ignore();
    final pose = switch (kind) {
      'reading' => Pose.reading,
      'meal' => Pose.eating,
      'short' || 'long' => Pose.relaxing,
      _ => Pose.studying,
    };
    final time = SecondTicker(
      running: running,
      builder: (c) {
        final left = s == null ? Duration(minutes: _minutes) : remaining(ref, s);
        return Semantics(
          label: l.timeLeft(spanText(l, left)),
          excludeSemantics: true,
          child: Text(clockSpan(left), textAlign: TextAlign.center, style: c.h(58, w: 700, c: widget.full ? Colors.white : null, height: 1.1).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        );
      },
    );
    final scene = SceneStage(
      scene: set.room,
      mode: set.motion,
      radius: widget.full ? 0 : 22,
      child: Align(
        // The full-screen buttons sit under the desk, not over it.
        alignment: Alignment(0, widget.full ? .62 : .85),
        child: CompanionView(companion: Companion.of(set.companion), pose: pose, size: 250, label: poseName(l, pose.key)),
      ),
    );
    final buttons = tiles([
      if (s == null)
        PillButton(l.start, icon: 'play', onTap: _start)
      else
        PillButton(running ? l.pause : l.resume, onTap: () => running ? repo.pauseSession(s) : repo.resumeSession(s)),
      PillButton(widget.full ? l.exitFull : l.fullScreen, tone: Tone.plain, onTap: () => widget.full ? goBack(context) : context.push('/focus/full')),
    ]);

    if (widget.full) {
      return Scaffold(
        backgroundColor: const Color(0xFF1B1233),
        body: Stack(
          fit: StackFit.expand,
          children: [
            scene,
            const DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.center, colors: [Color(0xB3120C28), Color(0x00120C28)])),
            ),
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 40, 20, 20),
              child: Column(
                children: [
                  time,
                  Text(quest.isEmpty ? sessionKind(l, kind) : quest, textAlign: TextAlign.center, style: context.b(15, c: Colors.white, w: 800)),
                  const Spacer(),
                  buttons,
                ],
              ),
            ),
          ],
        ),
      );
    }

    return QuestPage(
      title: l.focus,
      subtitle: l.sessionOf(done.length % 4 + 1, 4),
      children: [
        Container(
          height: MediaQuery.sizeOf(context).height < 700 ? 230 : 312,
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: t.outline, width: kOutline)),
          child: scene,
        ),
        const SizedBox(height: 14),
        FittedBox(fit: BoxFit.scaleDown, child: time),
        Text(
          [quest.isEmpty ? sessionKind(l, kind) : quest, if (kind == 'focus') l.focusXp(focusXp)].join(' · '),
          textAlign: TextAlign.center,
          style: context.b(14, c: t.muted, w: 800),
        ),
        const SizedBox(height: 10),
        if (s == null)
          Pills(
            items: {'focus': l.focusN(25), 'short': l.breakN(5), 'long': l.longN(15), 'custom': l.custom},
            value: _preset,
            fontSize: 12.5,
            onChanged: (v) {
              if (v == 'custom') {
                _custom();
                return;
              }
              _pick(v, v, const {'focus': 25, 'short': 5, 'long': 15}[v]!);
            },
          )
        else
          LinkButton(
            l.cancelSession,
            onTap: () async {
              if (await confirm(context, l.cancelSession, l.cancelSessionBody, l.cancelSession)) await repo.cancelSession(s.id);
            },
          ),
        const SizedBox(height: 10),
        RowsCard([
          InfoRow(
            title: l.quest,
            value: quest.isEmpty ? l.none : quest,
            onTap: s != null
                ? null
                : () async {
                    final open = [...ref.read(todayQuestsProvider), ...ref.read(overdueProvider), ...ref.read(undatedProvider), ...ref.read(bossesProvider)].where((v) => !v.done);
                    final r = await choose(context, l.quest, {'': l.none, for (final v in open) v.id: v.title}, _quest ?? '');
                    if (r != null) setState(() => _quest = r.isEmpty ? null : r);
                  },
          ),
          InfoRow(
            title: l.room,
            value: placeName(l, set.room),
            onTap: () async {
              final r = await choose(context, l.room, {for (final id in themeIds) id: placeName(l, id)}, set.room);
              if (r != null) await ref.put({'room': r});
            },
          ),
          InfoRow(
            title: l.sound,
            value: soundLabel(l, set.sound),
            onTap: () async {
              final r = await choose(context, l.sound, {for (final x in const ['none', 'rain', 'night']) x: soundLabel(l, x)}, set.sound, note: l.soundNote);
              if (r != null) await ref.put({'sound': r});
            },
          ),
        ]),
        const SizedBox(height: 11),
        buttons,
        const SizedBox(height: 12),
        Text(l.sessionsToday(done.length, done.fold(0, (a, x) => a + x.planned ~/ 60000)), textAlign: TextAlign.center, style: context.b(12.5, w: 800)),
        if (all.any((x) => x.status == 'done' && !_training.contains(x.kind))) ...[
          Section(l.history),
          RowsCard([
            for (final x in all.where((x) => x.status == 'done' && !_training.contains(x.kind)).take(15))
              InfoRow(icon: 'timer', title: x.title.isEmpty ? sessionKind(l, x.kind) : x.title, sub: '${shortDay(context, x.day)} · ${l.minutesN(x.planned ~/ 60000)}'),
          ]),
        ],
      ],
    );
  }
}
