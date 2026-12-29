import 'package:flutter_test/flutter_test.dart';
import 'package:solo_quest/companion/resolver.dart';

final noon = DateTime(2026, 12, 28, 12);

void main() {
  test('every pose key round-trips and an unknown companion falls back', () {
    for (final p in Pose.values) {
      expect(Pose.of(p.key), p);
    }
    expect(Companion.of('nobody'), Companion.personal);
  });

  test('contexts reach their poses', () {
    Pose? at(CompanionContext c) => resolvePose(c);
    expect(at(CompanionContext(now: DateTime(2026, 1, 1, 23, 30))), Pose.sleeping);
    expect(at(CompanionContext(now: DateTime(2026, 1, 1, 3))), Pose.sleeping);
    expect(at(CompanionContext(now: DateTime(2026, 1, 1, 7), firstMorningOpen: true, openQuests: 2)), Pose.wakingUp);
    expect(at(CompanionContext(now: noon, session: 'focus')), Pose.studying);
    expect(at(CompanionContext(now: noon, session: 'reading')), Pose.reading);
    expect(at(CompanionContext(now: noon, session: 'walk')), Pose.running);
    expect(at(CompanionContext(now: noon, session: 'workout')), Pose.exercising);
    expect(at(CompanionContext(now: noon, session: 'meal')), Pose.eating);
    expect(at(CompanionContext(now: noon, session: 'short')), Pose.relaxing);
    expect(at(CompanionContext(now: noon)), Pose.thinking);
    expect(at(CompanionContext(now: noon, openQuests: 3, pendingPriority: true)), Pose.encouraging);
    expect(at(CompanionContext(now: noon, openQuests: 3, morningPlan: true)), Pose.holdingChecklist);
    final soon = noon.add(const Duration(minutes: 10));
    expect(at(CompanionContext(now: noon, reminder: 'quest', reminderAt: soon)), Pose.holdingClock);
    expect(at(CompanionContext(now: noon, reminder: 'water', reminderAt: soon)), Pose.holdingBottle);
    expect(at(CompanionContext(now: noon, reminder: 'quest', reminderAt: noon.add(const Duration(minutes: 16)), openQuests: 1)), Pose.relaxing);
    for (final p in Pose.values) {
      expect(at(CompanionContext(now: noon, session: 'focus', reaction: Reaction(p, noon.add(const Duration(seconds: 1))))), p);
    }
  });

  test('nothing appears on Prayer, not even a reaction', () {
    expect(resolvePose(CompanionContext(now: noon, onPrayer: true, reaction: Reaction(Pose.celebrating, noon.add(const Duration(minutes: 1))))), isNull);
  });

  test('reactions are debounced and expire', () {
    var now = noon;
    final g = ReactionGate(() => now);
    expect(g.trigger(Pose.happy), isTrue);
    expect(g.trigger(Pose.happy), isFalse);
    expect(g.trigger(Pose.drinkingWater), isFalse); // still in cooldown
    now = now.add(const Duration(seconds: 1));
    expect(g.trigger(Pose.drinkingWater), isTrue);
    now = now.add(const Duration(seconds: 4));
    expect(g.current, isNull);
  });
}
