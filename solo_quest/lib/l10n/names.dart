import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../core/dates.dart';
import '../domain/recurrence.dart';
import 'app_localizations.dart';

/// Localized names for keys that live in the database.
String prayerName(AppLocalizations l, String p) => switch (p) {
  'fajr' => l.fajr,
  'sunrise' => l.sunrise,
  'dhuhr' => l.dhuhr,
  'asr' => l.asr,
  'maghrib' => l.maghrib,
  _ => l.isha,
};

String skillName(AppLocalizations l, String s) => switch (s) {
  'strength' => l.strength,
  'intelligence' => l.intelligence,
  'focus' => l.focus,
  'discipline' => l.discipline,
  'creativity' => l.creativity,
  'vitality' => l.vitality,
  _ => l.social,
};

String skillShort(AppLocalizations l, String s) => switch (s) {
  'strength' => l.str,
  'intelligence' => l.int_,
  'focus' => l.foc,
  'discipline' => l.dis,
  'creativity' => l.cre,
  'vitality' => l.vit,
  _ => l.soc,
};

const skillIcon = {
  'strength': 'dumbbell',
  'intelligence': 'cap',
  'focus': 'timer',
  'discipline': 'quest',
  'creativity': 'flame',
  'vitality': 'drop',
  'social': 'shield',
};

String difficultyName(AppLocalizations l, String d) => switch (d) {
  'easy' => l.easy,
  'normal' => l.normal,
  'hard' => l.hard,
  'epic' => l.epic,
  _ => l.legend,
};

String themeName(AppLocalizations l, String id) => switch (id) {
  'night' => l.themeNight,
  'garden' => l.themeGarden,
  'summit' => l.themeSummit,
  'pastel' => l.themePastel,
  _ => l.themeCloud,
};

String placeName(AppLocalizations l, String scene) => switch (scene) {
  'night' => l.placeNight,
  'garden' => l.placeGarden,
  'summit' => l.placeSummit,
  'pastel' => l.placeParty,
  _ => l.placeSky,
};

String methodName(AppLocalizations l, String m) => switch (m) {
  'jordan' => l.methodJordan,
  'muslimWorldLeague' => l.methodMwl,
  'ummAlQura' => l.methodUmm,
  'egyptian' => l.methodEgypt,
  'karachi' => l.methodKarachi,
  'northAmerica' => l.methodIsna,
  'turkiye' => l.methodTurkiye,
  'moonsightingCommittee' => l.methodMoon,
  'kuwait' => l.methodKuwait,
  'qatar' => l.methodQatar,
  'dubai' => l.methodDubai,
  _ => l.methodSingapore,
};

String latitudeName(AppLocalizations l, String r) => switch (r) {
  'seventhOfTheNight' => l.latSeventh,
  'twilightAngle' => l.latAngle,
  _ => l.latMiddle,
};

String poseName(AppLocalizations l, String p) => switch (p) {
  'sleeping' => l.poseSleeping,
  'waking_up' => l.poseWaking,
  'happy' => l.poseHappy,
  'excited' => l.poseExcited,
  'studying' => l.poseStudying,
  'reading' => l.poseReading,
  'drinking_water' => l.poseDrinking,
  'running' => l.poseRunning,
  'exercising' => l.poseExercising,
  'eating' => l.poseEating,
  'relaxing' => l.poseRelaxing,
  'celebrating' => l.poseCelebrating,
  'thinking' => l.poseThinking,
  'encouraging' => l.poseEncouraging,
  'on_task_card' => l.poseOnCard,
  'peeking' => l.posePeeking,
  'holding_clock' => l.poseClock,
  'holding_bottle' => l.poseBottle,
  _ => l.poseChecklist,
};

String badgeName(AppLocalizations l, String b) => switch (b) {
  'streak9' => l.badgeStreak,
  'bookworm' => l.badgeBookworm,
  'iron_will' => l.badgeIron,
  'well_watered' => l.badgeWater,
  'deep_diver' => l.badgeDiver,
  'boss_slayer' => l.badgeBoss,
  _ => l.badgeRiser,
};

String rarityName(AppLocalizations l, String r) => switch (r) {
  'rare' => l.rare,
  'epic' => l.epic,
  'legendary' => l.legendary,
  _ => l.common,
};

