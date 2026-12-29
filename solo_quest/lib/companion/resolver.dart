import '../core/dates.dart';

enum Companion {
  personal('My character'),
  luffy('Gear 5 Luffy'),
  goku('Goku'),
  vegeta('Vegeta'),
  zoro('Zoro'),
  jinwoo('Sung Jinwoo'),
  ace('Portgas D. Ace'),
  garou('Garou'),
  mimosa('Mimosa'),
  asta('Asta'),
  yor('Yor'),
  loid('Loid'),
  anya('Anya'),
  mikasa('Mikasa'),
  eren('Eren');

  const Companion(this.label);
  final String label;

  static Companion of(String? key) => values.asNameMap()[key] ?? personal;
}

/// Atlas order.
enum Pose {
  sleeping,
  wakingUp('waking_up'),
  happy,
  excited,
  studying,
  reading,
  drinkingWater('drinking_water'),
  running,
  exercising,
  eating,
  relaxing,
  celebrating,
  thinking,
  encouraging,
  onTaskCard('on_task_card'),
  peeking,
  holdingClock('holding_clock'),
  holdingBottle('holding_bottle'),
  holdingChecklist('holding_checklist');

  const Pose([this._file]);
  final String? _file;
  String get key => _file ?? name;

  static Pose of(String key) => values.firstWhere((p) => p.key == key, orElse: () => happy);
}

String poseAsset(Companion c, Pose p) => 'assets/companions/${c.name}/${p.key}.png';

/// A short, user-triggered reaction.
class Reaction {
  const Reaction(this.pose, this.until);
  final Pose pose;
  final DateTime until;
}

/// Debounces reactions: the same pose cannot restart, and nothing may
/// interrupt a reaction during its first [cooldown].
class ReactionGate {
  ReactionGate(this.clock);
  final Clock clock;
  static const cooldown = Duration(milliseconds: 900), hold = Duration(milliseconds: 3200);
  Reaction? _current;
  DateTime? _started;

  Reaction? get current => _current != null && clock().isBefore(_current!.until) ? _current : null;

  bool trigger(Pose p) {
    final now = clock(), live = current;
    if (live != null && (live.pose == p || now.difference(_started!) < cooldown)) return false;
    _started = now;
    _current = Reaction(p, now.add(hold));
    return true;
  }
}

class CompanionContext {
  const CompanionContext({
    required this.now,
    this.onPrayer = false,
    this.reaction,
    this.session,
    this.sessionTitlePose,
    this.reminder,
    this.reminderAt,
    this.sleepFrom = 23 * 60,
    this.wakeAt = 5 * 60 + 45,
    this.firstMorningOpen = false,
    this.openQuests = 0,
    this.doneQuests = 0,
    this.pendingPriority = false,
    this.morningPlan = false,
    this.eveningReview = false,
  });

  /// Local wall-clock time.
  final DateTime now;
  final bool onPrayer, firstMorningOpen, pendingPriority, morningPlan, eveningReview;
  final Reaction? reaction;

  /// Kind of the running session: focus, short, long, walk, workout, meal, reading.
  final String? session;
  final Pose? sessionTitlePose;

  /// Kind of the next reminder and when it fires.
  final String? reminder;
  final DateTime? reminderAt;
  final int sleepFrom, wakeAt, openQuests, doneQuests;
}

const reminderLead = Duration(minutes: 15);

/// The one place that decides what the companion does. Null hides it.
Pose? resolvePose(CompanionContext c) {
  if (c.onPrayer) return null;
  if (c.reaction != null && c.now.isBefore(c.reaction!.until)) return c.reaction!.pose;
  switch (c.session) {
    case 'focus':
      return Pose.studying;
    case 'reading':
      return Pose.reading;
    case 'walk':
      return Pose.running;
    case 'workout':
      return c.sessionTitlePose ?? Pose.exercising;
    case 'meal':
      return Pose.eating;
    case 'short' || 'long':
      return Pose.relaxing;
  }
  if (c.reminderAt != null) {
    final left = c.reminderAt!.difference(c.now);
    if (!left.isNegative && left <= reminderLead) {
      return c.reminder == 'water' ? Pose.holdingBottle : Pose.holdingClock;
    }
  }
  if (inWindow(minuteOf(c.now), c.sleepFrom, c.wakeAt)) return Pose.sleeping;
  if (c.firstMorningOpen) return Pose.wakingUp;
  if (c.morningPlan || c.eveningReview) return Pose.holdingChecklist;
  if (c.openQuests == 0 && c.doneQuests == 0) return Pose.thinking;
  if (c.pendingPriority) return Pose.encouraging;
  return Pose.relaxing;
}
