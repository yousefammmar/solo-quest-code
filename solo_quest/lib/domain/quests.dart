import '../core/dates.dart';
import '../data/db.dart';
import 'progress.dart';
import 'recurrence.dart';

const once = 'once';

String occurrenceId(String questId, String originalDay) => '$questId@$originalDay';

/// One thing to do: a quest merged with whatever its occurrence row overrides.
class QuestView {
  QuestView(this.quest, this.originalDay, this.row, this.steps);

  final Quest quest;
  final String originalDay;
  final Occurrence? row;
  final List<Subtask> steps;

  String get id => occurrenceId(quest.id, originalDay);
  String get title => row?.title ?? quest.title;
  String get description => row?.description ?? quest.description;
  String? get day => row?.movedDay ?? (originalDay == once ? quest.day : originalDay);
  int? get minute {
    final m = row?.movedDay != null ? (row!.movedMinute ?? quest.minute) : quest.minute;
    return m == -1 ? null : m;
  }

  bool get repeats => quest.recurrence.isNotEmpty;
  bool get done => row?.doneAt != null;
  int get xp => questXp[quest.difficulty] ?? 25;
  Set<String> get stepsDone => (row?.stepsDone ?? '').split(',').where((s) => s.isNotEmpty).toSet();
  int get stepsDoneCount => steps.where((s) => stepsDone.contains(s.id)).length;

  /// Progress shown on bars: subtasks when there are any, else completions.
  int get total => steps.isNotEmpty ? steps.length : quest.target;
  int get count => done ? total : (steps.isNotEmpty ? stepsDoneCount : row?.progress ?? 0);

  /// Last local day on which this still counts as on time.
  String? get due => quest.kind == 'weekly' && day != null ? addDays(weekStart(day!), 6) : quest.deadline ?? day;

  bool overdue(String today, int nowMinute) {
    if (done || due == null) return false;
    final c = due!.compareTo(today);
    return c < 0 || (c == 0 && quest.kind == 'daily' && quest.deadline == null && minute != null && minute! < nowMinute);
  }
}

/// All occurrences whose effective day falls in [from, to], both inclusive.
/// Unscheduled quests come along when [unscheduled] is set.
List<QuestView> expand({
  required List<Quest> quests,
  required List<Occurrence> rows,
  required List<Subtask> steps,
  required String from,
  required String to,
  bool unscheduled = false,
}) {
  final byId = {for (final r in rows) r.id: r};
  final byQuest = <String, List<Occurrence>>{};
  for (final r in rows) {
    (byQuest[r.questId] ??= []).add(r);
  }
  final stepsOf = <String, List<Subtask>>{};
  for (final s in steps) {
    (stepsOf[s.questId] ??= []).add(s);
  }
  bool inside(String? d) => d != null && d.compareTo(from) >= 0 && d.compareTo(to) <= 0;
  final out = <QuestView>[];
  for (final q in quests) {
    if (q.archived) continue;
    final st = (stepsOf[q.id] ?? [])..sort((a, b) => a.sort.compareTo(b.sort));
    final rule = Recurrence.parse(q.recurrence);
    if (rule == null || q.day == null) {
      final v = QuestView(q, once, byId[occurrenceId(q.id, once)], st);
      if (v.row?.skipped ?? false) continue;
      if (v.day == null ? unscheduled : inside(v.day)) out.add(v);
      continue;
    }
    final seen = <String>{};
    for (var d = from.compareTo(q.day!) > 0 ? from : q.day!; d.compareTo(to) <= 0; d = addDays(d, 1)) {
      if (!rule.occursOn(q.day!, d)) continue;
      final v = QuestView(q, d, byId[occurrenceId(q.id, d)], st);
      seen.add(d);
      if (!(v.row?.skipped ?? false) && inside(v.day)) out.add(v);
    }
    // Occurrences moved here from outside the range, and finished history.
    for (final r in byQuest[q.id] ?? const <Occurrence>[]) {
      if (r.skipped || seen.contains(r.originalDay)) continue;
      final v = QuestView(q, r.originalDay, r, st);
      if (inside(v.day) && (r.movedDay != null || r.doneAt != null)) out.add(v);
    }
  }
  out.sort(compareViews);
  return out;
}

int compareViews(QuestView a, QuestView b) {
  int c = (a.day ?? '9').compareTo(b.day ?? '9');
  if (c != 0) return c;
  c = a.quest.sort.compareTo(b.quest.sort);
  if (c != 0) return c;
  c = (a.minute ?? 9999).compareTo(b.minute ?? 9999);
  if (c != 0) return c;
  c = b.quest.priority.compareTo(a.quest.priority);
  return c != 0 ? c : a.id.compareTo(b.id);
}

/// Open quests by priority, then time. Ordering the user dragged wins ties.
List<QuestView> topThree(List<QuestView> today) {
  final open = today.where((v) => !v.done && v.quest.kind == 'daily').toList()
    ..sort((a, b) {
      final p = b.quest.priority.compareTo(a.quest.priority);
      return p != 0 ? p : compareViews(a, b);
    });
  return open.take(3).toList()..sort((a, b) => (a.minute ?? 9999).compareTo(b.minute ?? 9999));
}
