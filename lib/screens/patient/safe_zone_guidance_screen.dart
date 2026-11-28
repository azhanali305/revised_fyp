import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:fyp_revised/models/safe_zone_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Full-screen "walk this way" guidance back to a safe zone's return point.
///
/// Fully offline: uses only GPS + the compass sensor + the coordinates
/// already stored in Hive. Shows one big arrow and one big distance.
class SafeZoneGuidanceScreen extends StatefulWidget {
  final SafeZoneModel zone;

  /// Used when this screen is the app's first/only route (cold start from a
  /// notification), so there is nothing to pop back to. Return the screen
  /// the app would normally show, e.g. `(_) => const SplashScreen()`.
  final WidgetBuilder? afterDone;

  const SafeZoneGuidanceScreen({super.key, required this.zone, this.afterDone});

  @override
  State<SafeZoneGuidanceScreen> createState() => _SafeZoneGuidanceScreenState();
}

class _SafeZoneGuidanceScreenState extends State<SafeZoneGuidanceScreen> {
  // Phone GPS is usually 5-10 m accurate, so a tighter radius may never hit.
  static const double _arrivalMeters = 12;
  static const double _almostThereMeters = 30;
  static const double _movingSpeed = 1.0; // m/s, above this trust GPS heading

  StreamSubscription<Position>? _posSub;
  StreamSubscription<CompassEvent>? _compassSub;
  Timer? _closeTimer;

  Position? _pos;
  double? _compassHeading; // degrees, 0-360
  double _distance = double.nan;
  double _maxDistance = 1;
  bool _needsMovement = false;
  bool _arrived = false;

  // Low-pass filter on the arrow angle (kept as sin/cos so 359 -> 1 is smooth)
  double _sx = 0;
  double _sy = 0;
  bool _hasAngle = false;
  double _angle = 0; // radians, 0 = arrow points up

  double get _arrival => math.min(_arrivalMeters, widget.zone.radiusMeters);

  bool get _isUrdu => Localizations.localeOf(context).languageCode == 'ur';

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _startSensors();
  }

  Future<void> _startSensors() async {
    _compassSub = FlutterCompass.events?.listen((e) {
      _compassHeading = e.heading;
      _update();
    });

    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && _pos == null) {
        _pos = last;
        _update();
      }
    } catch (_) {}

    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 3,
      ),
    ).listen((p) {
      _pos = p;
      _update();
    });
  }

  void _update() {
    final p = _pos;
    if (p == null || _arrived || !mounted) return;

    final z = widget.zone;
    final dist = Geolocator.distanceBetween(
        p.latitude, p.longitude, z.targetLat, z.targetLng);

    if (dist <= _arrival) {
      _onArrived();
      return;
    }

    final bearing = Geolocator.bearingBetween(
        p.latitude, p.longitude, z.targetLat, z.targetLng);

    // While walking, GPS course is more stable than the compass.
    double? heading;
    if (p.speed > _movingSpeed && p.heading >= 0) {
      heading = p.heading;
    } else if (_compassHeading != null) {
      heading = _compassHeading;
    }

    setState(() {
      _distance = dist;
      _maxDistance = math.max(_maxDistance, dist);
      if (heading == null) {
        _needsMovement = true;
      } else {
        _needsMovement = false;
        final target = (bearing - heading) * math.pi / 180;
        if (!_hasAngle) {
          _sx = math.sin(target);
          _sy = math.cos(target);
          _hasAngle = true;
        } else {
          _sx = _sx * 0.75 + math.sin(target) * 0.25;
          _sy = _sy * 0.75 + math.cos(target) * 0.25;
        }
        _angle = math.atan2(_sx, _sy);
      }
    });
  }

  void _onArrived() {
    _posSub?.cancel();
    _compassSub?.cancel();
    setState(() => _arrived = true);
    _closeTimer = Timer(const Duration(seconds: 4), _finish);
  }

  void _finish() {
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else if (widget.afterDone != null) {
      nav.pushReplacement(MaterialPageRoute(builder: widget.afterDone!));
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _compassSub?.cancel();
    _closeTimer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  String _formatDistance(double m) {
    if (m.isNaN) return '--';
    if (m >= 1000) return '${(m / 1000).toStringAsFixed(1)} km';
    return '${m.round()} m';
  }

  @override
  Widget build(BuildContext context) {
    final ur = _isUrdu;
    final label = widget.zone.targetLabel;

    // Orange when far, green when close.
    final progress = _distance.isNaN
        ? 0.0
        : (1 - (_distance / _maxDistance)).clamp(0.0, 1.0);
    final bg = _arrived
        ? Colors.green.shade700
        : Color.lerp(Colors.deepOrange.shade700, Colors.green.shade700, progress)!;

    String hint;
    if (_arrived) {
      hint = ur ? 'آپ گھر پہنچ گئے ہیں' : 'You are home';
    } else if (_distance.isNaN) {
      hint = ur ? 'لوکیشن تلاش کی جا رہی ہے…' : 'Finding your location…';
    } else if (_needsMovement) {
      hint = ur
          ? 'چند قدم چلیں تاکہ سمت معلوم ہو سکے'
          : 'Walk a few steps so I can find the direction';
    } else if (_distance < _almostThereMeters) {
      hint = ur ? 'تقریباً پہنچ گئے' : 'Almost there';
    } else {
      hint = ur ? 'تیر کی سمت میں چلیں' : 'Walk toward the arrow';
    }

    return PopScope(
      // No way back into the app until the patient arrives; the caregiver
      // can long-press the small X in the corner to leave.
      canPop: false,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onLongPress: _finish,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Icons.close, color: Colors.white38, size: 22),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      _arrived
                          ? label
                          : (ur ? 'چلیں، $label چلتے ہیں' : "Let's go to $label"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (_arrived)
                      const Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 200)
                    else ...[
                      Container(
                        width: 260,
                        height: 260,
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: _needsMovement || _distance.isNaN
                            ? const Icon(Icons.directions_walk_rounded,
                                color: Colors.white, size: 140)
                            : Transform.rotate(
                                angle: _angle,
                                child: const Icon(Icons.navigation_rounded,
                                    color: Colors.white, size: 200),
                              ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _formatDistance(_distance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      hint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                    ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}