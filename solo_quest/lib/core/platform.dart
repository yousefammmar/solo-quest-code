import 'package:flutter/foundation.dart';

/// Unlike dart:io's Platform, these are safe in a browser.
final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// The home-screen version runs in the browser, which offers no scheduled
/// alerts, no widgets and no compass, and has no Google sign-in set up.
const fullApp = !kIsWeb;
