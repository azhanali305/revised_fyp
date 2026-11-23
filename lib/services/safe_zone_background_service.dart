import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:fyp_revised/models/safe_zone_model.dart';
import '../hive_registrar.g.dart';
import 'patient_data_service.dart';

const _fgChannelId = 'safe_zone_tracking_service';
const _fgChannelName = 'Safe Zone Tracking';
const _fgNotificationId = 9001;

const _alertChannelId = 'safe_zone_channel';
const _alertChannelName = 'Safe Zone Alerts';
const _alertChannelDesc = 'Alerts when leaving or returning to a safe zone';

// Guidance alert: high-priority + full-screen intent so the guidance screen
// can open by itself, even on the lock screen.
const _guideChannelId = 'safe_zone_guidance_channel';
const _guideChannelName = 'Safe Zone Guidance';
const _guideChannelDesc = 'Guides you back after leaving a safe zone';
// Must match GuidanceLauncher.payloadPrefix.
const _guidePayloadPrefix = 'guide:';

Future<void> initializeSafeZoneBackgroundService() async {
  final service = FlutterBackgroundService();

  const channel = AndroidNotificationChannel(
    _fgChannelId,
    _fgChannelName,
    description: 'Keeps safe-zone tracking running in the background',
    importance: Importance.low,
  );
  final setupPlugin = FlutterLocalNotificationsPlugin();
  await setupPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: _onServiceStart,
      autoStart: false,
      autoStartOnBoot: true,
      isForegroundMode: true,
      notificationChannelId: _fgChannelId,
      initialNotificationTitle: 'Location sharing active',
      initialNotificationContent: 'Keeping you safe while the app is closed.',
      foregroundServiceNotificationId: _fgNotificationId,
      foregroundServiceTypes: const [AndroidForegroundType.location],
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: _onServiceStart,
      onBackground: _onIosBackground,
    ),
  );
}

Future<void> startSafeZoneBackgroundService() async {
  final service = FlutterBackgroundService();
  if (!await service.isRunning()) {
    await service.startService();
  }
}

Future<void> stopSafeZoneBackgroundService() async {
  final service = FlutterBackgroundService();
  service.invoke('stop');
}

@pragma('vm:entry-point')
bool _onIosBackground(ServiceInstance service) => true;

@pragma('vm:entry-point')
void _onServiceStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  await Hive.initFlutter();
  Hive.registerAdapters();
  await Hive.openBox(PatientDataService.patientBoxName);
  await PatientDataService.init();

  final notifPlugin = FlutterLocalNotificationsPlugin();
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  await notifPlugin.initialize(
    const InitializationSettings(android: androidInit),
  );

  service.on('stop').listen((event) {
    service.stopSelf();
  });

  final Map<String, bool> wasInside = {};
  const exitBufferMeters = 10.0;

  StreamSubscription<Position>? sub;
  sub = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    ),
  ).listen((position) async {
    try {
      await _handlePosition(service, notifPlugin, position, wasInside, exitBufferMeters);
    } catch (e, st) {
      debugPrint('safe_zone_background_service position handling error: $e\n$st');
    }
  });
}

Future<void> _handlePosition(
  ServiceInstance service,
  FlutterLocalNotificationsPlugin notifPlugin,
  Position position,
  Map<String, bool> wasInside,
  double exitBufferMeters,
) async {
    final patientId = PatientDataService.getActivePatientId();
    if (patientId == null) return;
    final zones = PatientDataService.getSafeZones(patientId);

    String? currentZoneName;
    SafeZoneModel? exitedZone;

    for (final zone in zones) {
      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        zone.latitude,
        zone.longitude,
      );

      final was = wasInside[zone.id] ?? false;
      final isInside = was
          ? distance <= zone.radiusMeters + exitBufferMeters
          : distance <= zone.radiusMeters;

      if (was && !isInside) {
        exitedZone = zone;
      } else if (!was && isInside) {
        await _showAlert(
          notifPlugin,
          id: (zone.id.hashCode & 0x7FFFFFFF) + 1,
          title: 'Back at ${zone.name}',
          body: "You're back at ${zone.name}.",
        );
      }
      wasInside[zone.id] = isInside;
      if (isInside) currentZoneName = zone.name;
    }

    // Left a zone. Only start guidance if the patient is now outside ALL
    // zones; if they walked straight into another zone they are still safe.
    if (exitedZone != null) {
      if (currentZoneName == null) {
        await _showGuidanceAlert(notifPlugin, exitedZone);
        // If the app UI is alive it opens the guidance screen right away.
        service.invoke('guide_start', {'zoneId': exitedZone.id});
      } else {
        await _showAlert(
          notifPlugin,
          id: exitedZone.id.hashCode & 0x7FFFFFFF,
          title: 'Leaving ${exitedZone.name}',
          body: 'You are moving away from ${exitedZone.name}. Stay safe!',
        );
      }
    }

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: currentZoneName != null
            ? 'Currently at $currentZoneName'
            : 'Outside safe zones',
        content: zones.isEmpty
            ? 'No safe zones set yet'
            : 'Tracking against ${zones.length} safe zone(s)',
      );
    }

    service.invoke('position_update', {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'currentZoneName': currentZoneName,
    });
}

Future<void> _showAlert(
  FlutterLocalNotificationsPlugin plugin, {
  required int id,
  required String title,
  required String body,
}) async {
  const androidDetails = AndroidNotificationDetails(
    _alertChannelId,
    _alertChannelName,
    channelDescription: _alertChannelDesc,
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
    visibility: NotificationVisibility.public,
  );
  const details = NotificationDetails(android: androidDetails);
  await plugin.show(id, title, body, details);
}

Future<void> _showGuidanceAlert(
  FlutterLocalNotificationsPlugin plugin,
  SafeZoneModel zone,
) async {
  const androidDetails = AndroidNotificationDetails(
    _guideChannelId,
    _guideChannelName,
    channelDescription: _guideChannelDesc,
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
    visibility: NotificationVisibility.public,
    category: AndroidNotificationCategory.alarm,
    fullScreenIntent: true,
    autoCancel: true,
  );
  await plugin.show(
    zone.id.hashCode & 0x7FFFFFFF,
    'Leaving ${zone.name}',
    'Tap to be guided back to ${zone.targetLabel}.',
    const NotificationDetails(android: androidDetails),
    payload: '$_guidePayloadPrefix${zone.id}',
  );
}