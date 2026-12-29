import 'package:geolocator/geolocator.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/prayer.dart';

enum LocationProblem { off, denied, blocked, failed }

/// One foreground fix, coarse is enough. Never asks for background access.
Future<(Place?, LocationProblem?)> locate(String here) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return (null, LocationProblem.off);
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) return (null, LocationProblem.blocked);
    if (p == LocationPermission.denied) return (null, LocationProblem.denied);
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
    );
    return (placeAt(pos.latitude, pos.longitude, here, tz.local.name), null);
  } catch (_) {
    return (null, LocationProblem.failed);
  }
}

/// Names a fix after a listed city within 30 km, else [here]. The coordinates
/// and the device's own zone are always the real ones.
Place placeAt(double lat, double lng, String here, String zone) {
  final near = cities.where((c) => Geolocator.distanceBetween(lat, lng, c.lat, c.lng) < 30000).firstOrNull;
  return Place(near?.name ?? here, lat, lng, zone, auto: true);
}
