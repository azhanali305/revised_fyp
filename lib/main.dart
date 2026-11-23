// Place this file at: lib/main.dart (replacing the existing one)
//
// Changes in this version (return-to-safe-zone guidance):
//  - GuidanceLauncher.init(navigatorKey) listens for the background
//    service's "guide_start" event and opens SafeZoneGuidanceScreen.
//  - If the app was cold-started by tapping the "left the safe zone"
//    notification, the guidance screen is shown first (and falls back to
//    the SplashScreen once the patient arrives).
// Everything else (routine alarms, language, localization) is unchanged.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fyp_revised/splash_screen.dart';
import 'theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:fyp_revised/models/patient_model.dart';
import 'package:fyp_revised/models/memory_model.dart';
import 'package:fyp_revised/models/calming_item_model.dart';
import 'package:fyp_revised/models/routine_task_model.dart';
import 'package:fyp_revised/models/safe_zone_model.dart';
import 'package:fyp_revised/services/patient_data_service.dart';
import 'package:fyp_revised/services/routine_notification_service.dart';
import 'package:fyp_revised/services/safe_zone_notification_service.dart';
import 'package:fyp_revised/services/safe_zone_background_service.dart';
import 'package:fyp_revised/services/guidance_launcher.dart';
import 'package:fyp_revised/services/face_recognition_service.dart';
import 'package:fyp_revised/screens/patient/routine_alarm_screen.dart';
import 'package:fyp_revised/screens/patient/safe_zone_guidance_screen.dart';
import 'firebase_options.dart';
import 'core/lang_text_scale.dart';
import 'core/lang_preference_repository.dart';
import 'l10n/app_localizations.dart';

RoutineTaskModel? _findTask(String patientId, String taskId) {
  final tasks = PatientDataService.getRoutineTasks(patientId);
  for (final t in tasks) {
    if (t.id == taskId) return t;
  }
  return null;
}

final navigatorKey = GlobalKey<NavigatorState>();

void main() async{
  WidgetsFlutterBinding.ensureInitialized();

  final initialLang = await LangPreferenceRepository.loadInitial();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,);
  await Hive.initFlutter();

  // Register TypeAdapters BEFORE opening any box that stores these types.
  Hive.registerAdapter(PatientModelAdapter());
  Hive.registerAdapter(MemoryModelAdapter());
  Hive.registerAdapter(CalmingItemModelAdapter());
  Hive.registerAdapter(RoutineTaskModelAdapter());
  Hive.registerAdapter(SafeZoneModelAdapter());

  await Hive.openBox('patient');
  // Opens 'patient_profiles', 'memories', 'calming_items', and
  // 'routine_tasks' — everything a caregiver sets up for a patient.
  await PatientDataService.init();

  // Warms up the face detector + MobileFaceNet interpreter now so the
  // patient's first "Who Is This?" scan isn't waiting on model load.
  await FaceRecognitionService.init();

  await RoutineNotificationService.init();
  await SafeZoneNotificationService.init();
  await initializeSafeZoneBackgroundService();

  // Opens the guidance screen when the background service reports that the
  // patient left a safe zone while the app is running.
  GuidanceLauncher.init(navigatorKey);

  // Fires when a notification is tapped, or when Android's full-screen
  // intent launches the app directly while it's already running.
  RoutineNotificationService.onNotificationOpened =
      (patientId, taskId) async {
    final task = _findTask(patientId, taskId);
    if (task != null) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => RoutineAlarmScreen(task: task)),
      );
    }
  };

  // If the app was launched cold by tapping a notification / full-screen
  // intent, show the alarm screen immediately instead of the splash flow.
  RoutineTaskModel? launchTask;
  final launchPayload = await RoutineNotificationService.getLaunchPayload();
  if (launchPayload != null) {
    final (patientId, taskId) = launchPayload;
    launchTask = _findTask(patientId, taskId);
  }

  // Same idea for the "left the safe zone" guidance notification.
  final launchZone = launchTask == null ? await GuidanceLauncher.launchZone() : null;

  runApp(
    LangPreferenceScope(
      notifier: LangPreference(initialLang),
      child: MemoryCareApp(launchTask: launchTask, launchZone: launchZone),
    ),
  );
}

class MemoryCareApp extends StatelessWidget {
  final RoutineTaskModel? launchTask;
  final SafeZoneModel? launchZone;
  const MemoryCareApp({super.key, this.launchTask, this.launchZone});

  @override
  Widget build(BuildContext context) {
    final langPreference = LangPreferenceScope.of(context);

    // Rebuilds MaterialApp (and therefore its locale + text direction +
    // font) whenever setLang() is called — e.g. from Patient Registration.
    return AnimatedBuilder(
      animation: langPreference,
      builder: (context, _) {
        final isUrdu = langPreference.lang == AppLang.ur;
        final locale = Locale(isUrdu ? 'ur' : 'en');

        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Memory Care',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('ur'),
          ],
          builder: (context, child) {
            return Directionality(
              textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
              child: DefaultTextStyle.merge(
                style: isUrdu
                    ? const TextStyle(fontFamily: 'NotoNastaliqUrdu')
                    : null,
                child: child!,
              ),
            );
          },
          home: launchTask != null
              ? RoutineAlarmScreen(task: launchTask!)
              : launchZone != null
                  ? SafeZoneGuidanceScreen(
                      zone: launchZone!,
                      afterDone: (_) => const SplashScreen(),
                    )
                  : const SplashScreen(),
        );
      },
    );
  }
}