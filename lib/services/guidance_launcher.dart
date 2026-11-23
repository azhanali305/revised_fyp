import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fyp_revised/models/safe_zone_model.dart';
import 'package:fyp_revised/screens/patient/safe_zone_guidance_screen.dart';
import 'package:fyp_revised/services/patient_data_service.dart';
import 'package:geolocator/geolocator.dart';

/// Opens the guidance screen from the three places it can start:
///  1. the background service tells the running app a zone was left
///     (`guide_start` event),
///  2. the patient taps the "left the safe zone" notification
///     (payload `guide:<zoneId>`), including a cold start, and
///  3. a "Take me home" button on the patient home screen.
class GuidanceLauncher {
  static const payloadPrefix = 'guide:';

  static GlobalKey<NavigatorState>? _navKey;
  static StreamSubscription? _sub;
  static bool _showing = false;

  /// Call once in main() after the background service is configured.
  static void init(GlobalKey<NavigatorState> navigatorKey) {
    _navKey = navigatorKey;
    _sub?.cancel();
    _sub = FlutterBackgroundService().on('guide_start').listen((event) {
      final id = event?['zoneId'] as String?;
      if (id != null) openForZoneId(id);
    });
  }

  static String payloadFor(String zoneId) => '$payloadPrefix$zoneId';

  static String? zoneIdFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(payloadPrefix)) return null;
    return payload.substring(payloadPrefix.length);
  }

  static SafeZoneModel? _findZone(String zoneId) {
    final patientId = PatientDataService.getActivePatientId();
    if (patientId == null) return null;
    for (final z in PatientDataService.getSafeZones(patientId)) {
      if (z.id == zoneId) return z;
    }
    return null;
  }

  /// If the app was cold-started by tapping the guidance notification,
  /// returns that zone (call before runApp, like the routine launch payload).
  static Future<SafeZoneModel?> launchZone() async {
    final details =
        await FlutterLocalNotificationsPlugin().getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    final id =
        zoneIdFromPayload(details!.notificationResponse?.payload);
    return id == null ? null : _findZone(id);
  }

  /// Hook for notification taps while the app is running. Call this from the
  /// onDidReceiveNotificationResponse callback of whichever service owns it.
  /// Returns true if the payload was a guidance payload.
  static bool handlePayload(String? payload) {
    final id = zoneIdFromPayload(payload);
    if (id == null) return false;
    openForZoneId(id);
    return true;
  }

  static void openForZoneId(String zoneId) {
    final zone = _findZone(zoneId);
    if (zone != null) openForZone(zone);
  }

  static void openForZone(SafeZoneModel zone) {
    final nav = _navKey?.currentState;
    if (nav == null || _showing) return;
    _showing = true;
    nav
        .push(MaterialPageRoute(
            builder: (_) => SafeZoneGuidanceScreen(zone: zone)))
        .whenComplete(() => _showing = false);
  }

  /// For a "Take me home" button: picks the nearest zone that has a return
  /// point (or any zone if none do). Returns false if there are no zones.
  static Future<bool> openFromButton() async {
    final patientId = PatientDataService.getActivePatientId();
    if (patientId == null) return false;
    final zones = PatientDataService.getSafeZones(patientId);
    if (zones.isEmpty) return false;

    Position? pos;
    try {
      pos = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );
    } catch (_) {}

    var candidates = zones.where((z) => z.hasReturnPoint).toList();
    if (candidates.isEmpty) candidates = zones;

    SafeZoneModel best = candidates.first;
    if (pos != null) {
      double bestDist = double.infinity;
      for (final z in candidates) {
        final d = Geolocator.distanceBetween(
            pos.latitude, pos.longitude, z.targetLat, z.targetLng);
        if (d < bestDist) {
          bestDist = d;
          best = z;
        }
      }
    }
    openForZone(best);
    return true;
  }
}