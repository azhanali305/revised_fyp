import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../models/safe_zone_model.dart';


enum ZoneStatus { inside, outside }

class ZoneStatusUpdate {
  final Position position;
  final SafeZoneModel? currentZone;
  final ZoneStatus status;

  ZoneStatusUpdate({
    required this.position,
    required this.currentZone,
    required this.status,
  });
}

class SafeZoneLocationService {
  static StreamSubscription<Position>? _sub;
  static final Map<String, bool> _wasInsideZone = {};
  static const double _exitBufferMeters = 20;

  static final StreamController<ZoneStatusUpdate> _controller =
      StreamController<ZoneStatusUpdate>.broadcast();

  static Stream<ZoneStatusUpdate> get updates => _controller.stream;


  static Future<bool> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      return false;
    }

    if (permission == LocationPermission.whileInUse) {
      permission = await Geolocator.requestPermission();
    }

    return true;
  }

  static Future<bool> hasAlwaysPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always;
  }

  static Future<void> start({
    required String patientId,
    required List<SafeZoneModel> Function() zonesProvider,
  }) async {
    await stop();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 15,
    );

    _sub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((position) => _onPosition(position, zonesProvider()));
  }

  static Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _wasInsideZone.clear();
  }

  static void _onPosition(Position position, List<SafeZoneModel> zones) {
    SafeZoneModel? currentZone;

    for (final zone in zones) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        zone.latitude,
        zone.longitude,
      );

      final wasInside = _wasInsideZone[zone.id] ?? false;
      final isInside = wasInside
          ? distance <= zone.radiusMeters + _exitBufferMeters
          : distance <= zone.radiusMeters;

      if (wasInside && !isInside) {
        
      } else if (!wasInside && isInside) {

      }
      _wasInsideZone[zone.id] = isInside;

      if (isInside) currentZone = zone;
    }

    _controller.add(ZoneStatusUpdate(
      position: position,
      currentZone: currentZone,
      status: currentZone != null ? ZoneStatus.inside : ZoneStatus.outside,
    ));
  }
}