import 'dart:math';

import '../core/dates.dart';
import '../data/db.dart';

/// Every tunable number of the game lives in this file.
const questXp = {'easy': 10, 'normal': 25, 'hard': 50, 'epic': 100, 'legendary': 250};
const focusXp = 20, workoutXp = 25, habitXp = 10;

const skills = ['strength', 'intelligence', 'focus', 'discipline', 'creativity', 'vitality', 'social'];

/// XP needed to go from [level] to the next one.
int xpForLevel(int level) => 150 * level;
int xpForSkill(int value) => 10 * value;

const ranks = [
  (1, 'E'),
  (5, 'D'),
  (10, 'C'),
  (15, 'B'),
  (20, 'A'),
  (30, 'S'),
  (40, 'SS'),
  (50, 'SSS'),
  (60, 'Legendary'),
];

String rankFor(int level) => ranks.lastWhere((r) => level >= r.$1).$2;

class Level {
  const Level(this.level, this.into, this.need);

  factory Level.of(int total, [int Function(int) need = xpForLevel]) {
    var level = 1, left = max(0, total);
    while (left >= need(level)) {
      left -= need(level);
      level++;
    }
    return Level(level, left, need(level));
  }

  final int level, into, need;
  double get fraction => into / need;
  String get rank => rankFor(level);
}

/// What a level-up chest contains. Levels missing here have no chest.
const levelRewards = <int, List<String>>{
  2: ['sticker:reading'],
  6: ['outfit:training'],
  8: ['sticker:studying'],
  13: ['outfit:festive'],
  20: ['outfit:level20', 'sticker:sleeping'],
  30: ['outfit:royal'],
  40: ['outfit:shadow'],
  50: ['outfit:golden'],
};

int? nextChest(int level) => levelRewards.keys.where((l) => l > level).firstOrNull;

/// A goal on one of [Stats.metric]'s counters.
class Goal {
  const Goal(this.metric, this.target);
  final String metric;
  final int target;
}

class Badge {
  const Badge(this.id, this.pose, this.goal);
  final String id, pose;
  final Goal goal;
}

const badges = [
  Badge('streak9', 'celebrating', Goal('streak', 9)),
  Badge('bookworm', 'reading', Goal('pages', 100)),
  Badge('iron_will', 'exercising', Goal('workouts', 10)),
  Badge('well_watered', 'drinking_water', Goal('waterDays', 7)),
  Badge('deep_diver', 'studying', Goal('focus', 50)),
  Badge('boss_slayer', 'excited', Goal('bosses', 3)),
  Badge('early_riser', 'waking_up', Goal('mornings', 10)),
];

/// Collectible frames for existing poses. The poses themselves always work.
class Sticker {
  const Sticker(this.pose, this.rarity, this.goal);
  final String pose, rarity;
  final Goal goal;
}

const stickers = [
  Sticker('happy', 'common', Goal('quests', 1)),
  Sticker('encouraging', 'common', Goal('quests', 10)),
  Sticker('exercising', 'rare', Goal('workouts', 5)),
  Sticker('excited', 'rare', Goal('bosses', 1)),
  Sticker('reading', 'common', Goal('level', 2)),
  Sticker('studying', 'rare', Goal('level', 8)),
  Sticker('celebrating', 'epic', Goal('streak', 7)),
  Sticker('relaxing', 'epic', Goal('streak', 30)),
  Sticker('sleeping', 'legendary', Goal('level', 20)),
];

class Outfit {
  const Outfit(this.id, this.color, this.goal);
  final String id;
  final int color;
  final Goal goal;
}

const outfits = [
  Outfit('everyday', 0xFFFFF1D6, Goal('level', 1)),
  Outfit('training', 0xFF5BC785, Goal('level', 6)),
  Outfit('festive', 0xFFFF8A9A, Goal('level', 13)),
  Outfit('level20', 0xFFB6BDCE, Goal('level', 20)),
  Outfit('royal', 0xFF8C74E8, Goal('level', 30)),
  Outfit('shadow', 0xFF3A2B6E, Goal('level', 40)),
  Outfit('golden', 0xFFFFCB45, Goal('level', 50)),
];

