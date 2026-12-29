import 'dart:convert';

import '../domain/prayer.dart';
import '../motion/pacer.dart';
import 'db.dart';

/// Preferences as one immutable JSON map with typed getters.
class AppSettings {
  const AppSettings([this._m = const {}]);
  final Map<String, Object?> _m;

  T _g<T>(String k, T d) => _m[k] is T ? _m[k] as T : d;
  AppSettings put(Map<String, Object?> changes) => AppSettings({..._m, ...changes});
  Map<String, Object?> toJson() => _m;

  bool get onboarded => _g('onboarded', false);
  int get setupStep => _g('setupStep', 0);
  String get name => _g('name', '');
  int get wake => _g('wake', 5 * 60 + 45);
  int get sleep => _g('sleep', 23 * 60);
  String get grow => _g('grow', 'study');

  String get companion => _g('companion', 'personal');
  String get theme => _g('theme', 'cloud');
  String? get scenery => _g<String?>('scenery', null);
  String get outfit => _g('outfit', 'everyday');
  List<String> get equipped => (_g<List>('equipped', const [])).cast<String>();
  String? get title => _g<String?>('title', null);
  bool get followTime => _g('followTime', false);

  /// system | light | dark
  String get brightness => _g('brightness', 'light');
  String? get locale => _g<String?>('locale', null);
  bool get reduceMotion => _g('reduceMotion', false);
  bool get batterySaver => _g('batterySaver', false);
  bool get haptics => _g('haptics', true);
  MotionMode get motion => reduceMotion
      ? MotionMode.reduced
      : batterySaver
      ? MotionMode.saver
      : MotionMode.balanced;

  Place? get place => _m['place'] is Map ? Place.fromJson(_m['place'] as Map) : null;
  String get method => _g('method', 'jordan');
  bool get hanafi => _g('hanafi', false);
  String get latitudeRule => _g('latitudeRule', 'middleOfTheNight');
  int get hijriAdjust => _g('hijriAdjust', 0);
  Map<String, int> get offsets => (_g<Map>('offsets', const {})).cast<String, int>();
  PrayerConfig? get prayer => place == null
      ? null
      : PrayerConfig(place: place!, method: method, hanafi: hanafi, latitudeRule: latitudeRule, offsets: offsets);

  /// off | silent | sound
  String prayerAlert(String p) => _g('alert.$p', 'sound');
  int prayerAdvance(String p) => _g('advance.$p', _g('advance', 0));

  /// chime | system | own
  String get adhanSound => _g('adhanSound', 'chime');
  String? get ownAdhan => _g<String?>('ownAdhan', null);
  bool get prayerLog => _g('prayerLog', false);

  bool get remindPrayer => _g('remindPrayer', true);
  bool get remindQuests => _g('remindQuests', true);
  bool get remindWater => _g('remindWater', false);
  bool get remindHabits => _g('remindHabits', true);
  bool get remindTraining => _g('remindTraining', true);
  bool get remindReflection => _g('remindReflection', false);
  int get reflectionAt => _g('reflectionAt', 21 * 60 + 30);
  bool get privatePreviews => _g('privatePreviews', false);
  bool get quiet => _g('quiet', true);
  int get quietFrom => _g('quietFrom', sleep);
  int get quietTo => _g('quietTo', wake);

  int get waterGoal => _g('waterGoal', 2500);
  int get glass => _g('glass', 250);
  int get waterEvery => _g('waterEvery', 120);
  int get waterFrom => _g('waterFrom', 9 * 60);
  int get waterTo => _g('waterTo', 21 * 60);
  int get trainingGoal => _g('trainingGoal', 40);

  int get focusMinutes => _g('focusMinutes', 25);
  String get room => _g('room', 'night');
  String get sound => _g('sound', 'none');

  int get seenLevel => _g('seenLevel', 1);
  String? get morningSeen => _g<String?>('morningSeen', null);

  String? get googleAccount => _g<String?>('googleAccount', null);
  String? get googleEmail => _g<String?>('googleEmail', null);
  bool get calRead => _g('calRead', true);
  bool get calExport => _g('calExport', false);
  bool get calPrayer => _g('calPrayer', true);
  int? get lastSync => _g<int?>('lastSync', null);
  String? get lastSyncError => _g<String?>('lastSyncError', null);
  int? get lastBackup => _g<int?>('lastBackup', null);

  /// off | daily | weekly
  String get mailRecord => _g('mailRecord', 'off');
  bool get mailReminders => _g('mailReminders', false);
  bool get mailOn => mailReminders || mailRecord != 'off';

  /// The signed-in address, shown only. The server looks it up itself.
  String? get mailTo => _g<String?>('mailTo', null);

  static Future<AppSettings> load(AppDb db) async {
    final s = await db.setting('app');
    return AppSettings(s == null ? const {} : (jsonDecode(s) as Map).cast<String, Object?>());
  }

  Future<void> save(AppDb db) => db.setSetting('app', jsonEncode(_m));
}
