import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/coordinator.dart';
import '../app/providers.dart';
import '../companion/resolver.dart';
import '../companion/view.dart';
import '../services/emails.dart';
import '../ui/kit.dart';
import '../ui/theme.dart';

/// Opt-in emails. Off until the person turns one on and signs in.
class EmailsPage extends ConsumerStatefulWidget {
  const EmailsPage({super.key});
  @override
  ConsumerState<EmailsPage> createState() => _EmailsPageState();
}

class _EmailsPageState extends ConsumerState<EmailsPage> {
  bool _busy = false;

  Future<void> _change(Map<String, Object?> change) async {
    if (_busy) return;
    setState(() => _busy = true);
    final next = ref.read(settingsProvider).put(change);
    try {
      final box = await ref.read(mailStoreProvider)(ask: true);
      ref.read(mailSyncProvider).forget();
      // Off means off: what is still waiting goes before the switch moves.
      if (!next.mailOn && box != null) await clearMail(box.store);
      await ref.put({...change, 'mailTo': box?.email});
    } catch (_) {
      if (mounted) toast(context, context.l.emailsFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, t = context.t, s = ref.watch(settingsProvider), can = ref.watch(mailReadyProvider);
    return QuestPage(
      title: l.emails,
      subtitle: s.mailOn && s.mailTo != null ? l.emailsTo(s.mailTo!) : l.emailsSub,
      inShell: false,
      children: [
        Center(child: PoseImage(Companion.of(s.companion), Pose.holdingChecklist, size: 150)),
        const SizedBox(height: 10),
        if (!can)
          InkCard(color: t.soft, child: Text(l.emailsNotConfigured, style: context.b(13.5, w: 800)))
        else ...[
          Section(l.emailRecord),
          Pills(items: {'off': l.off, 'daily': l.daily, 'weekly': l.weekly}, value: s.mailRecord, onChanged: (v) => _change({'mailRecord': v})),
          const SizedBox(height: 8),
          Text(l.emailRecordNote, style: context.b(12.5, c: t.muted)),
          const SizedBox(height: 14),
          RowsCard([
            InfoRow(
              icon: 'bell',
              title: l.emailReminders,
              sub: l.emailRemindersSub,
              trailing: InkSwitch(s.mailReminders, label: l.emailReminders, onChanged: _busy ? null : (v) => _change({'mailReminders': v})),
            ),
          ]),
          const SizedBox(height: 12),
          Text([if (s.mailTo == null) l.emailsSignIn, l.emailsPrivacy, l.emailsDelay].join('\n\n'), style: context.b(12.5, c: t.muted)),
        ],
      ],
    );
  }
}
