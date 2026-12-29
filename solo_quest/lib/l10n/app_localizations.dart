import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy about {n}°.'**
  String accuracy(int n);

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addAQuest.
  ///
  /// In en, this message translates to:
  /// **'Add a quest'**
  String get addAQuest;

  /// No description provided for @addBoss.
  ///
  /// In en, this message translates to:
  /// **'Add a boss quest'**
  String get addBoss;

  /// No description provided for @addGlass.
  ///
  /// In en, this message translates to:
  /// **'Add a glass'**
  String get addGlass;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @addMl.
  ///
  /// In en, this message translates to:
  /// **'Add {n} ml'**
  String addMl(int n);

  /// No description provided for @addOne.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get addOne;

  /// No description provided for @addQuest.
  ///
  /// In en, this message translates to:
  /// **'Add quest'**
  String get addQuest;

  /// No description provided for @addQuestsToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add quests to calendar'**
  String get addQuestsToCalendar;

  /// No description provided for @addSmallTask.
  ///
  /// In en, this message translates to:
  /// **'Add a small task'**
  String get addSmallTask;

  /// No description provided for @addStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get addStep;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get addToCalendar;

  /// No description provided for @addWeekly.
  ///
  /// In en, this message translates to:
  /// **'Add a weekly quest'**
  String get addWeekly;

  /// No description provided for @addWidget.
  ///
  /// In en, this message translates to:
  /// **'Add the {s} widget'**
  String addWidget(String s);

  /// No description provided for @addWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add workout'**
  String get addWorkout;

  /// No description provided for @adhanNote.
  ///
  /// In en, this message translates to:
  /// **'Notification sounds are short. Longer recordings play only while the app is open.'**
  String get adhanNote;

  /// No description provided for @adhanOrSilent.
  ///
  /// In en, this message translates to:
  /// **'Adhan or silent alert'**
  String get adhanOrSilent;

  /// No description provided for @adhanSound.
  ///
  /// In en, this message translates to:
  /// **'Adhan sound'**
  String get adhanSound;

  /// No description provided for @adjustByHand.
  ///
  /// In en, this message translates to:
  /// **'Adjust times by hand'**
  String get adjustByHand;

  /// No description provided for @adjustNote.
  ///
  /// In en, this message translates to:
  /// **'Move a prayer by a few minutes to match your mosque.'**
  String get adjustNote;

  /// No description provided for @adjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get adjusted;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @allChests.
  ///
  /// In en, this message translates to:
  /// **'All chests open'**
  String get allChests;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @allQuiet.
  ///
  /// In en, this message translates to:
  /// **'All quiet'**
  String get allQuiet;

  /// No description provided for @allQuietBody.
  ///
  /// In en, this message translates to:
  /// **'New reminders will show up here.'**
  String get allQuietBody;

  /// No description provided for @allowExact.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get allowExact;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @amountOf.
  ///
  /// In en, this message translates to:
  /// **'{s} of {u} {v}'**
  String amountOf(String s, String u, String v);

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @anytime.
  ///
  /// In en, this message translates to:
  /// **'Anytime'**
  String get anytime;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @archivedToast.
  ///
  /// In en, this message translates to:
  /// **'Quest archived'**
  String get archivedToast;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @asrTime.
  ///
  /// In en, this message translates to:
  /// **'Asr time'**
  String get asrTime;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'At the time'**
  String get atTime;

  /// No description provided for @atTimeYouSet.
  ///
  /// In en, this message translates to:
  /// **'At the time you set'**
  String get atTimeYouSet;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backUpNow;

  /// No description provided for @backUpProgress.
  ///
  /// In en, this message translates to:
  /// **'Back up quests and progress'**
  String get backUpProgress;

  /// No description provided for @backedUpAt.
  ///
  /// In en, this message translates to:
  /// **'Backed up {s}'**
  String backedUpAt(String s);

  /// No description provided for @backedUpList.
  ///
  /// In en, this message translates to:
  /// **'Quests, habits, training, water and progress'**
  String get backedUpList;

  /// No description provided for @backedUpTitle.
  ///
  /// In en, this message translates to:
  /// **'What is backed up'**
  String get backedUpTitle;

  /// No description provided for @backgrounds.
  ///
  /// In en, this message translates to:
  /// **'Backgrounds'**
  String get backgrounds;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupDone;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup did not finish'**
  String get backupFailed;

  /// No description provided for @backupFound.
  ///
  /// In en, this message translates to:
  /// **'A backup already exists'**
  String get backupFound;

  /// No description provided for @backupFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what to do with it. Nothing on this phone is removed.'**
  String get backupFoundBody;

  /// No description provided for @backupNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up in this build. Everything works offline and stays on this phone.'**
  String get backupNotConfigured;

  /// No description provided for @badgeBookworm.
  ///
  /// In en, this message translates to:
  /// **'Bookworm'**
  String get badgeBookworm;

  /// No description provided for @badgeBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss slayer'**
  String get badgeBoss;

  /// No description provided for @badgeDiver.
  ///
  /// In en, this message translates to:
  /// **'Deep diver'**
  String get badgeDiver;

  /// No description provided for @badgeIron.
  ///
  /// In en, this message translates to:
  /// **'Iron will'**
  String get badgeIron;

  /// No description provided for @badgeRiser.
  ///
  /// In en, this message translates to:
  /// **'Early riser'**
  String get badgeRiser;

  /// No description provided for @badgeStreak.
  ///
  /// In en, this message translates to:
  /// **'Nine day streak'**
  String get badgeStreak;

  /// No description provided for @badgeWater.
  ///
  /// In en, this message translates to:
  /// **'Well watered'**
  String get badgeWater;

  /// No description provided for @batterySaver.
  ///
  /// In en, this message translates to:
  /// **'Battery saver'**
  String get batterySaver;

  /// No description provided for @batterySaverSub.
  ///
  /// In en, this message translates to:
  /// **'Scenery moves at 30 FPS'**
  String get batterySaverSub;

  /// No description provided for @body.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get body;

  /// No description provided for @boss.
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get boss;

  /// No description provided for @bossQuest.
  ///
  /// In en, this message translates to:
  /// **'Boss quest'**
  String get bossQuest;

  /// No description provided for @bossQuests.
  ///
  /// In en, this message translates to:
  /// **'Boss quests'**
  String get bossQuests;

  /// No description provided for @breakN.
  ///
  /// In en, this message translates to:
  /// **'Break {n}'**
  String breakN(int n);

  /// No description provided for @break_.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get break_;

  /// No description provided for @calcMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calcMethod;

  /// No description provided for @calendars.
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get calendars;

  /// No description provided for @calibrate.
  ///
  /// In en, this message translates to:
  /// **'Move your phone in a figure eight to calibrate the compass.'**
  String get calibrate;

  /// No description provided for @canIRemind.
  ///
  /// In en, this message translates to:
  /// **'Can I remind you?'**
  String get canIRemind;

  /// No description provided for @canIRemindBody.
  ///
  /// In en, this message translates to:
  /// **'I only tap you for prayer, quests and water. You can turn off each one later.'**
  String get canIRemindBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelSession.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get cancelSession;

  /// No description provided for @cancelSessionBody.
  ///
  /// In en, this message translates to:
  /// **'This session will not count.'**
  String get cancelSessionBody;

  /// No description provided for @cannotRemind.
  ///
  /// In en, this message translates to:
  /// **'I cannot remind you'**
  String get cannotRemind;

  /// No description provided for @cannotRemindBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Solo Quest. Prayer and quest reminders will not arrive until you turn them on.'**
  String get cannotRemindBody;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeAlert.
  ///
  /// In en, this message translates to:
  /// **'Change alert'**
  String get changeAlert;

  /// No description provided for @changeCompanion.
  ///
  /// In en, this message translates to:
  /// **'Change companion'**
  String get changeCompanion;

  /// No description provided for @changeLater.
  ///
  /// In en, this message translates to:
  /// **'You can change later'**
  String get changeLater;

  /// No description provided for @changedTwice.
  ///
  /// In en, this message translates to:
  /// **'Changed in both places'**
  String get changedTwice;

  /// No description provided for @changesWaiting.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 change waiting} other{{n} changes waiting}}'**
  String changesWaiting(int n);

  /// No description provided for @channelFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions'**
  String get channelFocus;

  /// No description provided for @channelHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get channelHabits;

  /// No description provided for @channelPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get channelPrayer;

  /// No description provided for @channelQuests.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get channelQuests;

  /// No description provided for @channelReflection.
  ///
  /// In en, this message translates to:
  /// **'End of day'**
  String get channelReflection;

  /// No description provided for @channelTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get channelTraining;

  /// No description provided for @channelWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get channelWater;

  /// No description provided for @character.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get character;

  /// No description provided for @chestAt.
  ///
  /// In en, this message translates to:
  /// **'Chest at LV {n}'**
  String chestAt(int n);

  /// No description provided for @chooseCompanion.
  ///
  /// In en, this message translates to:
  /// **'Choose your companion'**
  String get chooseCompanion;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// No description provided for @chooseRecording.
  ///
  /// In en, this message translates to:
  /// **'Choose a recording'**
  String get chooseRecording;

  /// No description provided for @chosenByHand.
  ///
  /// In en, this message translates to:
  /// **'Chosen by hand'**
  String get chosenByHand;

  /// No description provided for @chosenDays.
  ///
  /// In en, this message translates to:
  /// **'Chosen days'**
  String get chosenDays;

  /// No description provided for @cityByHand.
  ///
  /// In en, this message translates to:
  /// **'Choose city by hand'**
  String get cityByHand;

  /// No description provided for @cityName.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityName;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearAllBody.
  ///
  /// In en, this message translates to:
  /// **'This empties the list. Upcoming reminders stay scheduled.'**
  String get clearAllBody;

  /// No description provided for @cloudDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The online backup could not be deleted. Nothing was removed. Please try again online.'**
  String get cloudDeleteFailed;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @coloursFollow.
  ///
  /// In en, this message translates to:
  /// **'Colours and scenery follow'**
  String get coloursFollow;

  /// No description provided for @common.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get common;

  /// No description provided for @companionLabel.
  ///
  /// In en, this message translates to:
  /// **'{s}, {u}'**
  String companionLabel(String s, String u);

  /// No description provided for @completeNamed.
  ///
  /// In en, this message translates to:
  /// **'Complete {s}'**
  String completeNamed(String s);

  /// No description provided for @completeQuest.
  ///
  /// In en, this message translates to:
  /// **'Complete quest'**
  String get completeQuest;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'This quest changed here and in Google Calendar. Which one should stay?'**
  String get conflictBody;

  /// No description provided for @connectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google'**
  String get connectGoogle;

  /// No description provided for @connectGoogleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Calendar'**
  String get connectGoogleCalendar;

  /// No description provided for @connectLater.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Calendar later'**
  String get connectLater;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @connectionAndSync.
  ///
  /// In en, this message translates to:
  /// **'Connection and sync'**
  String get connectionAndSync;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @continueWithout.
  ///
  /// In en, this message translates to:
  /// **'Continue without reminders'**
  String get continueWithout;

  /// No description provided for @continue_.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_;

  /// No description provided for @countOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String countOf(int n, int m);

  /// No description provided for @cre.
  ///
  /// In en, this message translates to:
  /// **'CRE'**
  String get cre;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get createProfile;

  /// No description provided for @creativity.
  ///
  /// In en, this message translates to:
  /// **'Creativity'**
  String get creativity;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Solo Quest is a personal planner. Companion characters belong to their owners, who are not connected to this app.'**
  String get credits;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoal;

  /// No description provided for @dailyQuest.
  ///
  /// In en, this message translates to:
  /// **'Daily quest'**
  String get dailyQuest;

  /// No description provided for @dailyQuests.
  ///
  /// In en, this message translates to:
  /// **'Daily quests'**
  String get dailyQuests;

  /// No description provided for @dailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get dailySummary;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get dayStreak;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @daysBefore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day before} other{{n} days before}}'**
  String daysBefore(int n);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Last day} =1{1 day left} other{{n} days left}}'**
  String daysLeft(int n);

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @deadlineOn.
  ///
  /// In en, this message translates to:
  /// **'Deadline {s}'**
  String deadlineOn(String s);

  /// No description provided for @defeated.
  ///
  /// In en, this message translates to:
  /// **'Defeated'**
  String get defeated;

  /// No description provided for @degFromNorth.
  ///
  /// In en, this message translates to:
  /// **'{n}° from north'**
  String degFromNorth(int n);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every quest, log, journal entry and setting from this phone. It cannot be undone.'**
  String get deleteAllBody;

  /// No description provided for @deleteCloudToo.
  ///
  /// In en, this message translates to:
  /// **'Your online backup is deleted too.'**
  String get deleteCloudToo;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete account and data'**
  String get deleteEverything;

  /// No description provided for @deleteHabitBody.
  ///
  /// In en, this message translates to:
  /// **'Its history is deleted too. XP you earned stays.'**
  String get deleteHabitBody;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this habit?'**
  String get deleteHabitTitle;

  /// No description provided for @deleteQuestBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. XP you earned stays.'**
  String get deleteQuestBody;

  /// No description provided for @deleteQuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this quest?'**
  String get deleteQuestTitle;

  /// No description provided for @deleteSeriesBody.
  ///
  /// In en, this message translates to:
  /// **'Every repeat is deleted. XP you earned stays.'**
  String get deleteSeriesBody;

  /// No description provided for @deleteWord.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get deleteWord;

  /// No description provided for @deleteWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this workout?'**
  String get deleteWorkoutTitle;

  /// No description provided for @deliveryNote.
  ///
  /// In en, this message translates to:
  /// **'Your phone decides the exact delivery. Battery settings can delay alerts.'**
  String get deliveryNote;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @dis.
  ///
  /// In en, this message translates to:
  /// **'DIS'**
  String get dis;

  /// No description provided for @discipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get discipline;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @disconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Imported events leave this phone. Your quests stay, and events already in Google Calendar are not deleted.'**
  String get disconnectBody;

  /// No description provided for @disconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Google Calendar?'**
  String get disconnectTitle;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @doneAt.
  ///
  /// In en, this message translates to:
  /// **'Done at {s}'**
  String doneAt(String s);

  /// No description provided for @doneQuests.
  ///
  /// In en, this message translates to:
  /// **'Finished quests'**
  String get doneQuests;

  /// No description provided for @doneToGo.
  ///
  /// In en, this message translates to:
  /// **'{n} done, {m} to go'**
  String doneToGo(int n, int m);

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag a task here to move it'**
  String get dragHint;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {s}'**
  String dueOn(String s);

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @eachPrayer.
  ///
  /// In en, this message translates to:
  /// **'Each prayer has its own setting'**
  String get eachPrayer;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'{s} one minute earlier'**
  String earlier(String s);

  /// No description provided for @earlierEntries.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlierEntries;

  /// No description provided for @earnedOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} earned'**
  String earnedOf(int n, int m);

  /// No description provided for @earnedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {s}'**
  String earnedOn(String s);

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get editHabit;

  /// No description provided for @editOrDelete.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete'**
  String get editOrDelete;

  /// No description provided for @editQuest.
  ///
  /// In en, this message translates to:
  /// **'Edit quest'**
  String get editQuest;

  /// No description provided for @editWhich.
  ///
  /// In en, this message translates to:
  /// **'Change which days?'**
  String get editWhich;

  /// No description provided for @editWhichNote.
  ///
  /// In en, this message translates to:
  /// **'This quest repeats.'**
  String get editWhichNote;

  /// No description provided for @editWorkout.
  ///
  /// In en, this message translates to:
  /// **'Edit workout'**
  String get editWorkout;

  /// No description provided for @effortAdded.
  ///
  /// In en, this message translates to:
  /// **'Your effort added up.'**
  String get effortAdded;

  /// No description provided for @endOfDay.
  ///
  /// In en, this message translates to:
  /// **'End of day'**
  String get endOfDay;

  /// No description provided for @endOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'End of the day'**
  String get endOfTheDay;

  /// No description provided for @enterCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Enter coordinates'**
  String get enterCoordinates;

  /// No description provided for @enterCoordinatesSub.
  ///
  /// In en, this message translates to:
  /// **'For places that are not listed'**
  String get enterCoordinatesSub;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @epic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get epic;

  /// No description provided for @eventReadOnly.
  ///
  /// In en, this message translates to:
  /// **'From {s}. Change it in Google Calendar.'**
  String eventReadOnly(String s);

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every day} other{Every {n} days}}'**
  String everyDays(int n);

  /// No description provided for @everyFewDays.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get everyFewDays;

  /// No description provided for @everyMinutes.
  ///
  /// In en, this message translates to:
  /// **'Every {s}'**
  String everyMinutes(String s);

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String everyMonths(int n);

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every week} other{Every {n} weeks}}'**
  String everyWeeks(int n);

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @exitFull.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFull;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Create file'**
  String get exportAction;

  /// No description provided for @exportBody.
  ///
  /// In en, this message translates to:
  /// **'The file includes your journal and prayer log. Share it only with people you trust.'**
  String get exportBody;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportData;

  /// No description provided for @exportFirst.
  ///
  /// In en, this message translates to:
  /// **'Export my data first'**
  String get exportFirst;

  /// No description provided for @exportOffHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on calendar export in Google Calendar settings first.'**
  String get exportOffHint;

  /// No description provided for @facingQibla.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla'**
  String get facingQibla;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get find;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @finishedOf.
  ///
  /// In en, this message translates to:
  /// **'You finished {n} of {m} quests.'**
  String finishedOf(int n, int m);

  /// No description provided for @fitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitness;

  /// No description provided for @foc.
  ///
  /// In en, this message translates to:
  /// **'FOC'**
  String get foc;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @focusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes'**
  String get focusMinutes;

  /// No description provided for @focusN.
  ///
  /// In en, this message translates to:
  /// **'Focus {n}'**
  String focusN(int n);

  /// No description provided for @focusXp.
  ///
  /// In en, this message translates to:
  /// **'+{n} focus XP'**
  String focusXp(int n);

  /// No description provided for @followPhone.
  ///
  /// In en, this message translates to:
  /// **'Follow phone appearance'**
  String get followPhone;

  /// No description provided for @followTime.
  ///
  /// In en, this message translates to:
  /// **'Follow time of day'**
  String get followTime;

  /// No description provided for @followTimeSub.
  ///
  /// In en, this message translates to:
  /// **'Scenery light changes from morning to night'**
  String get followTimeSub;

  /// No description provided for @followsPhone.
  ///
  /// In en, this message translates to:
  /// **'Follows phone'**
  String get followsPhone;

  /// No description provided for @forInformation.
  ///
  /// In en, this message translates to:
  /// **'For information'**
  String get forInformation;

  /// No description provided for @foundAuto.
  ///
  /// In en, this message translates to:
  /// **'Found automatically'**
  String get foundAuto;

  /// No description provided for @fourDesigns.
  ///
  /// In en, this message translates to:
  /// **'Four designs'**
  String get fourDesigns;

  /// No description provided for @fourThings.
  ///
  /// In en, this message translates to:
  /// **'Four things to know'**
  String get fourThings;

  /// No description provided for @freeDay.
  ///
  /// In en, this message translates to:
  /// **'A free day'**
  String get freeDay;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @fromTo.
  ///
  /// In en, this message translates to:
  /// **'{s} to {u}'**
  String fromTo(String s, String u);

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @glass.
  ///
  /// In en, this message translates to:
  /// **'Glass size'**
  String get glass;

  /// No description provided for @glassSize.
  ///
  /// In en, this message translates to:
  /// **'One glass is {n} ml'**
  String glassSize(int n);

  /// No description provided for @goalBosses.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} boss quests'**
  String goalBosses(int n, int m);

  /// No description provided for @goalFocus.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} focus sessions'**
  String goalFocus(int n, int m);

  /// No description provided for @goalJournal.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} journal days'**
  String goalJournal(int n, int m);

  /// No description provided for @goalLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String goalLevel(int n);

  /// No description provided for @goalMornings.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} early mornings'**
  String goalMornings(int n, int m);

  /// No description provided for @goalPages.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} pages'**
  String goalPages(int n, int m);

  /// No description provided for @goalQuests.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} quests'**
  String goalQuests(int n, int m);

  /// No description provided for @goalSkill.
  ///
  /// In en, this message translates to:
  /// **'{s} {n} of {m}'**
  String goalSkill(String s, int n, int m);

  /// No description provided for @goalStreak.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} days in a row'**
  String goalStreak(int n, int m);

  /// No description provided for @goalWaterDays.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} full water days'**
  String goalWaterDays(int n, int m);

  /// No description provided for @goalWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} workouts'**
  String goalWorkouts(int n, int m);

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodDay.
  ///
  /// In en, this message translates to:
  /// **'A good day'**
  String get goodDay;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get goodNight;

  /// No description provided for @googleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar'**
  String get googleCalendar;

  /// No description provided for @googleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar is not set up in this build.'**
  String get googleNotConfigured;

  /// No description provided for @greetName.
  ///
  /// In en, this message translates to:
  /// **'{s}, {u}!'**
  String greetName(String s, String u);

  /// No description provided for @growFirst.
  ///
  /// In en, this message translates to:
  /// **'What do you want to grow first?'**
  String get growFirst;

  /// No description provided for @habitReminderBody.
  ///
  /// In en, this message translates to:
  /// **'A small step counts.'**
  String get habitReminderBody;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @hanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get hanafi;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @hero.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get hero;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @highLatitude.
  ///
  /// In en, this message translates to:
  /// **'High latitude rule'**
  String get highLatitude;

  /// No description provided for @highLatitudeNote.
  ///
  /// In en, this message translates to:
  /// **'Used where twilight lasts all night.'**
  String get highLatitudeNote;

  /// No description provided for @hijriAdjust.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get hijriAdjust;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyStays.
  ///
  /// In en, this message translates to:
  /// **'Your history stays.'**
  String get historyStays;

  /// No description provided for @holdFlat.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone flat and away from metal.'**
  String get holdFlat;

  /// No description provided for @holdToAdd.
  ///
  /// In en, this message translates to:
  /// **'Hold your home screen to add one.'**
  String get holdToAdd;

  /// No description provided for @homeWidgets.
  ///
  /// In en, this message translates to:
  /// **'Home screen widgets'**
  String get homeWidgets;

  /// No description provided for @hoursBefore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour before} other{{n} hours before}}'**
  String hoursBefore(int n);

  /// No description provided for @how1.
  ///
  /// In en, this message translates to:
  /// **'Write your quests'**
  String get how1;

  /// No description provided for @how1Sub.
  ///
  /// In en, this message translates to:
  /// **'Tasks, lectures, training and habits'**
  String get how1Sub;

  /// No description provided for @how2.
  ///
  /// In en, this message translates to:
  /// **'Keep prayer first'**
  String get how2;

  /// No description provided for @how2Sub.
  ///
  /// In en, this message translates to:
  /// **'Times for your city, with quiet reminders'**
  String get how2Sub;

  /// No description provided for @how3.
  ///
  /// In en, this message translates to:
  /// **'Look after yourself'**
  String get how3;

  /// No description provided for @how3Sub.
  ///
  /// In en, this message translates to:
  /// **'Water, training, rest and focus'**
  String get how3Sub;

  /// No description provided for @how4.
  ///
  /// In en, this message translates to:
  /// **'Watch yourself grow'**
  String get how4;

  /// No description provided for @how4Sub.
  ///
  /// In en, this message translates to:
  /// **'Finished work earns XP and levels'**
  String get how4Sub;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get howOften;

  /// No description provided for @howWasToday.
  ///
  /// In en, this message translates to:
  /// **'How was today?'**
  String get howWasToday;

  /// No description provided for @ideaMeditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get ideaMeditation;

  /// No description provided for @ideaProgramming.
  ///
  /// In en, this message translates to:
  /// **'Programming'**
  String get ideaProgramming;

  /// No description provided for @ideaReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get ideaReading;

  /// No description provided for @ideaSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep early'**
  String get ideaSleep;

  /// No description provided for @ideaStudying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get ideaStudying;

  /// No description provided for @ideaWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get ideaWalking;

  /// No description provided for @ideas.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get ideas;

  /// No description provided for @inSpan.
  ///
  /// In en, this message translates to:
  /// **'in {s}'**
  String inSpan(String s);

  /// No description provided for @inexactBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone may deliver prayer alerts a few minutes late until you allow exact alarms.'**
  String get inexactBody;

  /// No description provided for @inexactTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are off'**
  String get inexactTitle;

  /// No description provided for @int_.
  ///
  /// In en, this message translates to:
  /// **'INT'**
  String get int_;

  /// No description provided for @intelligence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get intelligence;

  /// No description provided for @intelligenceTree.
  ///
  /// In en, this message translates to:
  /// **'Intelligence skill tree'**
  String get intelligenceTree;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @inventorySub.
  ///
  /// In en, this message translates to:
  /// **'Items, outfits and places'**
  String get inventorySub;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @itemCape.
  ///
  /// In en, this message translates to:
  /// **'Guild cape'**
  String get itemCape;

  /// No description provided for @itemFlame.
  ///
  /// In en, this message translates to:
  /// **'Streak flame'**
  String get itemFlame;

  /// No description provided for @itemFlask.
  ///
  /// In en, this message translates to:
  /// **'Flask'**
  String get itemFlask;

  /// No description provided for @itemHourglass.
  ///
  /// In en, this message translates to:
  /// **'Hourglass'**
  String get itemHourglass;

  /// No description provided for @itemTome.
  ///
  /// In en, this message translates to:
  /// **'Study tome'**
  String get itemTome;

  /// No description provided for @itemWeights.
  ///
  /// In en, this message translates to:
  /// **'Iron weights'**
  String get itemWeights;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @itemsEquipped.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing equipped} =1{1 item equipped} other{{n} items equipped}}'**
  String itemsEquipped(int n);

  /// No description provided for @journal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journal;

  /// No description provided for @keepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get keepMine;

  /// No description provided for @keepSafe.
  ///
  /// In en, this message translates to:
  /// **'Keep your progress safe'**
  String get keepSafe;

  /// No description provided for @keepSafeBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in once and your quests, levels and stickers follow you to a new phone.'**
  String get keepSafeBody;

  /// No description provided for @keepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep my old title'**
  String get keepTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @last7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7;

  /// No description provided for @latAngle.
  ///
  /// In en, this message translates to:
  /// **'Twilight angle'**
  String get latAngle;

  /// No description provided for @latMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get latMiddle;

  /// No description provided for @latSeventh.
  ///
  /// In en, this message translates to:
  /// **'Seventh of the night'**
  String get latSeventh;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'{s} one minute later'**
  String later(String s);

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @legend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get legend;

  /// No description provided for @legendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get legendary;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @levelN.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String levelN(int n);

  /// No description provided for @levelReached.
  ///
  /// In en, this message translates to:
  /// **'Level {n}!'**
  String levelReached(int n);

  /// No description provided for @levelSummary.
  ///
  /// In en, this message translates to:
  /// **'Level {n}, {m} of {k} XP, {j} day streak'**
  String levelSummary(int n, int m, int k, int j);

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @litreUnit.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get litreUnit;

  /// No description provided for @loadingDay.
  ///
  /// In en, this message translates to:
  /// **'Loading your day'**
  String get loadingDay;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked. You can allow it in phone settings or choose a city.'**
  String get locationBlocked;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location was not allowed. Choose your city instead.'**
  String get locationDenied;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'I could not find you. Choose your city instead.'**
  String get locationFailed;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone.'**
  String get locationOff;

  /// No description provided for @locationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your location stays on this phone.'**
  String get locationPrivacy;

  /// No description provided for @locationSetup.
  ///
  /// In en, this message translates to:
  /// **'Location and prayer'**
  String get locationSetup;

  /// No description provided for @locationWhy.
  ///
  /// In en, this message translates to:
  /// **'Needed for prayer times and Qibla'**
  String get locationWhy;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @logPrayer.
  ///
  /// In en, this message translates to:
  /// **'{s} prayed'**
  String logPrayer(String s);

  /// No description provided for @logRest.
  ///
  /// In en, this message translates to:
  /// **'Log a rest day'**
  String get logRest;

  /// No description provided for @longBreak.
  ///
  /// In en, this message translates to:
  /// **'Long break'**
  String get longBreak;

  /// No description provided for @longN.
  ///
  /// In en, this message translates to:
  /// **'Long {n}'**
  String longN(int n);

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @lv.
  ///
  /// In en, this message translates to:
  /// **'LV {n}'**
  String lv(int n);

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @mainQuest.
  ///
  /// In en, this message translates to:
  /// **'Main quest'**
  String get mainQuest;

  /// No description provided for @makeQuest.
  ///
  /// In en, this message translates to:
  /// **'Add it as tomorrow\'s quest'**
  String get makeQuest;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get markDone;

  /// No description provided for @matchesTheme.
  ///
  /// In en, this message translates to:
  /// **'Matches theme'**
  String get matchesTheme;

  /// No description provided for @mealBreak.
  ///
  /// In en, this message translates to:
  /// **'Meal break'**
  String get mealBreak;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @mergeBackup.
  ///
  /// In en, this message translates to:
  /// **'Bring it into this phone'**
  String get mergeBackup;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get methodDubai;

  /// No description provided for @methodEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Survey Authority'**
  String get methodEgypt;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'North America (ISNA)'**
  String get methodIsna;

  /// No description provided for @methodJordan.
  ///
  /// In en, this message translates to:
  /// **'Jordan'**
  String get methodJordan;

  /// No description provided for @methodJordanSub.
  ///
  /// In en, this message translates to:
  /// **'18° and 18°, Maghrib +5 min'**
  String get methodJordanSub;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get methodKarachi;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodMoon.
  ///
  /// In en, this message translates to:
  /// **'Moonsighting Committee'**
  String get methodMoon;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMwl;

  /// No description provided for @methodNote.
  ///
  /// In en, this message translates to:
  /// **'These are calculated times. Compare them with your mosque and adjust by hand if needed.'**
  String get methodNote;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get methodSingapore;

  /// No description provided for @methodTurkiye.
  ///
  /// In en, this message translates to:
  /// **'Türkiye'**
  String get methodTurkiye;

  /// No description provided for @methodUmm.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get methodUmm;

  /// No description provided for @minBefore.
  ///
  /// In en, this message translates to:
  /// **'{n} min before'**
  String minBefore(int n);

  /// No description provided for @minEarly.
  ///
  /// In en, this message translates to:
  /// **'{n} min early'**
  String minEarly(int n);

  /// No description provided for @mind.
  ///
  /// In en, this message translates to:
  /// **'Mind'**
  String get mind;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @minutesN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String minutesN(int n);

  /// No description provided for @minutesOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} min'**
  String minutesOf(int n, int m);

  /// No description provided for @minutesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Minutes this week'**
  String get minutesThisWeek;

  /// No description provided for @minutesToday.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} minutes today'**
  String minutesToday(int n, int m);

  /// No description provided for @ml.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get ml;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @moodGreat.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get moodGreat;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodRough.
  ///
  /// In en, this message translates to:
  /// **'Rough'**
  String get moodRough;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodsN.
  ///
  /// In en, this message translates to:
  /// **'{n} moods'**
  String moodsN(int n);

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @moreCompanions.
  ///
  /// In en, this message translates to:
  /// **'More companions'**
  String get moreCompanions;

  /// No description provided for @moreForToday.
  ///
  /// In en, this message translates to:
  /// **'More for today'**
  String get moreForToday;

  /// No description provided for @moreMethods.
  ///
  /// In en, this message translates to:
  /// **'More methods'**
  String get moreMethods;

  /// No description provided for @motion.
  ///
  /// In en, this message translates to:
  /// **'Scenery motion'**
  String get motion;

  /// No description provided for @motionBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced · 40 FPS'**
  String get motionBalanced;

  /// No description provided for @motionReduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced'**
  String get motionReduced;

  /// No description provided for @motionSaver.
  ///
  /// In en, this message translates to:
  /// **'Battery saver · 30 FPS'**
  String get motionSaver;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @movedLater.
  ///
  /// In en, this message translates to:
  /// **'Moved to later'**
  String get movedLater;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {s}'**
  String movedTo(String s);

  /// No description provided for @myCharacter.
  ///
  /// In en, this message translates to:
  /// **'My character'**
  String get myCharacter;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @myProgress.
  ///
  /// In en, this message translates to:
  /// **'My progress'**
  String get myProgress;

  /// No description provided for @noChange.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get noChange;

  /// No description provided for @nDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String nDays(int n);

  /// No description provided for @nItems.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{nothing planned} =1{1 item} other{{n} items}}'**
  String nItems(int n);

  /// No description provided for @nNew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing new} other{{n} new}}'**
  String nNew(int n);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'What should I call you?'**
  String get nameHint;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navHero.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get navHero;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get navPrayer;

  /// No description provided for @navQuests.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get navQuests;

  /// No description provided for @needName.
  ///
  /// In en, this message translates to:
  /// **'Please add a name.'**
  String get needName;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @newDay.
  ///
  /// In en, this message translates to:
  /// **'New day'**
  String get newDay;

  /// No description provided for @newQuest.
  ///
  /// In en, this message translates to:
  /// **'New quest'**
  String get newQuest;

  /// No description provided for @newRewards.
  ///
  /// In en, this message translates to:
  /// **'New rewards'**
  String get newRewards;

  /// No description provided for @newTitle.
  ///
  /// In en, this message translates to:
  /// **'New title: {s}'**
  String newTitle(String s);

  /// No description provided for @newUnlock.
  ///
  /// In en, this message translates to:
  /// **'Something new is yours'**
  String get newUnlock;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextNode.
  ///
  /// In en, this message translates to:
  /// **'Next: {s}'**
  String nextNode(String s);

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayer;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up'**
  String get nextUp;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @nice.
  ///
  /// In en, this message translates to:
  /// **'Nice!'**
  String get nice;

  /// No description provided for @noBoss.
  ///
  /// In en, this message translates to:
  /// **'No boss quest yet'**
  String get noBoss;

  /// No description provided for @noCompass.
  ///
  /// In en, this message translates to:
  /// **'No compass found'**
  String get noCompass;

  /// No description provided for @noCompassHelp.
  ///
  /// In en, this message translates to:
  /// **'The Qibla is {n}° clockwise from true north.'**
  String noCompassHelp(int n);

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatch;

  /// No description provided for @noPenalty.
  ///
  /// In en, this message translates to:
  /// **'No penalty'**
  String get noPenalty;

  /// No description provided for @noQuestsYet.
  ///
  /// In en, this message translates to:
  /// **'No quests yet'**
  String get noQuestsYet;

  /// No description provided for @noStickers.
  ///
  /// In en, this message translates to:
  /// **'Your first sticker is one quest away.'**
  String get noStickers;

  /// No description provided for @noTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get noTime;

  /// No description provided for @noTimeYet.
  ///
  /// In en, this message translates to:
  /// **'Finish a focus session, a workout or a quest to see this.'**
  String get noTimeYet;

  /// No description provided for @noTraining.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned. Start a workout or add one to your week.'**
  String get noTraining;

  /// No description provided for @noWaterYet.
  ///
  /// In en, this message translates to:
  /// **'No water logged yet today.'**
  String get noWaterYet;

  /// No description provided for @noWeekly.
  ///
  /// In en, this message translates to:
  /// **'No weekly quests yet'**
  String get noWeekly;

  /// No description provided for @nodeArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get nodeArtist;

  /// No description provided for @nodeAthlete.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get nodeAthlete;

  /// No description provided for @nodeCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get nodeCreator;

  /// No description provided for @nodeDeepWork.
  ///
  /// In en, this message translates to:
  /// **'Deep work'**
  String get nodeDeepWork;

  /// No description provided for @nodeDevoted.
  ///
  /// In en, this message translates to:
  /// **'Devoted'**
  String get nodeDevoted;

  /// No description provided for @nodeFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get nodeFriendly;

  /// No description provided for @nodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get nodeHelper;

  /// No description provided for @nodeHydrated.
  ///
  /// In en, this message translates to:
  /// **'Hydrated'**
  String get nodeHydrated;

  /// No description provided for @nodeLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get nodeLeader;

  /// No description provided for @nodeLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get nodeLegend;

  /// No description provided for @nodeLifter.
  ///
  /// In en, this message translates to:
  /// **'Lifter'**
  String get nodeLifter;

  /// No description provided for @nodeMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get nodeMaster;

  /// No description provided for @nodeMover.
  ///
  /// In en, this message translates to:
  /// **'Mover'**
  String get nodeMover;

  /// No description provided for @nodeNightOwl.
  ///
  /// In en, this message translates to:
  /// **'Night owl'**
  String get nodeNightOwl;

  /// No description provided for @nodeReader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get nodeReader;

  /// No description provided for @nodeReflective.
  ///
  /// In en, this message translates to:
  /// **'Reflective'**
  String get nodeReflective;

  /// No description provided for @nodeResearcher.
  ///
  /// In en, this message translates to:
  /// **'Researcher'**
  String get nodeResearcher;

  /// No description provided for @nodeSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get nodeSage;

  /// No description provided for @nodeScholar.
  ///
  /// In en, this message translates to:
  /// **'Scholar'**
  String get nodeScholar;

  /// No description provided for @nodeSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get nodeSpring;

  /// No description provided for @nodeStarter.
  ///
  /// In en, this message translates to:
  /// **'Starter'**
  String get nodeStarter;

  /// No description provided for @nodeSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get nodeSteady;

  /// No description provided for @nodeStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Storyteller'**
  String get nodeStoryteller;

  /// No description provided for @nodeTitan.
  ///
  /// In en, this message translates to:
  /// **'Titan'**
  String get nodeTitan;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @noneDone.
  ///
  /// In en, this message translates to:
  /// **'Finished quests will rest here'**
  String get noneDone;

  /// No description provided for @noneToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing for today'**
  String get noneToday;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @notBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get notBackedUp;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @notSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get notSyncedYet;

  /// No description provided for @notToday.
  ///
  /// In en, this message translates to:
  /// **'Other days'**
  String get notToday;

  /// No description provided for @nothingEquipped.
  ///
  /// In en, this message translates to:
  /// **'Unlock items in the skill tree, then equip them.'**
  String get nothingEquipped;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing was planned today.'**
  String get nothingPlanned;

  /// No description provided for @nothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'No prayer alerts are scheduled.'**
  String get nothingScheduled;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting'**
  String get nothingWaiting;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsNew.
  ///
  /// In en, this message translates to:
  /// **'Notifications, new'**
  String get notificationsNew;

  /// No description provided for @numberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {n} to {m}'**
  String numberRange(int n, int m);

  /// No description provided for @ofGoal.
  ///
  /// In en, this message translates to:
  /// **'of {s} {u}'**
  String ofGoal(String s, String u);

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @onPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'On this phone only'**
  String get onPhoneOnly;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get onThisPhone;

  /// No description provided for @onTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get onTime;

  /// No description provided for @onlyThisDay.
  ///
  /// In en, this message translates to:
  /// **'Only this day'**
  String get onlyThisDay;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openChest.
  ///
  /// In en, this message translates to:
  /// **'Open chest'**
  String get openChest;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @outfitEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get outfitEveryday;

  /// No description provided for @outfitFestive.
  ///
  /// In en, this message translates to:
  /// **'Festive'**
  String get outfitFestive;

  /// No description provided for @outfitGolden.
  ///
  /// In en, this message translates to:
  /// **'Golden'**
  String get outfitGolden;

  /// No description provided for @outfitNote.
  ///
  /// In en, this message translates to:
  /// **'Outfits add a glow behind your companion. The character stays the same.'**
  String get outfitNote;

  /// No description provided for @outfitReward.
  ///
  /// In en, this message translates to:
  /// **'{s} outfit'**
  String outfitReward(String s);

  /// No description provided for @outfitRoyal.
  ///
  /// In en, this message translates to:
  /// **'Royal'**
  String get outfitRoyal;

  /// No description provided for @outfitShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get outfitShadow;

  /// No description provided for @outfitSilver.
  ///
  /// In en, this message translates to:
  /// **'Level 20'**
  String get outfitSilver;

  /// No description provided for @outfitTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get outfitTraining;

  /// No description provided for @outfits.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get outfits;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get overdue;

  /// No description provided for @ownCalendarOnly.
  ///
  /// In en, this message translates to:
  /// **'Only to a separate Solo Quest calendar'**
  String get ownCalendarOnly;

  /// No description provided for @ownRecording.
  ///
  /// In en, this message translates to:
  /// **'My recording'**
  String get ownRecording;

  /// No description provided for @owned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get owned;

  /// No description provided for @pagesRead.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 page read} other{{n} pages read}}'**
  String pagesRead(int n);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// No description provided for @phoneLanguage.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get phoneLanguage;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get pickDateTime;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTime;

  /// No description provided for @placeAuto.
  ///
  /// In en, this message translates to:
  /// **'{s} · automatic'**
  String placeAuto(String s);

  /// No description provided for @placeGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get placeGarden;

  /// No description provided for @placeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get placeNight;

  /// No description provided for @placeParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get placeParty;

  /// No description provided for @placeSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get placeSky;

  /// No description provided for @placeSummit.
  ///
  /// In en, this message translates to:
  /// **'Summit'**
  String get placeSummit;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get places;

  /// No description provided for @playRecording.
  ///
  /// In en, this message translates to:
  /// **'Play recording'**
  String get playRecording;

  /// No description provided for @poseBottle.
  ///
  /// In en, this message translates to:
  /// **'Holding a bottle'**
  String get poseBottle;

  /// No description provided for @poseCelebrating.
  ///
  /// In en, this message translates to:
  /// **'Celebrating'**
  String get poseCelebrating;

  /// No description provided for @poseChecklist.
  ///
  /// In en, this message translates to:
  /// **'Holding a checklist'**
  String get poseChecklist;

  /// No description provided for @poseClock.
  ///
  /// In en, this message translates to:
  /// **'Holding a clock'**
  String get poseClock;

  /// No description provided for @poseDrinking.
  ///
  /// In en, this message translates to:
  /// **'Drinking water'**
  String get poseDrinking;

  /// No description provided for @poseEating.
  ///
  /// In en, this message translates to:
  /// **'Eating'**
  String get poseEating;

  /// No description provided for @poseEncouraging.
  ///
  /// In en, this message translates to:
  /// **'Encouraging'**
  String get poseEncouraging;

  /// No description provided for @poseExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get poseExcited;

  /// No description provided for @poseExercising.
  ///
  /// In en, this message translates to:
  /// **'Exercising'**
  String get poseExercising;

  /// No description provided for @poseHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get poseHappy;

  /// No description provided for @poseOnCard.
  ///
  /// In en, this message translates to:
  /// **'On a task card'**
  String get poseOnCard;

  /// No description provided for @posePeeking.
  ///
  /// In en, this message translates to:
  /// **'Peeking'**
  String get posePeeking;

  /// No description provided for @poseReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get poseReading;

  /// No description provided for @poseRelaxing.
  ///
  /// In en, this message translates to:
  /// **'Relaxing'**
  String get poseRelaxing;

  /// No description provided for @poseRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get poseRunning;

  /// No description provided for @poseSleeping.
  ///
  /// In en, this message translates to:
  /// **'Sleeping'**
  String get poseSleeping;

  /// No description provided for @poseStudying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get poseStudying;

  /// No description provided for @poseThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get poseThinking;

  /// No description provided for @poseWaking.
  ///
  /// In en, this message translates to:
  /// **'Waking up'**
  String get poseWaking;

  /// No description provided for @prayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayer;

  /// No description provided for @prayerAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Prayer and location'**
  String get prayerAndLocation;

  /// No description provided for @prayerNeedsPlace.
  ///
  /// In en, this message translates to:
  /// **'Choose your city to see prayer times.'**
  String get prayerNeedsPlace;

  /// No description provided for @prayerReminders.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders'**
  String get prayerReminders;

  /// No description provided for @prayerSoon.
  ///
  /// In en, this message translates to:
  /// **'{s} in {n} minutes'**
  String prayerSoon(String s, int n);

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @privateLog.
  ///
  /// In en, this message translates to:
  /// **'Private prayer log'**
  String get privateLog;

  /// No description provided for @privateLogSub.
  ///
  /// In en, this message translates to:
  /// **'Only you can see it. No points.'**
  String get privateLogSub;

  /// No description provided for @privatePreviews.
  ///
  /// In en, this message translates to:
  /// **'Private previews'**
  String get privatePreviews;

  /// No description provided for @privatePreviewsSub.
  ///
  /// In en, this message translates to:
  /// **'Hide details on the lock screen'**
  String get privatePreviewsSub;

  /// No description provided for @privateToYou.
  ///
  /// In en, this message translates to:
  /// **'Private to you'**
  String get privateToYou;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileAndCompanion.
  ///
  /// In en, this message translates to:
  /// **'Profile and companion'**
  String get profileAndCompanion;

  /// No description provided for @progressSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved, {n} of {m}'**
  String progressSaved(int n, int m);

  /// No description provided for @progressStays.
  ///
  /// In en, this message translates to:
  /// **'Your progress stays the same'**
  String get progressStays;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @qiblaBearing.
  ///
  /// In en, this message translates to:
  /// **'Qibla is at {n}° from north'**
  String qiblaBearing(int n);

  /// No description provided for @quest.
  ///
  /// In en, this message translates to:
  /// **'Quest'**
  String get quest;

  /// No description provided for @questAt.
  ///
  /// In en, this message translates to:
  /// **'{s} at {u}'**
  String questAt(String s, String u);

  /// No description provided for @questDetails.
  ///
  /// In en, this message translates to:
  /// **'Quest details'**
  String get questDetails;

  /// No description provided for @questDoneXp.
  ///
  /// In en, this message translates to:
  /// **'Quest done, +{n} XP'**
  String questDoneXp(int n);

  /// No description provided for @questGone.
  ///
  /// In en, this message translates to:
  /// **'This quest is gone'**
  String get questGone;

  /// No description provided for @questGoneBody.
  ///
  /// In en, this message translates to:
  /// **'It was deleted or moved.'**
  String get questGoneBody;

  /// No description provided for @questReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your quest is waiting.'**
  String get questReminderBody;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add task'**
  String get quickAdd;

  /// No description provided for @quietDay.
  ///
  /// In en, this message translates to:
  /// **'A quiet day'**
  String get quietDay;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietNote.
  ///
  /// In en, this message translates to:
  /// **'Everything except prayer stays silent'**
  String get quietNote;

  /// No description provided for @range.
  ///
  /// In en, this message translates to:
  /// **'{s} to {u}'**
  String range(String s, String u);

  /// No description provided for @rankBright.
  ///
  /// In en, this message translates to:
  /// **'Bright {s}'**
  String rankBright(String s);

  /// No description provided for @rankCurious.
  ///
  /// In en, this message translates to:
  /// **'Curious {s}'**
  String rankCurious(String s);

  /// No description provided for @rankDevoted.
  ///
  /// In en, this message translates to:
  /// **'Devoted {s}'**
  String rankDevoted(String s);

  /// No description provided for @rankGrand.
  ///
  /// In en, this message translates to:
  /// **'Grand {s}'**
  String rankGrand(String s);

  /// No description provided for @rankLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary {s}'**
  String rankLegendary(String s);

  /// No description provided for @rankMaster.
  ///
  /// In en, this message translates to:
  /// **'Master {s}'**
  String rankMaster(String s);

  /// No description provided for @rankMythic.
  ///
  /// In en, this message translates to:
  /// **'Mythic {s}'**
  String rankMythic(String s);

  /// No description provided for @rankN.
  ///
  /// In en, this message translates to:
  /// **'Rank {s}'**
  String rankN(String s);

  /// No description provided for @rankNew.
  ///
  /// In en, this message translates to:
  /// **'New {s}'**
  String rankNew(String s);

  /// No description provided for @rankShort.
  ///
  /// In en, this message translates to:
  /// **'{s} Rank'**
  String rankShort(String s);

  /// No description provided for @rankSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady {s}'**
  String rankSteady(String s);

  /// No description provided for @rare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get rare;

  /// No description provided for @reactWith.
  ///
  /// In en, this message translates to:
  /// **'React with {s}'**
  String reactWith(String s);

  /// No description provided for @readEvents.
  ///
  /// In en, this message translates to:
  /// **'Read events'**
  String get readEvents;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// No description provided for @reflectionReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Two minutes to close the day.'**
  String get reflectionReminderBody;

  /// No description provided for @reflectionTitle.
  ///
  /// In en, this message translates to:
  /// **'How was today?'**
  String get reflectionTitle;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderBeforePrayer.
  ///
  /// In en, this message translates to:
  /// **'Reminder before prayer'**
  String get reminderBeforePrayer;

  /// No description provided for @reminderNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'Reminders need a time.'**
  String get reminderNeedsTime;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersOff;

  /// No description provided for @remindersOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so reminders will not arrive. Tap to fix.'**
  String get remindersOffBanner;

  /// No description provided for @removeNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {s}'**
  String removeNamed(String s);

  /// No description provided for @removeStep.
  ///
  /// In en, this message translates to:
  /// **'Remove step {n}'**
  String removeStep(int n);

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get removed;

  /// No description provided for @renewBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app so the next days can be scheduled.'**
  String get renewBody;

  /// No description provided for @renewTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer alerts need a refresh'**
  String get renewTitle;

  /// No description provided for @reorder.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorder;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatsShort.
  ///
  /// In en, this message translates to:
  /// **'repeats'**
  String get repeatsShort;

  /// No description provided for @replaceBackup.
  ///
  /// In en, this message translates to:
  /// **'Replace it with this phone'**
  String get replaceBackup;

  /// No description provided for @replaceSession.
  ///
  /// In en, this message translates to:
  /// **'Start a new session?'**
  String get replaceSession;

  /// No description provided for @replaceSessionBody.
  ///
  /// In en, this message translates to:
  /// **'The running session will be cancelled.'**
  String get replaceSessionBody;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @restCounts.
  ///
  /// In en, this message translates to:
  /// **'Rest keeps your streak'**
  String get restCounts;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @restLogged.
  ///
  /// In en, this message translates to:
  /// **'Rest day logged. Your streak is safe.'**
  String get restLogged;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Bring in the backup'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Backup brought in'**
  String get restored;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get room;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get saveEntry;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not save. Please try again.'**
  String get saveFailed;

  /// No description provided for @saveQuest.
  ///
  /// In en, this message translates to:
  /// **'Save quest'**
  String get saveQuest;

  /// No description provided for @savedNoReminder.
  ///
  /// In en, this message translates to:
  /// **'Saved. The reminder time has already passed.'**
  String get savedNoReminder;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your work is saved on this phone. Please try again.'**
  String get savedOnPhone;

  /// No description provided for @sayDone.
  ///
  /// In en, this message translates to:
  /// **'Nice work. That one is done.'**
  String get sayDone;

  /// No description provided for @sayEmpty.
  ///
  /// In en, this message translates to:
  /// **'What shall we plan today?'**
  String get sayEmpty;

  /// No description provided for @sayFocus.
  ///
  /// In en, this message translates to:
  /// **'Deep breath. We are focusing.'**
  String get sayFocus;

  /// No description provided for @sayMeal.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your meal. You earned it.'**
  String get sayMeal;

  /// No description provided for @sayMilestone.
  ///
  /// In en, this message translates to:
  /// **'All done. What a day!'**
  String get sayMilestone;

  /// No description provided for @sayMorning.
  ///
  /// In en, this message translates to:
  /// **'Ready for today\'s adventure?'**
  String get sayMorning;

  /// No description provided for @sayMove.
  ///
  /// In en, this message translates to:
  /// **'Moving feels good.'**
  String get sayMove;

  /// No description provided for @sayNight.
  ///
  /// In en, this message translates to:
  /// **'Time to rest. See you tomorrow.'**
  String get sayNight;

  /// No description provided for @sayPending.
  ///
  /// In en, this message translates to:
  /// **'Small steps. Pick one quest.'**
  String get sayPending;

  /// No description provided for @sayPlan.
  ///
  /// In en, this message translates to:
  /// **'Here is the plan for today.'**
  String get sayPlan;

  /// No description provided for @sayReading.
  ///
  /// In en, this message translates to:
  /// **'One more page?'**
  String get sayReading;

  /// No description provided for @saySoon.
  ///
  /// In en, this message translates to:
  /// **'Something starts soon.'**
  String get saySoon;

  /// No description provided for @sayThemeCloud.
  ///
  /// In en, this message translates to:
  /// **'Let\'s make today count.'**
  String get sayThemeCloud;

  /// No description provided for @sayThemeGarden.
  ///
  /// In en, this message translates to:
  /// **'Slow and steady today.'**
  String get sayThemeGarden;

  /// No description provided for @sayThemeNight.
  ///
  /// In en, this message translates to:
  /// **'A calm evening for small quests.'**
  String get sayThemeNight;

  /// No description provided for @sayThemePastel.
  ///
  /// In en, this message translates to:
  /// **'Something good is coming.'**
  String get sayThemePastel;

  /// No description provided for @sayThemeSummit.
  ///
  /// In en, this message translates to:
  /// **'One more step up.'**
  String get sayThemeSummit;

  /// No description provided for @sayThirsty.
  ///
  /// In en, this message translates to:
  /// **'A glass of water would help.'**
  String get sayThirsty;

  /// No description provided for @sayUnlock.
  ///
  /// In en, this message translates to:
  /// **'Something new is yours!'**
  String get sayUnlock;

  /// No description provided for @sayWater.
  ///
  /// In en, this message translates to:
  /// **'Refreshing. Keep going.'**
  String get sayWater;

  /// No description provided for @scenery.
  ///
  /// In en, this message translates to:
  /// **'Scenery'**
  String get scenery;

  /// No description provided for @scenerySub.
  ///
  /// In en, this message translates to:
  /// **'Pick a place without changing colours'**
  String get scenerySub;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @scheduledThrough.
  ///
  /// In en, this message translates to:
  /// **'Scheduled through {s}'**
  String scheduledThrough(String s);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @seeLectures.
  ///
  /// In en, this message translates to:
  /// **'See lectures and meetings next to your quests.'**
  String get seeLectures;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @sessionDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Take a short break.'**
  String get sessionDoneBody;

  /// No description provided for @sessionDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Session finished'**
  String get sessionDoneTitle;

  /// No description provided for @sessionOf.
  ///
  /// In en, this message translates to:
  /// **'Session {n} of {m}'**
  String sessionOf(int n, int m);

  /// No description provided for @sessionsToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {n, plural, =1{1 session} other{{n} sessions}} · {m} minutes'**
  String sessionsToday(int n, int m);

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set location'**
  String get setLocation;

  /// No description provided for @setLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer times need your city'**
  String get setLocationHint;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get shortBreak;

  /// No description provided for @shortMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String shortMin(int n);

  /// No description provided for @showPrayerMarkers.
  ///
  /// In en, this message translates to:
  /// **'Show prayer markers'**
  String get showPrayerMarkers;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get signInAgain;

  /// No description provided for @silent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get silent;

  /// No description provided for @skill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get skill;

  /// No description provided for @skillGrew.
  ///
  /// In en, this message translates to:
  /// **'{s} grew'**
  String skillGrew(String s);

  /// No description provided for @skillTree.
  ///
  /// In en, this message translates to:
  /// **'Skill tree'**
  String get skillTree;

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @skillsGrew.
  ///
  /// In en, this message translates to:
  /// **'Your skills grew'**
  String get skillsGrew;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipOnce.
  ///
  /// In en, this message translates to:
  /// **'Skip this day'**
  String get skipOnce;

  /// No description provided for @skipTonight.
  ///
  /// In en, this message translates to:
  /// **'Skip tonight'**
  String get skipTonight;

  /// No description provided for @sleepNote.
  ///
  /// In en, this message translates to:
  /// **'Your companion wakes and sleeps with you.'**
  String get sleepNote;

  /// No description provided for @sleepTime.
  ///
  /// In en, this message translates to:
  /// **'Sleep time'**
  String get sleepTime;

  /// No description provided for @smallAndSteady.
  ///
  /// In en, this message translates to:
  /// **'Small and steady'**
  String get smallAndSteady;

  /// No description provided for @smallSteps.
  ///
  /// In en, this message translates to:
  /// **'Small steps add up'**
  String get smallSteps;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get snooze;

  /// No description provided for @soc.
  ///
  /// In en, this message translates to:
  /// **'SOC'**
  String get soc;

  /// No description provided for @social.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @socialTree.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get socialTree;

  /// No description provided for @softChime.
  ///
  /// In en, this message translates to:
  /// **'Soft chime'**
  String get softChime;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWrong;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @soundNight.
  ///
  /// In en, this message translates to:
  /// **'Night air'**
  String get soundNight;

  /// No description provided for @soundNote.
  ///
  /// In en, this message translates to:
  /// **'Sounds play while the app is open.'**
  String get soundNote;

  /// No description provided for @soundRain.
  ///
  /// In en, this message translates to:
  /// **'Soft rain'**
  String get soundRain;

  /// No description provided for @spanHourMin.
  ///
  /// In en, this message translates to:
  /// **'{m, plural, =0{{n} h} other{{n} h {m} min}}'**
  String spanHourMin(int n, int m);

  /// No description provided for @spanMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String spanMin(int n);

  /// No description provided for @spirit.
  ///
  /// In en, this message translates to:
  /// **'Spirit'**
  String get spirit;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @standardAlert.
  ///
  /// In en, this message translates to:
  /// **'Phone alert sound'**
  String get standardAlert;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startFailed.
  ///
  /// In en, this message translates to:
  /// **'Solo Quest could not open its data. Nothing was deleted.'**
  String get startFailed;

  /// No description provided for @startFocus.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get startFocus;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @staysList.
  ///
  /// In en, this message translates to:
  /// **'Settings, journal, prayer log and imported calendar events'**
  String get staysList;

  /// No description provided for @staysTitle.
  ///
  /// In en, this message translates to:
  /// **'What stays on this phone'**
  String get staysTitle;

  /// No description provided for @step.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get step;

  /// No description provided for @stepN.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String stepN(int n);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {m}'**
  String stepOf(int n, int m);

  /// No description provided for @stepsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} steps done'**
  String stepsDone(int n, int m);

  /// No description provided for @stepsOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} steps'**
  String stepsOf(int n, int m);

  /// No description provided for @stickerReactions.
  ///
  /// In en, this message translates to:
  /// **'Sticker reactions'**
  String get stickerReactions;

  /// No description provided for @stickerReward.
  ///
  /// In en, this message translates to:
  /// **'{s} sticker'**
  String stickerReward(String s);

  /// No description provided for @stickersUnlocked.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} unlocked by your own progress'**
  String stickersUnlocked(int n, int m);

  /// No description provided for @stillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get stillOpen;

  /// No description provided for @stillTime.
  ///
  /// In en, this message translates to:
  /// **'Still time for this'**
  String get stillTime;

  /// No description provided for @str.
  ///
  /// In en, this message translates to:
  /// **'STR'**
  String get str;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day streak} other{{n} day streak}}'**
  String streakDays(int n);

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @stretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get stretch;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @subtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasks;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncProblem.
  ///
  /// In en, this message translates to:
  /// **'Sync needs attention'**
  String get syncProblem;

  /// No description provided for @syncedAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Synced 1 minute ago} other{Synced {n} minutes ago}}'**
  String syncedAgo(int n);

  /// No description provided for @syncedAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced at {s}'**
  String syncedAt(String s);

  /// No description provided for @syncedNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncedNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncing;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Level up your life, one quest at a time.'**
  String get tagline;

  /// No description provided for @tapToMove.
  ///
  /// In en, this message translates to:
  /// **'Tap to move it'**
  String get tapToMove;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @taskName.
  ///
  /// In en, this message translates to:
  /// **'Task name'**
  String get taskName;

  /// No description provided for @taskNameHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get taskNameHint;

  /// No description provided for @testBody.
  ///
  /// In en, this message translates to:
  /// **'This is how a reminder looks.'**
  String get testBody;

  /// No description provided for @testFailed.
  ///
  /// In en, this message translates to:
  /// **'The test could not be sent. Check notification permission.'**
  String get testFailed;

  /// No description provided for @testReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get testReminder;

  /// No description provided for @testSent.
  ///
  /// In en, this message translates to:
  /// **'Test sent'**
  String get testSent;

  /// No description provided for @testTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder'**
  String get testTitle;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud Quest'**
  String get themeCloud;

  /// No description provided for @themeGarden.
  ///
  /// In en, this message translates to:
  /// **'Quiet Garden'**
  String get themeGarden;

  /// No description provided for @themeNight.
  ///
  /// In en, this message translates to:
  /// **'Violet Night'**
  String get themeNight;

  /// No description provided for @themePastel.
  ///
  /// In en, this message translates to:
  /// **'Pastel Party'**
  String get themePastel;

  /// No description provided for @themeSummit.
  ///
  /// In en, this message translates to:
  /// **'Summit Hero'**
  String get themeSummit;

  /// No description provided for @thisAndFuture.
  ///
  /// In en, this message translates to:
  /// **'This day and later'**
  String get thisAndFuture;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{s} left'**
  String timeLeft(String s);

  /// No description provided for @timesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Times needed'**
  String get timesNeeded;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @titleIs.
  ///
  /// In en, this message translates to:
  /// **'Title: {s}'**
  String titleIs(String s);

  /// No description provided for @toImprove.
  ///
  /// In en, this message translates to:
  /// **'What could go better'**
  String get toImprove;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tomorrowReady.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s first quest is ready'**
  String get tomorrowReady;

  /// No description provided for @topThree.
  ///
  /// In en, this message translates to:
  /// **'Top three'**
  String get topThree;

  /// No description provided for @topThreeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your three most important quests will show here.'**
  String get topThreeEmpty;

  /// No description provided for @topTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Most important for tomorrow'**
  String get topTomorrow;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @trainingReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Starts at {s}'**
  String trainingReminderBody(String s);

  /// No description provided for @treasureChest.
  ///
  /// In en, this message translates to:
  /// **'Treasure chest'**
  String get treasureChest;

  /// No description provided for @treeDone.
  ///
  /// In en, this message translates to:
  /// **'This tree is complete'**
  String get treeDone;

  /// No description provided for @treeDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Every skill here is yours.'**
  String get treeDoneBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @turnUntilUp.
  ///
  /// In en, this message translates to:
  /// **'Turn until the arrow points up'**
  String get turnUntilUp;

  /// No description provided for @typeToDelete.
  ///
  /// In en, this message translates to:
  /// **'Type “{s}” to confirm'**
  String typeToDelete(String s);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoLast.
  ///
  /// In en, this message translates to:
  /// **'Undo last'**
  String get undoLast;

  /// No description provided for @undoNamed.
  ///
  /// In en, this message translates to:
  /// **'Undo {s}'**
  String undoNamed(String s);

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitBefore23.
  ///
  /// In en, this message translates to:
  /// **'Before 23:00'**
  String get unitBefore23;

  /// No description provided for @unitHint.
  ///
  /// In en, this message translates to:
  /// **'pages, minutes, steps'**
  String get unitHint;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// No description provided for @unitPages.
  ///
  /// In en, this message translates to:
  /// **'pages'**
  String get unitPages;

  /// No description provided for @unitSteps.
  ///
  /// In en, this message translates to:
  /// **'steps'**
  String get unitSteps;

  /// No description provided for @unlockCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new unlock} other{{n} new unlocks}}'**
  String unlockCount(int n);

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get unlocked;

  /// No description provided for @unlocksAt.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {s}'**
  String unlocksAt(String s);

  /// No description provided for @unlocksItem.
  ///
  /// In en, this message translates to:
  /// **'Unlocks {s}'**
  String unlocksItem(String s);

  /// No description provided for @unlocksWith.
  ///
  /// In en, this message translates to:
  /// **'Unlock {s} in the skill tree'**
  String unlocksWith(String s);

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get until;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @useGoogles.
  ///
  /// In en, this message translates to:
  /// **'Use Google\'s'**
  String get useGoogles;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @useReaction.
  ///
  /// In en, this message translates to:
  /// **'Use as reaction'**
  String get useReaction;

  /// No description provided for @useWithout.
  ///
  /// In en, this message translates to:
  /// **'Use without an account'**
  String get useWithout;

  /// No description provided for @usesPhoneZone.
  ///
  /// In en, this message translates to:
  /// **'Times use the phone\'s time zone, {s}.'**
  String usesPhoneZone(String s);

  /// No description provided for @vit.
  ///
  /// In en, this message translates to:
  /// **'VIT'**
  String get vit;

  /// No description provided for @vitality.
  ///
  /// In en, this message translates to:
  /// **'Vitality'**
  String get vitality;

  /// No description provided for @wakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake time'**
  String get wakeTime;

  /// No description provided for @wakingUp.
  ///
  /// In en, this message translates to:
  /// **'Waking up your companion...'**
  String get wakingUp;

  /// No description provided for @walk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get walk;

  /// No description provided for @walks.
  ///
  /// In en, this message translates to:
  /// **'Walks'**
  String get walks;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Bring in a saved copy'**
  String get importData;

  /// No description provided for @importBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a file made with Export my data. It is added to what is already here. Nothing is removed.'**
  String get importBody;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Saved copy brought in'**
  String get importDone;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read. Nothing was changed.'**
  String get importFailed;

  /// No description provided for @how2SubWeb.
  ///
  /// In en, this message translates to:
  /// **'Prayer times for your city'**
  String get how2SubWeb;

  /// No description provided for @webLimits.
  ///
  /// In en, this message translates to:
  /// **'This version cannot send reminders or use Google backup. Your data stays in this app on this phone, so save a copy with Settings, Export my data.'**
  String get webLimits;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @waterAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {n} ml'**
  String waterAdded(int n);

  /// No description provided for @waterDays.
  ///
  /// In en, this message translates to:
  /// **'Water days'**
  String get waterDays;

  /// No description provided for @waterOf.
  ///
  /// In en, this message translates to:
  /// **'{s} of {u}'**
  String waterOf(String s, String u);

  /// No description provided for @waterReminderBody.
  ///
  /// In en, this message translates to:
  /// **'A glass now keeps you going.'**
  String get waterReminderBody;

  /// No description provided for @waterReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for water'**
  String get waterReminderTitle;

  /// No description provided for @wearTitle.
  ///
  /// In en, this message translates to:
  /// **'Wear the new title'**
  String get wearTitle;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @weekdays.
  ///
  /// In en, this message translates to:
  /// **'Monday to Friday'**
  String get weekdays;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @weeklyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Weekly challenge'**
  String get weeklyChallenge;

  /// No description provided for @weeklyQuests.
  ///
  /// In en, this message translates to:
  /// **'Weekly quests'**
  String get weeklyQuests;

  /// No description provided for @weeklyStats.
  ///
  /// In en, this message translates to:
  /// **'Weekly statistics'**
  String get weeklyStats;

  /// No description provided for @weeklyStatsSub.
  ///
  /// In en, this message translates to:
  /// **'XP, focus and where time went'**
  String get weeklyStatsSub;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your day, keep your prayers, study, train and rest. I will keep you company.'**
  String get welcomeBody;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day is an adventure'**
  String get welcomeTitle;

  /// No description provided for @wentWell.
  ///
  /// In en, this message translates to:
  /// **'What went well'**
  String get wentWell;

  /// No description provided for @whatToSync.
  ///
  /// In en, this message translates to:
  /// **'What to sync'**
  String get whatToSync;

  /// No description provided for @whereTime.
  ///
  /// In en, this message translates to:
  /// **'Where your time went'**
  String get whereTime;

  /// No description provided for @whoCreativity.
  ///
  /// In en, this message translates to:
  /// **'Maker'**
  String get whoCreativity;

  /// No description provided for @whoDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Keeper'**
  String get whoDiscipline;

  /// No description provided for @whoFocus.
  ///
  /// In en, this message translates to:
  /// **'Thinker'**
  String get whoFocus;

  /// No description provided for @whoIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Scholar'**
  String get whoIntelligence;

  /// No description provided for @whoSocial.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get whoSocial;

  /// No description provided for @whoStrength.
  ///
  /// In en, this message translates to:
  /// **'Fighter'**
  String get whoStrength;

  /// No description provided for @whoVitality.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get whoVitality;

  /// No description provided for @widgetRefresh.
  ///
  /// In en, this message translates to:
  /// **'Your phone decides how often widgets refresh.'**
  String get widgetRefresh;

  /// No description provided for @workOffline.
  ///
  /// In en, this message translates to:
  /// **'Work offline'**
  String get workOffline;

  /// No description provided for @workoutHint.
  ///
  /// In en, this message translates to:
  /// **'Push day, long walk'**
  String get workoutHint;

  /// No description provided for @workoutLogged.
  ///
  /// In en, this message translates to:
  /// **'Workout logged'**
  String get workoutLogged;

  /// No description provided for @writeHere.
  ///
  /// In en, this message translates to:
  /// **'Write freely. Nobody else reads this.'**
  String get writeHere;

  /// No description provided for @writeReflection.
  ///
  /// In en, this message translates to:
  /// **'Write a reflection'**
  String get writeReflection;

  /// No description provided for @xpByDay.
  ///
  /// In en, this message translates to:
  /// **'XP by day'**
  String get xpByDay;

  /// No description provided for @xpOf.
  ///
  /// In en, this message translates to:
  /// **'{s} of {u} XP'**
  String xpOf(String s, String u);

  /// No description provided for @xpToLevel.
  ///
  /// In en, this message translates to:
  /// **'{n} XP to level {m}'**
  String xpToLevel(int n, int m);

  /// No description provided for @xpToday.
  ///
  /// In en, this message translates to:
  /// **'XP today'**
  String get xpToday;

  /// No description provided for @youChoose.
  ///
  /// In en, this message translates to:
  /// **'You choose what reaches you'**
  String get youChoose;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourStickers.
  ///
  /// In en, this message translates to:
  /// **'Your stickers'**
  String get yourStickers;

  /// No description provided for @zeroMin.
  ///
  /// In en, this message translates to:
  /// **'0 min'**
  String get zeroMin;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @emails.
  ///
  /// In en, this message translates to:
  /// **'Emails'**
  String get emails;

  /// No description provided for @emailsSub.
  ///
  /// In en, this message translates to:
  /// **'Your record and reminders, sent to your inbox'**
  String get emailsSub;

  /// No description provided for @emailRecord.
  ///
  /// In en, this message translates to:
  /// **'What you achieved'**
  String get emailRecord;

  /// No description provided for @emailRecordNote.
  ///
  /// In en, this message translates to:
  /// **'Sent at 08:00 the next morning, only when there is something to show.'**
  String get emailRecordNote;

  /// No description provided for @emailReminders.
  ///
  /// In en, this message translates to:
  /// **'Email reminders'**
  String get emailReminders;

  /// No description provided for @emailRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Quests, habits and training, at the times you set'**
  String get emailRemindersSub;

  /// No description provided for @emailsTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {s}'**
  String emailsTo(String s);

  /// No description provided for @emailsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Turning one on asks you to sign in with Google.'**
  String get emailsSignIn;

  /// No description provided for @emailsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Waiting emails are kept online until they are sent. Prayer and journal are never included.'**
  String get emailsPrivacy;

  /// No description provided for @emailsDelay.
  ///
  /// In en, this message translates to:
  /// **'Emails can arrive a few minutes late, up to 10 a day. On busy days some may not be sent, so keep notifications on for anything important. Changes count once this phone is online.'**
  String get emailsDelay;

  /// No description provided for @emailsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Emails are not set up in this build. Notifications on this phone still work.'**
  String get emailsNotConfigured;

  /// No description provided for @emailsFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get emailsFailed;

  /// No description provided for @mailDaySubject.
  ///
  /// In en, this message translates to:
  /// **'Your day: {s}'**
  String mailDaySubject(String s);

  /// No description provided for @mailWeekSubject.
  ///
  /// In en, this message translates to:
  /// **'Your week: {s} to {u}'**
  String mailWeekSubject(String s, String u);

  /// No description provided for @mailXp.
  ///
  /// In en, this message translates to:
  /// **'XP earned: {n}'**
  String mailXp(int n);

  /// No description provided for @mailQuests.
  ///
  /// In en, this message translates to:
  /// **'Quests finished: {n}'**
  String mailQuests(int n);

  /// No description provided for @mailWater.
  ///
  /// In en, this message translates to:
  /// **'Water: {s} L'**
  String mailWater(String s);

  /// No description provided for @mailFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes: {n}'**
  String mailFocus(int n);

  /// No description provided for @mailTraining.
  ///
  /// In en, this message translates to:
  /// **'Training minutes: {n}'**
  String mailTraining(int n);

  /// No description provided for @mailBadges.
  ///
  /// In en, this message translates to:
  /// **'New badges: {s}'**
  String mailBadges(String s);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
