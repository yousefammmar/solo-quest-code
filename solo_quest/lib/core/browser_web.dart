import 'dart:js_interop';

@JS('soloQuest.bottom')
external JSNumber _bottom();
@JS('soloQuest.color')
external void _color(JSString hex);

/// Height of the iPhone's bottom bar, which Flutter does not report in a browser.
double browserBottom() => _bottom().toDartDouble;

/// Paints what is outside the app, such as the strip behind the clock.
void browserColor(int rgb) => _color('#${(rgb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}'.toJS);