String outfitName(AppLocalizations l, String o) => switch (o) {
  'training' => l.outfitTraining,
  'festive' => l.outfitFestive,
  'level20' => l.outfitSilver,
  'royal' => l.outfitRoyal,
  'shadow' => l.outfitShadow,
  'golden' => l.outfitGolden,
  _ => l.outfitEveryday,
};

String itemName(AppLocalizations l, String i) => switch (i) {
  'study_tome' => l.itemTome,
  'hourglass' => l.itemHourglass,
  'mana_flask' => l.itemFlask,
  'guild_cape' => l.itemCape,
  'iron_weights' => l.itemWeights,
  _ => l.itemFlame,
};

String nodeName(AppLocalizations l, String n) => switch (n) {
  'reader' => l.nodeReader,
  'scholar' => l.nodeScholar,
  'deep_work' => l.nodeDeepWork,
  'researcher' => l.nodeResearcher,
  'night_owl' => l.nodeNightOwl,
  'master' => l.nodeMaster,
  'mover' => l.nodeMover,
  'lifter' => l.nodeLifter,
  'hydrated' => l.nodeHydrated,
  'athlete' => l.nodeAthlete,
  'spring' => l.nodeSpring,
  'titan' => l.nodeTitan,
  'starter' => l.nodeStarter,
  'steady' => l.nodeSteady,
  'reflective' => l.nodeReflective,
  'devoted' => l.nodeDevoted,
  'storyteller' => l.nodeStoryteller,
  'sage' => l.nodeSage,
  'friendly' => l.nodeFriendly,
  'helper' => l.nodeHelper,
  'creator' => l.nodeCreator,
  'leader' => l.nodeLeader,
  'artist' => l.nodeArtist,
  _ => l.nodeLegend,
};

/// "5 of 7 days", in words for any goal counter.
String goalText(AppLocalizations l, String metric, int have, int need) {
  final n = have > need ? need : have;
  return switch (metric) {
    'level' => l.goalLevel(need),
    'streak' => l.goalStreak(n, need),
    'quests' => l.goalQuests(n, need),
    'bosses' => l.goalBosses(n, need),
    'mornings' => l.goalMornings(n, need),
    'workouts' => l.goalWorkouts(n, need),
    'waterDays' => l.goalWaterDays(n, need),
    'focus' => l.goalFocus(n, need),
    'pages' => l.goalPages(n, need),
    'journal' => l.goalJournal(n, need),
    _ => l.goalSkill(skillName(l, metric), n, need),
  };
}

/// Rank word plus the strongest skill: "Steady Scholar" at C, "Devoted" at B.
String titleFor(AppLocalizations l, String rank, String skill) {
  final who = switch (skill) {
    'strength' => l.whoStrength,
    'intelligence' => l.whoIntelligence,
    'focus' => l.whoFocus,
    'discipline' => l.whoDiscipline,
    'creativity' => l.whoCreativity,
    'vitality' => l.whoVitality,
    _ => l.whoSocial,
  };
  return switch (rank) {
    'E' => l.rankNew(who),
    'D' => l.rankCurious(who),
    'C' => l.rankSteady(who),
    'B' => l.rankDevoted(who),
    'A' => l.rankBright(who),
    'S' => l.rankMaster(who),
    'SS' => l.rankGrand(who),
    'SSS' => l.rankMythic(who),
    _ => l.rankLegendary(who),
  };
}

// --- dates ------------------------------------------------------------------

String _loc(BuildContext c) => Localizations.localeOf(c).languageCode;
DateTime _d(String day) {
  final d = dayDate(day);
  return DateTime(d.year, d.month, d.day);
}

/// "Monday, 28 December"
String longDay(BuildContext c, String day) => DateFormat('EEEE, d MMMM', _loc(c)).format(_d(day));
String plainDay(BuildContext c, String day) => DateFormat('EEEE d MMMM', _loc(c)).format(_d(day));
String fullDate(BuildContext c, String day) => DateFormat('d MMMM y', _loc(c)).format(_d(day));
String shortDay(BuildContext c, String day) => DateFormat('EEE d MMM', _loc(c)).format(_d(day));
String dayMonth(BuildContext c, String day) => DateFormat('d MMMM', _loc(c)).format(_d(day));
String monthYear(BuildContext c, String day) => DateFormat('MMMM y', _loc(c)).format(_d(day));
String weekdayName(BuildContext c, String day) => DateFormat('EEEE', _loc(c)).format(_d(day));
String weekdayShort(BuildContext c, String day) => DateFormat('EEE', _loc(c)).format(_d(day));
String weekdayLetter(BuildContext c, String day) => DateFormat('EEEEE', _loc(c)).format(_d(day));

