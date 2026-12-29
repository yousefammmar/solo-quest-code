import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../data/db.dart';
import '../services/google.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';
import 'calendar.dart';
import 'calendar_items.dart';

/// Connection, choices, conflicts and honest status for Google Calendar.
class GooglePage extends ConsumerWidget {
  const GooglePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), sync = ref.watch(syncProvider), n = ref.read(syncProvider.notifier);
    final c = Companion.of(s.companion), on = s.googleAccount != null;
    final cals = ref.rows(gCalendarsProvider).where((x) => x.account == s.googleAccount && !x.owned).toList();
    final waiting = ref.rows(outboxProvider).where((o) => o.account == s.googleAccount).toList();
    final conflicts = waiting.where((o) => o.state == 'conflict').toList();
    final error = sync.error ?? s.lastSyncError;
    final db = ref.read(dbProvider);

    Future<void> select(GCalendar x, bool v) async {
      await (db.update(db.gCalendars)..where((g) => g.account.equals(x.account) & g.id.equals(x.id))).write(GCalendarsCompanion(selected: Value(v), syncToken: const Value(null)));
      n.refresh().ignore();
    }

    return QuestPage(
      title: l.googleCalendar,
      subtitle: l.connectionAndSync,
      onRefresh: on ? n.refresh : null,
      children: [
        InkCard(
          child: Row(
            children: [
              PoseImage(c, Pose.holdingChecklist, size: 100),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(on ? l.connected : l.notConnected, style: context.h(17)),
                    Text(on ? '${s.googleEmail}\n${syncText(context, ref)}' : l.seeLectures, style: context.b(13, c: t.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        if (!GoogleConfig.signIn && !on) ...[
          PillButton(l.connectGoogleCalendar, tone: Tone.plain, onTap: null),
          const SizedBox(height: 7),
          Text(l.googleNotConfigured, textAlign: TextAlign.center, style: context.b(12.5, c: t.muted)),
        ] else
          PillButton(
            on ? l.syncNow : l.connectGoogleCalendar,
            tone: Tone.plain,
            busy: sync.busy,
            onTap: () async {
              if (on && !sync.needsConsent) return n.refresh();
              final ok = await n.connect();
              if (context.mounted && !ok) context.push('/sync-error');
            },
          ),
        Section(l.whatToSync),
        RowsCard([
          InfoRow(
            icon: 'calendar',
            title: l.readEvents,
            trailing: InkSwitch(s.calRead, label: l.readEvents, onChanged: on ? (v) => ref.put({'calRead': v}).then((_) => n.refresh()) : null),
          ),
          InfoRow(
            icon: 'quest',
            title: l.addQuestsToCalendar,
            sub: l.ownCalendarOnly,
            trailing: InkSwitch(
              s.calExport,
              label: l.addQuestsToCalendar,
              onChanged: !on
                  ? null
                  : (v) async {
                      if (v) {
                        if (!await n.enableExport()) return;
                      } else {
                        await ref.put({'calExport': false});
                      }
                      n.refresh().ignore();
                    },
            ),
          ),
          InfoRow(icon: 'prayer', title: l.showPrayerMarkers, sub: l.onPhoneOnly, trailing: InkSwitch(s.calPrayer, label: l.showPrayerMarkers, onChanged: (v) => ref.put({'calPrayer': v}))),
        ]),
        if (cals.isNotEmpty) ...[
          Section(l.calendars),
          RowsCard([
            for (final x in cals)
              InfoRow(
                leading: Container(width: 14, height: 14, decoration: BoxDecoration(color: hexColor(x.color), shape: BoxShape.circle, border: Border.all(color: t.outline, width: 1.4))),
                title: x.name,
                minHeight: 48,
                trailing: InkSwitch(x.selected, label: x.name, onChanged: (v) => select(x, v)),
              ),
          ]),
        ],
        if (conflicts.isNotEmpty) ...[
          Section(l.changedTwice),
          for (final o in conflicts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkCard(
                color: t.danger,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ref.watch(questViewProvider(o.occurrenceId))?.title ?? l.quest, style: context.b(14.5, w: 800)),
                    Text(l.conflictBody, style: context.b(12.5, c: t.muted)),
                    const SizedBox(height: 8),
                    tiles([
                      PillButton(l.keepMine, height: 44, onTap: () => n.resolve(o, mine: true)),
                      PillButton(l.useGoogles, height: 44, tone: Tone.plain, onTap: () => n.resolve(o, mine: false)),
                    ]),
                  ],
                ),
              ),
            ),
        ],
        if (on && error != null) ...[
          Section(l.syncProblem),
          InkCard(
            color: t.danger,
            child: Row(
              children: [
                PoseImage(c, Pose.thinking, size: 92),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sync.needsConsent ? l.signInAgain : l.offline, style: context.h(17)),
                      Text('${syncText(context, ref)}. ${waiting.isEmpty ? l.nothingWaiting : l.changesWaiting(waiting.length)}', style: context.b(13, c: t.muted)),
                      LinkButton(sync.needsConsent ? l.connectGoogle : l.tryAgain, size: 13, onTap: sync.needsConsent ? n.connect : n.refresh),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (on) ...[
          const SizedBox(height: 10),
          LinkButton(
            l.disconnect,
            onTap: () async {
              if (await confirm(context, l.disconnectTitle, l.disconnectBody, l.disconnect)) await n.disconnect();
            },
          ),
        ],
      ],
    );
  }
}
