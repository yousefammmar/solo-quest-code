// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String accuracy(int n) {
    return 'Accuracy about $n°.';
  }

  @override
  String get achievements => 'Achievements';

  @override
  String get add => 'Add';

  @override
  String get addAQuest => 'Add a quest';

  @override
  String get addBoss => 'Add a boss quest';

  @override
  String get addGlass => 'Add a glass';

  @override
  String get addHabit => 'Add habit';

  @override
  String addMl(int n) {
    return 'Add $n ml';
  }

  @override
  String get addOne => 'Add one';

  @override
  String get addQuest => 'Add quest';

  @override
  String get addQuestsToCalendar => 'Add quests to calendar';

  @override
  String get addSmallTask => 'Add a small task';

  @override
  String get addStep => 'Add step';

  @override
  String get addToCalendar => 'Add to Google Calendar';

  @override
  String get addWeekly => 'Add a weekly quest';

  @override
  String addWidget(String s) {
    return 'Add the $s widget';
  }

  @override
  String get addWorkout => 'Add workout';

  @override
  String get adhanNote =>
      'Notification sounds are short. Longer recordings play only while the app is open.';

  @override
  String get adhanOrSilent => 'Adhan or silent alert';

  @override
  String get adhanSound => 'Adhan sound';

  @override
  String get adjustByHand => 'Adjust times by hand';

  @override
  String get adjustNote =>
      'Move a prayer by a few minutes to match your mosque.';

  @override
  String get adjusted => 'Adjusted';

  @override
  String get alert => 'Alert';

  @override
  String get allChests => 'All chests open';

  @override
  String get allDay => 'All day';

  @override
  String get allQuiet => 'All quiet';

  @override
  String get allQuietBody => 'New reminders will show up here.';

  @override
  String get allowExact => 'Allow exact alarms';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String amountOf(String s, String u, String v) {
    return '$s of $u $v';
  }

  @override
  String get any => 'Any';

  @override
  String get anytime => 'Anytime';

  @override
  String get archive => 'Archive';

  @override
  String get archived => 'Archived';

  @override
  String get archivedToast => 'Quest archived';

  @override
  String get asr => 'Asr';

  @override
  String get asrTime => 'Asr time';

  @override
  String get atTime => 'At the time';

  @override
  String get atTimeYouSet => 'At the time you set';

  @override
  String get automatic => 'Automatic';

  @override
  String get back => 'Back';

  @override
  String get backToToday => 'Back to today';

  @override
  String get backUpNow => 'Back up now';

  @override
  String get backUpProgress => 'Back up quests and progress';

  @override
  String backedUpAt(String s) {
    return 'Backed up $s';
  }

  @override
  String get backedUpList => 'Quests, habits, training, water and progress';

  @override
  String get backedUpTitle => 'What is backed up';

  @override
  String get backgrounds => 'Backgrounds';

  @override
  String get backup => 'Backup';

  @override
  String get backupDone => 'Backup saved';

  @override
  String get backupFailed => 'The backup did not finish';

  @override
  String get backupFound => 'A backup already exists';

  @override
  String get backupFoundBody =>
      'Choose what to do with it. Nothing on this phone is removed.';

  @override
  String get backupNotConfigured =>
      'Google sign-in is not set up in this build. Everything works offline and stays on this phone.';

  @override
  String get badgeBookworm => 'Bookworm';

  @override
  String get badgeBoss => 'Boss slayer';

  @override
  String get badgeDiver => 'Deep diver';

  @override
  String get badgeIron => 'Iron will';

  @override
  String get badgeRiser => 'Early riser';

  @override
  String get badgeStreak => 'Nine day streak';

  @override
  String get badgeWater => 'Well watered';

  @override
  String get batterySaver => 'Battery saver';

  @override
  String get batterySaverSub => 'Scenery moves at 30 FPS';

  @override
  String get body => 'Body';

  @override
  String get boss => 'Boss';

  @override
  String get bossQuest => 'Boss quest';

  @override
  String get bossQuests => 'Boss quests';

  @override
  String breakN(int n) {
    return 'Break $n';
  }

  @override
  String get break_ => 'Break';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String get calendars => 'Calendars';

  @override
  String get calibrate =>
      'Move your phone in a figure eight to calibrate the compass.';

  @override
  String get canIRemind => 'Can I remind you?';

  @override
  String get canIRemindBody =>
      'I only tap you for prayer, quests and water. You can turn off each one later.';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelSession => 'Cancel session';

  @override
  String get cancelSessionBody => 'This session will not count.';

  @override
  String get cannotRemind => 'I cannot remind you';

  @override
  String get cannotRemindBody =>
      'Notifications are turned off for Solo Quest. Prayer and quest reminders will not arrive until you turn them on.';

  @override
  String get change => 'Change';

  @override
  String get changeAlert => 'Change alert';

  @override
  String get changeCompanion => 'Change companion';

  @override
  String get changeLater => 'You can change later';

  @override
  String get changedTwice => 'Changed in both places';

  @override
  String changesWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n changes waiting',
      one: '1 change waiting',
    );
    return '$_temp0';
  }

  @override
  String get channelFocus => 'Focus sessions';

  @override
  String get channelHabits => 'Habits';

  @override
  String get channelPrayer => 'Prayer times';

  @override
  String get channelQuests => 'Quests';

  @override
  String get channelReflection => 'End of day';

  @override
  String get channelTraining => 'Training';

  @override
  String get channelWater => 'Water';

  @override
  String get character => 'Character';

  @override
  String chestAt(int n) {
    return 'Chest at LV $n';
  }

  @override
  String get chooseCompanion => 'Choose your companion';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get chooseRecording => 'Choose a recording';

  @override
  String get chosenByHand => 'Chosen by hand';

  @override
  String get chosenDays => 'Chosen days';

  @override
  String get cityByHand => 'Choose city by hand';

  @override
  String get cityName => 'City';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearAllBody =>
      'This empties the list. Upcoming reminders stay scheduled.';

  @override
  String get cloudDeleteFailed =>
      'The online backup could not be deleted. Nothing was removed. Please try again online.';

  @override
  String get collection => 'Collection';

  @override
  String get coloursFollow => 'Colours and scenery follow';

  @override
  String get common => 'Common';

  @override
  String companionLabel(String s, String u) {
    return '$s, $u';
  }

  @override
  String completeNamed(String s) {
    return 'Complete $s';
  }

  @override
  String get completeQuest => 'Complete quest';

  @override
  String get conflictBody =>
      'This quest changed here and in Google Calendar. Which one should stay?';

  @override
  String get connectGoogle => 'Connect Google';

  @override
  String get connectGoogleCalendar => 'Connect Google Calendar';

  @override
  String get connectLater => 'Connect Google Calendar later';

  @override
  String get connected => 'Connected';

  @override
  String get connectionAndSync => 'Connection and sync';

  @override
  String get continueGoogle => 'Continue with Google';

  @override
  String get continueWithout => 'Continue without reminders';

  @override
  String get continue_ => 'Continue';

  @override
  String countOf(int n, int m) {
    return '$n of $m';
  }

  @override
  String get cre => 'CRE';

  @override
  String get createProfile => 'Create your profile';

  @override
  String get creativity => 'Creativity';

  @override
  String get credits =>
      'Solo Quest is a personal planner. Companion characters belong to their owners, who are not connected to this app.';

  @override
  String get custom => 'Custom';

  @override
  String get daily => 'Daily';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get dailyQuest => 'Daily quest';

  @override
  String get dailyQuests => 'Daily quests';

  @override
  String get dailySummary => 'Daily summary';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get date => 'Date';

  @override
  String get day => 'Day';

  @override
  String get dayStreak => 'Day streak';

  @override
  String get days => 'Days';

  @override
  String daysBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
      zero: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String get deadline => 'Deadline';

  @override
  String deadlineOn(String s) {
    return 'Deadline $s';
  }

  @override
  String get defeated => 'Defeated';

  @override
  String degFromNorth(int n) {
    return '$n° from north';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deleteAllBody =>
      'This removes every quest, log, journal entry and setting from this phone. It cannot be undone.';

  @override
  String get deleteCloudToo => 'Your online backup is deleted too.';

  @override
  String get deleteEverything => 'Delete account and data';

  @override
  String get deleteHabitBody =>
      'Its history is deleted too. XP you earned stays.';

  @override
  String get deleteHabitTitle => 'Delete this habit?';

  @override
  String get deleteQuestBody => 'This cannot be undone. XP you earned stays.';

  @override
  String get deleteQuestTitle => 'Delete this quest?';

  @override
  String get deleteSeriesBody =>
      'Every repeat is deleted. XP you earned stays.';

  @override
  String get deleteWord => 'delete';

  @override
  String get deleteWorkoutTitle => 'Delete this workout?';

  @override
  String get deliveryNote =>
      'Your phone decides the exact delivery. Battery settings can delay alerts.';

  @override
  String get description => 'Description';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get dis => 'DIS';

  @override
  String get discipline => 'Discipline';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get disconnectBody =>
      'Imported events leave this phone. Your quests stay, and events already in Google Calendar are not deleted.';

  @override
  String get disconnectTitle => 'Disconnect Google Calendar?';

  @override
  String get done => 'Done';

  @override
  String doneAt(String s) {
    return 'Done at $s';
  }

  @override
  String get doneQuests => 'Finished quests';

  @override
  String doneToGo(int n, int m) {
    return '$n done, $m to go';
  }

  @override
  String get dragHint => 'Hold and drag a task here to move it';

  @override
  String dueOn(String s) {
    return 'Due $s';
  }

  @override
  String get duration => 'Duration';

  @override
  String get eachPrayer => 'Each prayer has its own setting';

  @override
  String earlier(String s) {
    return '$s one minute earlier';
  }

  @override
  String get earlierEntries => 'Earlier';

  @override
  String earnedOf(int n, int m) {
    return '$n of $m earned';
  }

  @override
  String earnedOn(String s) {
    return 'Earned on $s';
  }

  @override
  String get easy => 'Easy';

  @override
  String get edit => 'Edit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get editOrDelete => 'Edit or delete';

  @override
  String get editQuest => 'Edit quest';

  @override
  String get editWhich => 'Change which days?';

  @override
  String get editWhichNote => 'This quest repeats.';

  @override
  String get editWorkout => 'Edit workout';

  @override
  String get effortAdded => 'Your effort added up.';

  @override
  String get endOfDay => 'End of day';

  @override
  String get endOfTheDay => 'End of the day';

  @override
  String get enterCoordinates => 'Enter coordinates';

  @override
  String get enterCoordinatesSub => 'For places that are not listed';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get epic => 'Epic';

  @override
  String eventReadOnly(String s) {
    return 'From $s. Change it in Google Calendar.';
  }

  @override
  String get events => 'Events';

  @override
  String get everyDay => 'Every day';

  @override
  String everyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get everyFewDays => 'Every few days';

  @override
  String everyMinutes(String s) {
    return 'Every $s';
  }

  @override
  String get everyMonth => 'Every month';

  @override
  String everyMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String get everyWeek => 'Every week';

  @override
  String everyWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Every $n weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String get exercise => 'Exercise';

  @override
  String get exitFull => 'Exit full screen';

  @override
  String get exportAction => 'Create file';

  @override
  String get exportBody =>
      'The file includes your journal and prayer log. Share it only with people you trust.';

  @override
  String get exportData => 'Export my data';

  @override
  String get exportFirst => 'Export my data first';

  @override
  String get exportOffHint =>
      'Turn on calendar export in Google Calendar settings first.';

  @override
  String get facingQibla => 'You are facing the Qibla';

  @override
  String get fajr => 'Fajr';

  @override
  String get filter => 'Filter';

  @override
  String get find => 'Find';

  @override
  String get finish => 'Finish';

  @override
  String get finishSetup => 'Finish setup';

  @override
  String get finished => 'Finished';

  @override
  String finishedOf(int n, int m) {
    return 'You finished $n of $m quests.';
  }

  @override
  String get fitness => 'Fitness';

  @override
  String get foc => 'FOC';

  @override
  String get focus => 'Focus';

  @override
  String get focusMinutes => 'Focus minutes';

  @override
  String focusN(int n) {
    return 'Focus $n';
  }

  @override
  String focusXp(int n) {
    return '+$n focus XP';
  }

  @override
  String get followPhone => 'Follow phone appearance';

  @override
  String get followTime => 'Follow time of day';

  @override
  String get followTimeSub => 'Scenery light changes from morning to night';

  @override
  String get followsPhone => 'Follows phone';

  @override
  String get forInformation => 'For information';

  @override
  String get foundAuto => 'Found automatically';

  @override
  String get fourDesigns => 'Four designs';

  @override
  String get fourThings => 'Four things to know';

  @override
  String get freeDay => 'A free day';

  @override
  String get from => 'From';

  @override
  String fromTo(String s, String u) {
    return '$s to $u';
  }

  @override
  String get fullScreen => 'Full screen';

  @override
  String get getStarted => 'Get started';

  @override
  String get glass => 'Glass size';

  @override
  String glassSize(int n) {
    return 'One glass is $n ml';
  }

  @override
  String goalBosses(int n, int m) {
    return '$n of $m boss quests';
  }

  @override
  String goalFocus(int n, int m) {
    return '$n of $m focus sessions';
  }

  @override
  String goalJournal(int n, int m) {
    return '$n of $m journal days';
  }

  @override
  String goalLevel(int n) {
    return 'Level $n';
  }

  @override
  String goalMornings(int n, int m) {
    return '$n of $m early mornings';
  }

  @override
  String goalPages(int n, int m) {
    return '$n of $m pages';
  }

  @override
  String goalQuests(int n, int m) {
    return '$n of $m quests';
  }

  @override
  String goalSkill(String s, int n, int m) {
    return '$s $n of $m';
  }

  @override
  String goalStreak(int n, int m) {
    return '$n of $m days in a row';
  }

  @override
  String goalWaterDays(int n, int m) {
    return '$n of $m full water days';
  }

  @override
  String goalWorkouts(int n, int m) {
    return '$n of $m workouts';
  }

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodDay => 'A good day';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodNight => 'Good night';

  @override
  String get googleCalendar => 'Google Calendar';

  @override
  String get googleNotConfigured =>
      'Google Calendar is not set up in this build.';

  @override
  String greetName(String s, String u) {
    return '$s, $u!';
  }

  @override
  String get growFirst => 'What do you want to grow first?';

  @override
  String get habitReminderBody => 'A small step counts.';

  @override
  String get habits => 'Habits';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get haptics => 'Haptics';

  @override
  String get hard => 'Hard';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get health => 'Health';

  @override
  String get hero => 'Hero';

  @override
  String get high => 'High';

  @override
  String get highLatitude => 'High latitude rule';

  @override
  String get highLatitudeNote => 'Used where twilight lasts all night.';

  @override
  String get hijriAdjust => 'Hijri date adjustment';

  @override
  String get history => 'History';

  @override
  String get historyStays => 'Your history stays.';

  @override
  String get holdFlat => 'Hold your phone flat and away from metal.';

  @override
  String get holdToAdd => 'Hold your home screen to add one.';

  @override
  String get homeWidgets => 'Home screen widgets';

  @override
  String hoursBefore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours before',
      one: '1 hour before',
    );
    return '$_temp0';
  }

  @override
  String get how1 => 'Write your quests';

  @override
  String get how1Sub => 'Tasks, lectures, training and habits';

  @override
  String get how2 => 'Keep prayer first';

  @override
  String get how2Sub => 'Times for your city, with quiet reminders';

  @override
  String get how3 => 'Look after yourself';

  @override
  String get how3Sub => 'Water, training, rest and focus';

  @override
  String get how4 => 'Watch yourself grow';

  @override
  String get how4Sub => 'Finished work earns XP and levels';

  @override
  String get howItWorks => 'How it works';

  @override
  String get howOften => 'How often';

  @override
  String get howWasToday => 'How was today?';

  @override
  String get ideaMeditation => 'Meditation';

  @override
  String get ideaProgramming => 'Programming';

  @override
  String get ideaReading => 'Reading';

  @override
  String get ideaSleep => 'Sleep early';

  @override
  String get ideaStudying => 'Studying';

  @override
  String get ideaWalking => 'Walking';

  @override
  String get ideas => 'Tap to add';

  @override
  String inSpan(String s) {
    return 'in $s';
  }

  @override
  String get inexactBody =>
      'Your phone may deliver prayer alerts a few minutes late until you allow exact alarms.';

  @override
  String get inexactTitle => 'Exact alarms are off';

  @override
  String get int_ => 'INT';

  @override
  String get intelligence => 'Intelligence';

  @override
  String get intelligenceTree => 'Intelligence skill tree';

  @override
  String get inventory => 'Inventory';

  @override
  String get inventorySub => 'Items, outfits and places';

  @override
  String get isha => 'Isha';

  @override
  String get itemCape => 'Guild cape';

  @override
  String get itemFlame => 'Streak flame';

  @override
  String get itemFlask => 'Flask';

  @override
  String get itemHourglass => 'Hourglass';

  @override
  String get itemTome => 'Study tome';

  @override
  String get itemWeights => 'Iron weights';

  @override
  String get items => 'Items';

  @override
  String itemsEquipped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items equipped',
      one: '1 item equipped',
      zero: 'Nothing equipped',
    );
    return '$_temp0';
  }

  @override
  String get journal => 'Journal';

  @override
  String get keepMine => 'Keep mine';

  @override
  String get keepSafe => 'Keep your progress safe';

  @override
  String get keepSafeBody =>
      'Sign in once and your quests, levels and stickers follow you to a new phone.';

  @override
  String get keepTitle => 'Keep my old title';

  @override
  String get language => 'Language';

  @override
  String get last7 => 'Last 7 days';

  @override
  String get latAngle => 'Twilight angle';

  @override
  String get latMiddle => 'Middle of the night';

  @override
  String get latSeventh => 'Seventh of the night';

  @override
  String later(String s) {
    return '$s one minute later';
  }

  @override
  String get latitude => 'Latitude';

  @override
  String get legend => 'Legend';

  @override
  String get legendary => 'Legendary';

  @override
  String get less => 'Less';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String levelReached(int n) {
    return 'Level $n!';
  }

  @override
  String levelSummary(int n, int m, int k, int j) {
    return 'Level $n, $m of $k XP, $j day streak';
  }

  @override
  String get licenses => 'Licenses';

  @override
  String get litreUnit => 'L';

  @override
  String get loadingDay => 'Loading your day';

  @override
  String get location => 'Location';

  @override
  String get locationBlocked =>
      'Location is blocked. You can allow it in phone settings or choose a city.';

  @override
  String get locationDenied =>
      'Location was not allowed. Choose your city instead.';

  @override
  String get locationFailed =>
      'I could not find you. Choose your city instead.';

  @override
  String get locationOff => 'Location is turned off on this phone.';

  @override
  String get locationPrivacy => 'Your location stays on this phone.';

  @override
  String get locationSetup => 'Location and prayer';

  @override
  String get locationWhy => 'Needed for prayer times and Qibla';

  @override
  String get locked => 'Locked';

  @override
  String logPrayer(String s) {
    return '$s prayed';
  }

  @override
  String get logRest => 'Log a rest day';

  @override
  String get longBreak => 'Long break';

  @override
  String longN(int n) {
    return 'Long $n';
  }

  @override
  String get longitude => 'Longitude';

  @override
  String get low => 'Low';

  @override
  String lv(int n) {
    return 'LV $n';
  }

  @override
  String get maghrib => 'Maghrib';

  @override
  String get mainQuest => 'Main quest';

  @override
  String get makeQuest => 'Add it as tomorrow\'s quest';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get markDone => 'Done';

  @override
  String get matchesTheme => 'Matches theme';

  @override
  String get mealBreak => 'Meal break';

  @override
  String get medium => 'Medium';

  @override
  String get mergeBackup => 'Bring it into this phone';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodEgypt => 'Egyptian Survey Authority';

  @override
  String get methodIsna => 'North America (ISNA)';

  @override
  String get methodJordan => 'Jordan';

  @override
  String get methodJordanSub => '18° and 18°, Maghrib +5 min';

  @override
  String get methodKarachi => 'Karachi';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodMoon => 'Moonsighting Committee';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodNote =>
      'These are calculated times. Compare them with your mosque and adjust by hand if needed.';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodSingapore => 'Singapore';

  @override
  String get methodTurkiye => 'Türkiye';

  @override
  String get methodUmm => 'Umm al-Qura';

  @override
  String minBefore(int n) {
    return '$n min before';
  }

  @override
  String minEarly(int n) {
    return '$n min early';
  }

  @override
  String get mind => 'Mind';

  @override
  String get minutes => 'minutes';

  @override
  String minutesN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String minutesOf(int n, int m) {
    return '$n of $m min';
  }

  @override
  String get minutesThisWeek => 'Minutes this week';

  @override
  String minutesToday(int n, int m) {
    return '$n of $m minutes today';
  }

  @override
  String get ml => 'ml';

  @override
  String get month => 'Month';

  @override
  String get moodGreat => 'Great';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodRough => 'Rough';

  @override
  String get moodTired => 'Tired';

  @override
  String moodsN(int n) {
    return '$n moods';
  }

  @override
  String get more => 'More';

  @override
  String get moreCompanions => 'More companions';

  @override
  String get moreForToday => 'More for today';

  @override
  String get moreMethods => 'More methods';

  @override
  String get motion => 'Scenery motion';

  @override
  String get motionBalanced => 'Balanced · 40 FPS';

  @override
  String get motionReduced => 'Reduced';

  @override
  String get motionSaver => 'Battery saver · 30 FPS';

  @override
  String get move => 'Move';

  @override
  String get moveDown => 'Move down';

  @override
  String get moveUp => 'Move up';

  @override
  String get movedLater => 'Moved to later';

  @override
  String movedTo(String s) {
    return 'Moved to $s';
  }

  @override
  String get myCharacter => 'My character';

  @override
  String get myLocation => 'My location';

  @override
  String get myProgress => 'My progress';

  @override
  String get noChange => 'No change';

  @override
  String nDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String nItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
      zero: 'nothing planned',
    );
    return '$_temp0';
  }

  @override
  String nNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new',
      zero: 'Nothing new',
    );
    return '$_temp0';
  }

  @override
  String get name => 'Name';

  @override
  String get nameHint => 'What should I call you?';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navHero => 'Hero';

  @override
  String get navHome => 'Home';

  @override
  String get navPrayer => 'Prayer';

  @override
  String get navQuests => 'Quests';

  @override
  String get needName => 'Please add a name.';

  @override
  String get never => 'Never';

  @override
  String get newDay => 'New day';

  @override
  String get newQuest => 'New quest';

  @override
  String get newRewards => 'New rewards';

  @override
  String newTitle(String s) {
    return 'New title: $s';
  }

  @override
  String get newUnlock => 'Something new is yours';

  @override
  String get next => 'Next';

  @override
  String nextNode(String s) {
    return 'Next: $s';
  }

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String get nextUp => 'Next up';

  @override
  String get nextWeek => 'Next week';

  @override
  String get nice => 'Nice!';

  @override
  String get noBoss => 'No boss quest yet';

  @override
  String get noCompass => 'No compass found';

  @override
  String noCompassHelp(int n) {
    return 'The Qibla is $n° clockwise from true north.';
  }

  @override
  String get noMatch => 'Nothing matches';

  @override
  String get noPenalty => 'No penalty';

  @override
  String get noQuestsYet => 'No quests yet';

  @override
  String get noStickers => 'Your first sticker is one quest away.';

  @override
  String get noTime => 'No time';

  @override
  String get noTimeYet =>
      'Finish a focus session, a workout or a quest to see this.';

  @override
  String get noTraining =>
      'Nothing planned. Start a workout or add one to your week.';

  @override
  String get noWaterYet => 'No water logged yet today.';

  @override
  String get noWeekly => 'No weekly quests yet';

  @override
  String get nodeArtist => 'Artist';

  @override
  String get nodeAthlete => 'Athlete';

  @override
  String get nodeCreator => 'Creator';

  @override
  String get nodeDeepWork => 'Deep work';

  @override
  String get nodeDevoted => 'Devoted';

  @override
  String get nodeFriendly => 'Friendly';

  @override
  String get nodeHelper => 'Helper';

  @override
  String get nodeHydrated => 'Hydrated';

  @override
  String get nodeLeader => 'Leader';

  @override
  String get nodeLegend => 'Legend';

  @override
  String get nodeLifter => 'Lifter';

  @override
  String get nodeMaster => 'Master';

  @override
  String get nodeMover => 'Mover';

  @override
  String get nodeNightOwl => 'Night owl';

  @override
  String get nodeReader => 'Reader';

  @override
  String get nodeReflective => 'Reflective';

  @override
  String get nodeResearcher => 'Researcher';

  @override
  String get nodeSage => 'Sage';

  @override
  String get nodeScholar => 'Scholar';

  @override
  String get nodeSpring => 'Spring';

  @override
  String get nodeStarter => 'Starter';

  @override
  String get nodeSteady => 'Steady';

  @override
  String get nodeStoryteller => 'Storyteller';

  @override
  String get nodeTitan => 'Titan';

  @override
  String get none => 'None';

  @override
  String get noneDone => 'Finished quests will rest here';

  @override
  String get noneToday => 'Nothing for today';

  @override
  String get normal => 'Normal';

  @override
  String get notBackedUp => 'Only on this phone';

  @override
  String get notConnected => 'Not connected';

  @override
  String get notNow => 'Not now';

  @override
  String get notSet => 'Not set';

  @override
  String get notSyncedYet => 'Not synced yet';

  @override
  String get notToday => 'Other days';

  @override
  String get nothingEquipped =>
      'Unlock items in the skill tree, then equip them.';

  @override
  String get nothingPlanned => 'Nothing was planned today.';

  @override
  String get nothingScheduled => 'No prayer alerts are scheduled.';

  @override
  String get nothingWaiting => 'Nothing is waiting';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsNew => 'Notifications, new';

  @override
  String numberRange(int n, int m) {
    return 'Enter a number from $n to $m';
  }

  @override
  String ofGoal(String s, String u) {
    return 'of $s $u';
  }

  @override
  String get off => 'Off';

  @override
  String get offline => 'Offline';

  @override
  String get onPhoneOnly => 'On this phone only';

  @override
  String get onThisPhone => 'On this phone';

  @override
  String get onTime => 'On time';

  @override
  String get onlyThisDay => 'Only this day';

  @override
  String get open => 'Open';

  @override
  String get openChest => 'Open chest';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get optional => 'Optional';

  @override
  String get outfitEveryday => 'Everyday';

  @override
  String get outfitFestive => 'Festive';

  @override
  String get outfitGolden => 'Golden';

  @override
  String get outfitNote =>
      'Outfits add a glow behind your companion. The character stays the same.';

  @override
  String outfitReward(String s) {
    return '$s outfit';
  }

  @override
  String get outfitRoyal => 'Royal';

  @override
  String get outfitShadow => 'Shadow';

  @override
  String get outfitSilver => 'Level 20';

  @override
  String get outfitTraining => 'Training';

  @override
  String get outfits => 'Outfits';

  @override
  String get overdue => 'Still open';

  @override
  String get ownCalendarOnly => 'Only to a separate Solo Quest calendar';

  @override
  String get ownRecording => 'My recording';

  @override
  String get owned => 'Owned';

  @override
  String pagesRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pages read',
      one: '1 page read',
    );
    return '$_temp0';
  }

  @override
  String get pause => 'Pause';

  @override
  String get personal => 'Personal';

  @override
  String get phoneLanguage => 'Phone language';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get pickDateTime => 'Pick a date and time';

  @override
  String get pickTime => 'Pick a time';

  @override
  String placeAuto(String s) {
    return '$s · automatic';
  }

  @override
  String get placeGarden => 'Garden';

  @override
  String get placeNight => 'Night';

  @override
  String get placeParty => 'Party';

  @override
  String get placeSky => 'Sky';

  @override
  String get placeSummit => 'Summit';

  @override
  String get places => 'Places';

  @override
  String get playRecording => 'Play recording';

  @override
  String get poseBottle => 'Holding a bottle';

  @override
  String get poseCelebrating => 'Celebrating';

  @override
  String get poseChecklist => 'Holding a checklist';

  @override
  String get poseClock => 'Holding a clock';

  @override
  String get poseDrinking => 'Drinking water';

  @override
  String get poseEating => 'Eating';

  @override
  String get poseEncouraging => 'Encouraging';

  @override
  String get poseExcited => 'Excited';

  @override
  String get poseExercising => 'Exercising';

  @override
  String get poseHappy => 'Happy';

  @override
  String get poseOnCard => 'On a task card';

  @override
  String get posePeeking => 'Peeking';

  @override
  String get poseReading => 'Reading';

  @override
  String get poseRelaxing => 'Relaxing';

  @override
  String get poseRunning => 'Running';

  @override
  String get poseSleeping => 'Sleeping';

  @override
  String get poseStudying => 'Studying';

  @override
  String get poseThinking => 'Thinking';

  @override
  String get poseWaking => 'Waking up';

  @override
  String get prayer => 'Prayer';

  @override
  String get prayerAndLocation => 'Prayer and location';

  @override
  String get prayerNeedsPlace => 'Choose your city to see prayer times.';

  @override
  String get prayerReminders => 'Prayer reminders';

  @override
  String prayerSoon(String s, int n) {
    return '$s in $n minutes';
  }

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get previous => 'Previous';

  @override
  String get priority => 'Priority';

  @override
  String get privateLog => 'Private prayer log';

  @override
  String get privateLogSub => 'Only you can see it. No points.';

  @override
  String get privatePreviews => 'Private previews';

  @override
  String get privatePreviewsSub => 'Hide details on the lock screen';

  @override
  String get privateToYou => 'Private to you';

  @override
  String get profile => 'Profile';

  @override
  String get profileAndCompanion => 'Profile and companion';

  @override
  String progressSaved(int n, int m) {
    return 'Saved, $n of $m';
  }

  @override
  String get progressStays => 'Your progress stays the same';

  @override
  String get qibla => 'Qibla';

  @override
  String qiblaBearing(int n) {
    return 'Qibla is at $n° from north';
  }

  @override
  String get quest => 'Quest';

  @override
  String questAt(String s, String u) {
    return '$s at $u';
  }

  @override
  String get questDetails => 'Quest details';

  @override
  String questDoneXp(int n) {
    return 'Quest done, +$n XP';
  }

  @override
  String get questGone => 'This quest is gone';

  @override
  String get questGoneBody => 'It was deleted or moved.';

  @override
  String get questReminderBody => 'Your quest is waiting.';

  @override
  String get quickAdd => 'Quick add task';

  @override
  String get quietDay => 'A quiet day';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietNote => 'Everything except prayer stays silent';

  @override
  String range(String s, String u) {
    return '$s to $u';
  }

  @override
  String rankBright(String s) {
    return 'Bright $s';
  }

  @override
  String rankCurious(String s) {
    return 'Curious $s';
  }

  @override
  String rankDevoted(String s) {
    return 'Devoted $s';
  }

  @override
  String rankGrand(String s) {
    return 'Grand $s';
  }

  @override
  String rankLegendary(String s) {
    return 'Legendary $s';
  }

  @override
  String rankMaster(String s) {
    return 'Master $s';
  }

  @override
  String rankMythic(String s) {
    return 'Mythic $s';
  }

  @override
  String rankN(String s) {
    return 'Rank $s';
  }

  @override
  String rankNew(String s) {
    return 'New $s';
  }

  @override
  String rankShort(String s) {
    return '$s Rank';
  }

  @override
  String rankSteady(String s) {
    return 'Steady $s';
  }

  @override
  String get rare => 'Rare';

  @override
  String reactWith(String s) {
    return 'React with $s';
  }

  @override
  String get readEvents => 'Read events';

  @override
  String get reading => 'Reading';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reflectionReminderBody => 'Two minutes to close the day.';

  @override
  String get reflectionTitle => 'How was today?';

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderBeforePrayer => 'Reminder before prayer';

  @override
  String get reminderNeedsTime => 'Reminders need a time.';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersOff => 'Reminders are off';

  @override
  String get remindersOffBanner =>
      'Notifications are off, so reminders will not arrive. Tap to fix.';

  @override
  String removeNamed(String s) {
    return 'Remove $s';
  }

  @override
  String removeStep(int n) {
    return 'Remove step $n';
  }

  @override
  String get removed => 'Removed';

  @override
  String get renewBody => 'Open the app so the next days can be scheduled.';

  @override
  String get renewTitle => 'Prayer alerts need a refresh';

  @override
  String get reorder => 'Reorder';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatsShort => 'repeats';

  @override
  String get replaceBackup => 'Replace it with this phone';

  @override
  String get replaceSession => 'Start a new session?';

  @override
  String get replaceSessionBody => 'The running session will be cancelled.';

  @override
  String get rest => 'Rest';

  @override
  String get restCounts => 'Rest keeps your streak';

  @override
  String get restDay => 'Rest day';

  @override
  String get restLogged => 'Rest day logged. Your streak is safe.';

  @override
  String get restore => 'Bring in the backup';

  @override
  String get restored => 'Backup brought in';

  @override
  String get resume => 'Resume';

  @override
  String get room => 'Room';

  @override
  String get save => 'Save';

  @override
  String get saveEntry => 'Save entry';

  @override
  String get saveFailed => 'That did not save. Please try again.';

  @override
  String get saveQuest => 'Save quest';

  @override
  String get savedNoReminder => 'Saved. The reminder time has already passed.';

  @override
  String get savedOnPhone =>
      'Your work is saved on this phone. Please try again.';

  @override
  String get sayDone => 'Nice work. That one is done.';

  @override
  String get sayEmpty => 'What shall we plan today?';

  @override
  String get sayFocus => 'Deep breath. We are focusing.';

  @override
  String get sayMeal => 'Enjoy your meal. You earned it.';

  @override
  String get sayMilestone => 'All done. What a day!';

  @override
  String get sayMorning => 'Ready for today\'s adventure?';

  @override
  String get sayMove => 'Moving feels good.';

  @override
  String get sayNight => 'Time to rest. See you tomorrow.';

  @override
  String get sayPending => 'Small steps. Pick one quest.';

  @override
  String get sayPlan => 'Here is the plan for today.';

  @override
  String get sayReading => 'One more page?';

  @override
  String get saySoon => 'Something starts soon.';

  @override
  String get sayThemeCloud => 'Let\'s make today count.';

  @override
  String get sayThemeGarden => 'Slow and steady today.';

  @override
  String get sayThemeNight => 'A calm evening for small quests.';

  @override
  String get sayThemePastel => 'Something good is coming.';

  @override
  String get sayThemeSummit => 'One more step up.';

  @override
  String get sayThirsty => 'A glass of water would help.';

  @override
  String get sayUnlock => 'Something new is yours!';

  @override
  String get sayWater => 'Refreshing. Keep going.';

  @override
  String get scenery => 'Scenery';

  @override
  String get scenerySub => 'Pick a place without changing colours';

  @override
  String get schedule => 'Schedule';

  @override
  String scheduledThrough(String s) {
    return 'Scheduled through $s';
  }

  @override
  String get search => 'Search';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get seeAll => 'See all';

  @override
  String get seeLectures => 'See lectures and meetings next to your quests.';

  @override
  String get selected => 'Selected';

  @override
  String get sessionDoneBody => 'Take a short break.';

  @override
  String get sessionDoneTitle => 'Session finished';

  @override
  String sessionOf(int n, int m) {
    return 'Session $n of $m';
  }

  @override
  String sessionsToday(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessions',
      one: '1 session',
    );
    return 'Today: $_temp0 · $m minutes';
  }

  @override
  String get setLocation => 'Set location';

  @override
  String get setLocationHint => 'Prayer times need your city';

  @override
  String get settings => 'Settings';

  @override
  String get shortBreak => 'Short break';

  @override
  String shortMin(int n) {
    return '$n min';
  }

  @override
  String get showPrayerMarkers => 'Show prayer markers';

  @override
  String get signInAgain => 'Please sign in again.';

  @override
  String get silent => 'Silent';

  @override
  String get skill => 'Skill';

  @override
  String skillGrew(String s) {
    return '$s grew';
  }

  @override
  String get skillTree => 'Skill tree';

  @override
  String get skills => 'Skills';

  @override
  String get skillsGrew => 'Your skills grew';

  @override
  String get skip => 'Skip';

  @override
  String get skipOnce => 'Skip this day';

  @override
  String get skipTonight => 'Skip tonight';

  @override
  String get sleepNote => 'Your companion wakes and sleeps with you.';

  @override
  String get sleepTime => 'Sleep time';

  @override
  String get smallAndSteady => 'Small and steady';

  @override
  String get smallSteps => 'Small steps add up';

  @override
  String get snooze => 'Snooze 10 min';

  @override
  String get soc => 'SOC';

  @override
  String get social => 'Social';

  @override
  String get socialTree => 'Social';

  @override
  String get softChime => 'Soft chime';

  @override
  String get somethingWrong => 'Something went wrong';

  @override
  String get sound => 'Sound';

  @override
  String get soundNight => 'Night air';

  @override
  String get soundNote => 'Sounds play while the app is open.';

  @override
  String get soundRain => 'Soft rain';

  @override
  String spanHourMin(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$n h $m min',
      zero: '$n h',
    );
    return '$_temp0';
  }

  @override
  String spanMin(int n) {
    return '$n min';
  }

  @override
  String get spirit => 'Spirit';

  @override
  String get standard => 'Standard';

  @override
  String get standardAlert => 'Phone alert sound';

  @override
  String get start => 'Start';

  @override
  String get startFailed =>
      'Solo Quest could not open its data. Nothing was deleted.';

  @override
  String get startFocus => 'Start focus';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get statistics => 'Statistics';

  @override
  String get staysList =>
      'Settings, journal, prayer log and imported calendar events';

  @override
  String get staysTitle => 'What stays on this phone';

  @override
  String get step => 'Step';

  @override
  String stepN(int n) {
    return 'Step $n';
  }

  @override
  String stepOf(int n, int m) {
    return 'Step $n of $m';
  }

  @override
  String stepsDone(int n, int m) {
    return '$n of $m steps done';
  }

  @override
  String stepsOf(int n, int m) {
    return '$n of $m steps';
  }

  @override
  String get stickerReactions => 'Sticker reactions';

  @override
  String stickerReward(String s) {
    return '$s sticker';
  }

  @override
  String stickersUnlocked(int n, int m) {
    return '$n of $m unlocked by your own progress';
  }

  @override
  String get stillOpen => 'Still open';

  @override
  String get stillTime => 'Still time for this';

  @override
  String get str => 'STR';

  @override
  String get streak => 'Streak';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n day streak',
      one: '1 day streak',
    );
    return '$_temp0';
  }

  @override
  String get strength => 'Strength';

  @override
  String get stretch => 'Stretch';

  @override
  String get study => 'Study';

  @override
  String get subtasks => 'Subtasks';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get sync => 'Sync';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncProblem => 'Sync needs attention';

  @override
  String syncedAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Synced $n minutes ago',
      one: 'Synced 1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String syncedAt(String s) {
    return 'Last synced at $s';
  }

  @override
  String get syncedNow => 'Synced just now';

  @override
  String get syncing => 'Syncing';

  @override
  String get tagline => 'Level up your life, one quest at a time.';

  @override
  String get tapToMove => 'Tap to move it';

  @override
  String get target => 'Target';

  @override
  String get taskName => 'Task name';

  @override
  String get taskNameHint => 'What do you want to do?';

  @override
  String get testBody => 'This is how a reminder looks.';

  @override
  String get testFailed =>
      'The test could not be sent. Check notification permission.';

  @override
  String get testReminder => 'Send a test reminder';

  @override
  String get testSent => 'Test sent';

  @override
  String get testTitle => 'Test reminder';

  @override
  String get theme => 'Theme';

  @override
  String get themeCloud => 'Cloud Quest';

  @override
  String get themeGarden => 'Quiet Garden';

  @override
  String get themeNight => 'Violet Night';

  @override
  String get themePastel => 'Pastel Party';

  @override
  String get themeSummit => 'Summit Hero';

  @override
  String get thisAndFuture => 'This day and later';

  @override
  String get thisWeek => 'This week';

  @override
  String get time => 'Time';

  @override
  String timeLeft(String s) {
    return '$s left';
  }

  @override
  String get timesNeeded => 'Times needed';

  @override
  String get title => 'Title';

  @override
  String titleIs(String s) {
    return 'Title: $s';
  }

  @override
  String get toImprove => 'What could go better';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tomorrowReady => 'Tomorrow\'s first quest is ready';

  @override
  String get topThree => 'Top three';

  @override
  String get topThreeEmpty =>
      'Your three most important quests will show here.';

  @override
  String get topTomorrow => 'Most important for tomorrow';

  @override
  String get training => 'Training';

  @override
  String trainingReminderBody(String s) {
    return 'Starts at $s';
  }

  @override
  String get treasureChest => 'Treasure chest';

  @override
  String get treeDone => 'This tree is complete';

  @override
  String get treeDoneBody => 'Every skill here is yours.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get turnUntilUp => 'Turn until the arrow points up';

  @override
  String typeToDelete(String s) {
    return 'Type “$s” to confirm';
  }

  @override
  String get undo => 'Undo';

  @override
  String get undoLast => 'Undo last';

  @override
  String undoNamed(String s) {
    return 'Undo $s';
  }

  @override
  String get unit => 'Unit';

  @override
  String get unitBefore23 => 'Before 23:00';

  @override
  String get unitHint => 'pages, minutes, steps';

  @override
  String get unitHours => 'hours';

  @override
  String get unitPages => 'pages';

  @override
  String get unitSteps => 'steps';

  @override
  String unlockCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new unlocks',
      one: '1 new unlock',
    );
    return '$_temp0';
  }

  @override
  String get unlocked => 'Unlocked';

  @override
  String unlocksAt(String s) {
    return 'Unlocks at $s';
  }

  @override
  String unlocksItem(String s) {
    return 'Unlocks $s';
  }

  @override
  String unlocksWith(String s) {
    return 'Unlock $s in the skill tree';
  }

  @override
  String get until => 'Until';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get useGoogles => 'Use Google\'s';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get useReaction => 'Use as reaction';

  @override
  String get useWithout => 'Use without an account';

  @override
  String usesPhoneZone(String s) {
    return 'Times use the phone\'s time zone, $s.';
  }

  @override
  String get vit => 'VIT';

  @override
  String get vitality => 'Vitality';

  @override
  String get wakeTime => 'Wake time';

  @override
  String get wakingUp => 'Waking up your companion...';

  @override
  String get walk => 'Walk';

  @override
  String get walks => 'Walks';

  @override
  String get importData => 'Bring in a saved copy';

  @override
  String get importBody =>
      'Choose a file made with Export my data. It is added to what is already here. Nothing is removed.';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get importDone => 'Saved copy brought in';

  @override
  String get importFailed =>
      'This file could not be read. Nothing was changed.';

  @override
  String get how2SubWeb => 'Prayer times for your city';

  @override
  String get webLimits =>
      'This version cannot send reminders or use Google backup. Your data stays in this app on this phone, so save a copy with Settings, Export my data.';

  @override
  String get water => 'Water';

  @override
  String waterAdded(int n) {
    return 'Added $n ml';
  }

  @override
  String get waterDays => 'Water days';

  @override
  String waterOf(String s, String u) {
    return '$s of $u';
  }

  @override
  String get waterReminderBody => 'A glass now keeps you going.';

  @override
  String get waterReminderTitle => 'Time for water';

  @override
  String get wearTitle => 'Wear the new title';

  @override
  String get week => 'Week';

  @override
  String get weekdays => 'Monday to Friday';

  @override
  String get weekly => 'Weekly';

  @override
  String get weeklyChallenge => 'Weekly challenge';

  @override
  String get weeklyQuests => 'Weekly quests';

  @override
  String get weeklyStats => 'Weekly statistics';

  @override
  String get weeklyStatsSub => 'XP, focus and where time went';

  @override
  String get welcomeBody =>
      'Plan your day, keep your prayers, study, train and rest. I will keep you company.';

  @override
  String get welcomeTitle => 'Your day is an adventure';

  @override
  String get wentWell => 'What went well';

  @override
  String get whatToSync => 'What to sync';

  @override
  String get whereTime => 'Where your time went';

  @override
  String get whoCreativity => 'Maker';

  @override
  String get whoDiscipline => 'Keeper';

  @override
  String get whoFocus => 'Thinker';

  @override
  String get whoIntelligence => 'Scholar';

  @override
  String get whoSocial => 'Friend';

  @override
  String get whoStrength => 'Fighter';

  @override
  String get whoVitality => 'Explorer';

  @override
  String get widgetRefresh => 'Your phone decides how often widgets refresh.';

  @override
  String get workOffline => 'Work offline';

  @override
  String get workoutHint => 'Push day, long walk';

  @override
  String get workoutLogged => 'Workout logged';

  @override
  String get writeHere => 'Write freely. Nobody else reads this.';

  @override
  String get writeReflection => 'Write a reflection';

  @override
  String get xpByDay => 'XP by day';

  @override
  String xpOf(String s, String u) {
    return '$s of $u XP';
  }

  @override
  String xpToLevel(int n, int m) {
    return '$n XP to level $m';
  }

  @override
  String get xpToday => 'XP today';

  @override
  String get youChoose => 'You choose what reaches you';

  @override
  String get yourName => 'Your name';

  @override
  String get yourStickers => 'Your stickers';

  @override
  String get zeroMin => '0 min';

  @override
  String get type => 'Type';

  @override
  String get emails => 'Emails';

  @override
  String get emailsSub => 'Your record and reminders, sent to your inbox';

  @override
  String get emailRecord => 'What you achieved';

  @override
  String get emailRecordNote =>
      'Sent at 08:00 the next morning, only when there is something to show.';

  @override
  String get emailReminders => 'Email reminders';

  @override
  String get emailRemindersSub =>
      'Quests, habits and training, at the times you set';

  @override
  String emailsTo(String s) {
    return 'Sent to $s';
  }

  @override
  String get emailsSignIn => 'Turning one on asks you to sign in with Google.';

  @override
  String get emailsPrivacy =>
      'Waiting emails are kept online until they are sent. Prayer and journal are never included.';

  @override
  String get emailsDelay =>
      'Emails can arrive a few minutes late, up to 10 a day. On busy days some may not be sent, so keep notifications on for anything important. Changes count once this phone is online.';

  @override
  String get emailsNotConfigured =>
      'Emails are not set up in this build. Notifications on this phone still work.';

  @override
  String get emailsFailed =>
      'That did not work. Check your connection and try again.';

  @override
  String mailDaySubject(String s) {
    return 'Your day: $s';
  }

  @override
  String mailWeekSubject(String s, String u) {
    return 'Your week: $s to $u';
  }

  @override
  String mailXp(int n) {
    return 'XP earned: $n';
  }

  @override
  String mailQuests(int n) {
    return 'Quests finished: $n';
  }

  @override
  String mailWater(String s) {
    return 'Water: $s L';
  }

  @override
  String mailFocus(int n) {
    return 'Focus minutes: $n';
  }

  @override
  String mailTraining(int n) {
    return 'Training minutes: $n';
  }

  @override
  String mailBadges(String s) {
    return 'New badges: $s';
  }
}