String recurrenceText(BuildContext c, AppLocalizations l, Recurrence? r) {
  if (r == null) return l.never;
  if (r.freq == Freq.weekly && r.weekdays != 0) {
    if (r.weekdays == 0x1f && r.interval == 1) return l.weekdays;
    final names = [for (var i = 0; i < 7; i++) if (r.weekdays & (1 << i) != 0) weekdayShort(c, addDays('2024-01-01', i))].join(', ');
    return r.interval == 1 ? names : '$names · ${l.everyWeeks(r.interval)}';
  }
  return switch (r.freq) {
    Freq.daily => r.interval == 1 ? l.everyDay : l.everyDays(r.interval),
    Freq.weekly => r.interval == 1 ? l.everyWeek : l.everyWeeks(r.interval),
    Freq.monthly => r.interval == 1 ? l.everyMonth : l.everyMonths(r.interval),
  };
}

String reminderText(AppLocalizations l, int? m) => m == null
    ? l.off
    : m == 0
    ? l.atTime
    : m % 1440 == 0
    ? l.daysBefore(m ~/ 1440)
    : m % 60 == 0
    ? l.hoursBefore(m ~/ 60)
    : l.minBefore(m);

/// "1 h 33 min"
String spanText(AppLocalizations l, Duration d) {
  final m = (d.inSeconds / 60).ceil();
  return m < 60 ? l.spanMin(m) : l.spanHourMin(m ~/ 60, m % 60);
}

String clockSpan(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  final h = s ~/ 3600;
  return '${h > 0 ? '$h:' : ''}${h > 0 ? two(s ~/ 60 % 60) : two(s ~/ 60)}:${two(s % 60)}';
}

String litres(int ml) => (ml / 1000).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// Places are stored in English; the listed ones also have Arabic names.
String cityName(AppLocalizations l, String name) => l.localeName == 'ar' ? _citiesAr[name] ?? name : name;

const _citiesAr = {
  'Amman, Jordan': 'عمّان، الأردن',
  'Irbid, Jordan': 'إربد، الأردن',
  'Zarqa, Jordan': 'الزرقاء، الأردن',
  'Aqaba, Jordan': 'العقبة، الأردن',
  'Jerusalem': 'القدس',
  'Makkah, Saudi Arabia': 'مكة المكرمة، السعودية',
  'Madinah, Saudi Arabia': 'المدينة المنورة، السعودية',
  'Riyadh, Saudi Arabia': 'الرياض، السعودية',
  'Dubai, UAE': 'دبي، الإمارات',
  'Doha, Qatar': 'الدوحة، قطر',
  'Kuwait City, Kuwait': 'مدينة الكويت، الكويت',
  'Baghdad, Iraq': 'بغداد، العراق',
  'Damascus, Syria': 'دمشق، سوريا',
  'Beirut, Lebanon': 'بيروت، لبنان',
  'Cairo, Egypt': 'القاهرة، مصر',
  'Istanbul, Türkiye': 'إسطنبول، تركيا',
  'Casablanca, Morocco': 'الدار البيضاء، المغرب',
  'London, UK': 'لندن، المملكة المتحدة',
  'Paris, France': 'باريس، فرنسا',
  'Berlin, Germany': 'برلين، ألمانيا',
  'Oslo, Norway': 'أوسلو، النرويج',
  'New York, USA': 'نيويورك، الولايات المتحدة',
  'Toronto, Canada': 'تورنتو، كندا',
  'Chicago, USA': 'شيكاغو، الولايات المتحدة',
  'Los Angeles, USA': 'لوس أنجلوس، الولايات المتحدة',
  'Karachi, Pakistan': 'كراتشي، باكستان',
  'Jakarta, Indonesia': 'جاكرتا، إندونيسيا',
  'Kuala Lumpur, Malaysia': 'كوالالمبور، ماليزيا',
  'Singapore': 'سنغافورة',
  'Sydney, Australia': 'سيدني، أستراليا',
};
