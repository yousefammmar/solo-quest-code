import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Values come from `--dart-define-from-file=config/google.json`. None of
/// them is a secret; client secrets and service keys never belong here.
abstract final class GoogleConfig {
  static const iosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static const fbApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const fbProject = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const fbSender = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const fbAndroidApp = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  static const fbIosApp = String.fromEnvironment('FIREBASE_IOS_APP_ID');

  static const signIn = serverClientId != '';
  static const backup = signIn && fbApiKey != '' && fbProject != '';

  /// Set only when the sending script is in use (docs/SETUP.md).
  static const email = backup && String.fromEnvironment('FIREBASE_EMAIL') == 'true';
}

const readScopes = [
  'https://www.googleapis.com/auth/calendar.calendarlist.readonly',
  'https://www.googleapis.com/auth/calendar.events.readonly',
];

/// Grants access only to calendars this app created.
const writeScopes = ['https://www.googleapis.com/auth/calendar.app.created'];

class NeedsConsent implements Exception {}

/// Identity and calendar consent are asked for separately.
class GoogleAuth {
  GoogleSignInAccount? _account;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await GoogleSignIn.instance.initialize(
      clientId: GoogleConfig.iosClientId.isEmpty ? null : GoogleConfig.iosClientId,
      serverClientId: GoogleConfig.serverClientId,
    );
    _ready = true;
  }

  Future<GoogleSignInAccount> signIn() async {
    if (!GoogleConfig.signIn) throw StateError('Google sign-in is not configured in this build');
    await _init();
    return _account = await GoogleSignIn.instance.authenticate();
  }

  Future<GoogleSignInAccount?> restore() async {
    if (!GoogleConfig.signIn) return null;
    if (_account != null) return _account;
    await _init();
    return _account = await GoogleSignIn.instance.attemptLightweightAuthentication();
  }

  /// Token for [scopes]. Shows the consent sheet only when [ask] is set.
  Future<String> token(List<String> scopes, {bool ask = false, String? expired}) async {
    final a = await restore();
    if (a == null) throw NeedsConsent();
    final c = a.authorizationClient;
    if (expired != null) await c.clearAuthorizationToken(accessToken: expired);
    final t = await c.authorizationForScopes(scopes) ?? (ask ? await c.authorizeScopes(scopes) : null);
    if (t == null) throw NeedsConsent();
    return t.accessToken;
  }

  Future<void> revokeCalendar() async {
    await _init();
    await GoogleSignIn.instance.disconnect();
    _account = null;
  }

  Future<void> signOut() async {
    if (_ready) await GoogleSignIn.instance.signOut();
    _account = null;
  }

  // --- Firebase identity for backup -----------------------------------------

  Future<void> firebaseInit({required bool ios}) async {
    if (!GoogleConfig.backup || Firebase.apps.isNotEmpty) return;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: GoogleConfig.fbApiKey,
        appId: ios ? GoogleConfig.fbIosApp : GoogleConfig.fbAndroidApp,
        messagingSenderId: GoogleConfig.fbSender,
        projectId: GoogleConfig.fbProject,
      ),
    );
  }

  Future<String> firebaseUid() async {
    final cur = fb.FirebaseAuth.instance.currentUser;
    if (cur != null) return cur.uid;
    final a = await restore() ?? await signIn();
    final cred = await fb.FirebaseAuth.instance.signInWithCredential(
      fb.GoogleAuthProvider.credential(idToken: a.authentication.idToken),
    );
    return cred.user!.uid;
  }

  /// The signed-in account without ever showing a sign-in sheet.
  Future<({String uid, String? email})?> firebaseUser({required bool ios}) async {
    await firebaseInit(ios: ios);
    if (Firebase.apps.isEmpty) return null;
    final u = fb.FirebaseAuth.instance.currentUser;
    return u == null ? null : (uid: u.uid, email: u.email);
  }

  Future<void> firebaseSignOut() async {
    if (Firebase.apps.isNotEmpty) await fb.FirebaseAuth.instance.signOut();
  }

  Future<void> deleteFirebaseUser() async {
    final a = await signIn(); // recent login is required for deletion
    final u = fb.FirebaseAuth.instance.currentUser;
    await u?.reauthenticateWithCredential(fb.GoogleAuthProvider.credential(idToken: a.authentication.idToken));
    await u?.delete();
  }
}