class SkillNode {
  const SkillNode(this.id, this.icon, this.goal, {this.parents = const [], this.item, this.x = 0.5, this.row = 0});
  final String id, icon;
  final Goal goal;
  final List<String> parents;

  /// Inventory item granted with the node.
  final String? item;
  final double x;
  final int row;
}

SkillNode _n(String id, String icon, String m, int t, double x, int row, List<String> p, [String? item]) =>
    SkillNode(id, icon, Goal(m, t), parents: p, item: item, x: x, row: row);

final skillTrees = <String, List<SkillNode>>{
  'mind': [
    _n('reader', 'book', 'intelligence', 3, .5, 0, []),
    _n('scholar', 'cap', 'intelligence', 8, .17, 1, ['reader'], 'study_tome'),
    _n('deep_work', 'timer', 'focus', 10, .83, 1, ['reader'], 'hourglass'),
    _n('researcher', 'quest', 'intelligence', 15, .17, 2, ['scholar']),
    _n('night_owl', 'flame', 'focus', 25, .83, 2, ['deep_work']),
    _n('master', 'shield', 'intelligence', 30, .5, 3, ['researcher', 'night_owl']),
  ],
  'body': [
    _n('mover', 'flame', 'workouts', 1, .5, 0, []),
    _n('lifter', 'dumbbell', 'workouts', 10, .17, 1, ['mover'], 'iron_weights'),
    _n('hydrated', 'drop', 'waterDays', 5, .83, 1, ['mover'], 'mana_flask'),
    _n('athlete', 'dumbbell', 'workouts', 30, .17, 2, ['lifter']),
    _n('spring', 'drop', 'waterDays', 30, .83, 2, ['hydrated']),
    _n('titan', 'shield', 'strength', 25, .5, 3, ['athlete', 'spring']),
  ],
  'spirit': [
    _n('starter', 'quest', 'quests', 5, .5, 0, []),
    _n('steady', 'flame', 'streak', 7, .17, 1, ['starter'], 'streak_flame'),
    _n('reflective', 'book', 'journal', 5, .83, 1, ['starter']),
    _n('devoted', 'flame', 'streak', 30, .17, 2, ['steady']),
    _n('storyteller', 'book', 'journal', 30, .83, 2, ['reflective']),
    _n('sage', 'shield', 'discipline', 25, .5, 3, ['devoted', 'storyteller']),
  ],
  'social': [
    _n('friendly', 'shield', 'social', 3, .5, 0, []),
    _n('helper', 'check', 'social', 8, .17, 1, ['friendly'], 'guild_cape'),
    _n('creator', 'flame', 'creativity', 8, .83, 1, ['friendly']),
    _n('leader', 'shield', 'social', 15, .17, 2, ['helper']),
    _n('artist', 'book', 'creativity', 15, .83, 2, ['creator']),
    _n('legend', 'shield', 'social', 25, .5, 3, ['leader', 'artist']),
  ],
};

class Item {
  const Item(this.id, this.icon, this.tag);
  final String id, icon, tag;
}

const items = [
  Item('study_tome', 'book', 'intelligence'),
  Item('hourglass', 'timer', 'focus'),
  Item('mana_flask', 'drop', 'vitality'),
  Item('guild_cape', 'shield', 'social'),
  Item('iron_weights', 'dumbbell', 'strength'),
  Item('streak_flame', 'flame', 'discipline'),
];

