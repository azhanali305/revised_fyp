// This file is completely for testing purpose

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> debugShowNow() async {
  final plugin = FlutterLocalNotificationsPlugin();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  final initResult = await plugin.initialize(
    const InitializationSettings(android: androidInit),
  );
  
  print('Plugin init result: $initResult');

  const androidDetails = AndroidNotificationDetails(
    'debug_channel',
    'Debug',
    importance: Importance.max,
    priority: Priority.high,
  );
  const details = NotificationDetails(android: androidDetails);

  try {
    await plugin.show(1, 'Immediate test', 'If you see this, the plugin works', details);
    // ignore: avoid_print
    print('show() completed without throwing');
  } catch (e, st) {
    // ignore: avoid_print
    print('show() FAILED: $e');
    // ignore: avoid_print
    print(st);
  }
}