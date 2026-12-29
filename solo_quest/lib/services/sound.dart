import 'package:audioplayers/audioplayers.dart';

/// Focus ambience and in-app Adhan playback. Foreground only.
class Sounds {
  AudioPlayer? _loop, _once;
  String _now = 'none';

  Future<void> ambience(String name) async {
    if (name == _now) return;
    _now = name;
    await _loop?.stop();
    if (name == 'none') return;
    final p = _loop ??= AudioPlayer();
    await p.setReleaseMode(ReleaseMode.loop);
    await p.play(AssetSource('sounds/$name.wav'), volume: .5);
  }

  Future<void> preview({String? file}) async {
    final p = _once ??= AudioPlayer();
    await p.stop();
    await p.play(file == null ? AssetSource('sounds/soft_chime.wav') : DeviceFileSource(file));
  }

  Future<void> stopPreview() async => _once?.stop();

  void dispose() {
    _loop?.dispose();
    _once?.dispose();
  }
}