/// Everything the game screens need, derived from logs. Nothing is stored twice.
class Stats {
  Stats({
    required this.today,
    required List<Reward> rewards,
    required List<QuestDone> quests,
    required List<Session> sessions,
    required List<WorkoutLog> workouts,
    required List<WaterLog> water,
    required List<(Habit, HabitLog)> habits,
    required int journal,
    required int waterGoal,
  }) {
    for (final r in rewards) {
      totalXp += r.xp;
      skillXp[r.skill] = (skillXp[r.skill] ?? 0) + r.xp;
      xpByDay[r.day] = (xpByDay[r.day] ?? 0) + r.xp;
    }
    for (final w in water) {
      waterByDay[w.day] = (waterByDay[w.day] ?? 0) + w.ml;
    }
    for (final w in workouts.where((w) => w.kind != 'rest')) {
      trainingByDay[w.day] = (trainingByDay[w.day] ?? 0) + w.minutes;
    }
    final focus = sessions.where((s) => s.kind == 'focus' && s.status == 'done').toList();
    for (final s in focus) {
      focusByDay[s.day] = (focusByDay[s.day] ?? 0) + s.planned ~/ 60000;
    }
    for (final q in quests) {
      questsByDay[q.day] = (questsByDay[q.day] ?? 0) + 1;
    }
    level = Level.of(totalXp);
    // A logged rest day keeps the streak alive; a quiet today does not end it yet.
    final active = {
      for (final e in xpByDay.entries)
        if (e.value > 0) e.key,
      for (final w in workouts) w.day,
    };
    var d = active.contains(today) ? today : addDays(today, -1);
    while (active.contains(d)) {
      streak++;
      d = addDays(d, -1);
    }
    var run = 0;
    String? prev;
    for (final a in active.toList()..sort()) {
      run = prev != null && daysBetween(prev, a) == 1 ? run + 1 : 1;
      best = max(best, run);
      prev = a;
    }
    metrics = {
      'level': level.level,
      'streak': best,
      'quests': quests.length,
      'bosses': quests.where((q) => q.kind == 'boss').length,
      'mornings': quests.where((q) => q.minute < 9 * 60).map((q) => q.day).toSet().length,
      'workouts': workouts.where((w) => w.kind != 'rest').length,
      'waterDays': waterByDay.values.where((v) => waterGoal > 0 && v >= waterGoal).length,
      'focus': focus.length,
      'pages': habits.where((h) => h.$1.pose == 'reading').fold(0, (a, h) => a + h.$2.amount),
      'journal': journal,
      for (final s in skills) if (s != 'focus') s: skill(s),
    };
  }

  final String today;
  int totalXp = 0, streak = 0, best = 0;
  final skillXp = <String, int>{};
  final xpByDay = <String, int>{},
      waterByDay = <String, int>{},
      trainingByDay = <String, int>{},
      focusByDay = <String, int>{},
      questsByDay = <String, int>{};
  late final Level level;
  late final Map<String, int> metrics;

  int skill(String s) => Level.of(skillXp[s] ?? 0, xpForSkill).level;
  int metric(String m) => metrics[m] ?? 0;
  bool met(Goal g) => metric(g.metric) >= g.target;
  double toward(Goal g) => min(1, metric(g.metric) / g.target);

  bool nodeOpen(SkillNode n) {
    final tree = skillTrees.values.firstWhere((t) => t.contains(n));
    return met(n.goal) && n.parents.every((p) => nodeOpen(tree.firstWhere((x) => x.id == p)));
  }

  bool owns(Item i) => skillTrees.values.expand((t) => t).any((n) => n.item == i.id && nodeOpen(n));

  String get topSkill => skills.reduce((a, b) => (skillXp[b] ?? 0) > (skillXp[a] ?? 0) ? b : a);

  List<int> last7(Map<String, int> by) => [for (var i = 6; i >= 0; i--) by[addDays(today, -i)] ?? 0];
}

/// A finished occurrence reduced to what the counters need.
class QuestDone {
  const QuestDone(this.day, this.kind, this.skill, this.minute, this.duration);
  final String day, kind, skill;
  final int minute, duration;
}
