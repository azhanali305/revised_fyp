// Place this file at: lib/screens/patient/where_am_i_page.dart
// (replacing your current version)
//
// Back on flutter_map (OSM, no API key) instead of google_maps_flutter.
// Logic is otherwise unchanged: reads active patientId, loads safe
// zones, starts SafeZoneLocationService (live UI status) + the
// persistent background service (real alerting, survives app close),
// and shows an "Always permission" warning banner if only "While Using"
// was granted.
//
// Language: top bar, every status/error message, the permission banner,
// "You are safe/currently at" labels, the current-time card, the Call
// Caregiver button, and its placeholder dialog are all bilingual. The
// safe zone's own name (caregiver-entered) is left as-is; weekday names
// in the time readout now have Urdu equivalents alongside the numeric
// time.
//
// CHANGE FROM YOUR VERSION: `_error` was a pre-built English string
// stored in state. Since a bilingual message needs both languages, this
// is now a plain `bool _hasError` flag instead, and the actual bilingual
// text is built directly in build() — same trigger condition, just no
// longer baking a single-language string in ahead of time.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as ll;
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/safe_zone_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/safe_zone_location_service.dart';
import '../../services/safe_zone_background_service.dart';
import '../../core/lang_text_scale.dart';

const _weekdaysUrdu = [
  'پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'
];

class WhereAmIPage extends StatefulWidget {
  const WhereAmIPage({super.key});

  @override
  State<WhereAmIPage> createState() => _WhereAmIPageState();
}

class _WhereAmIPageState extends State<WhereAmIPage> {
  StreamSubscription<ZoneStatusUpdate>? _sub;
  ZoneStatusUpdate? _latest;
  List<SafeZoneModel> _zones = [];
  String? _patientId;
  bool _permissionDenied = false;
  bool _alwaysGranted = true; // assume true until checked, to avoid a flash
  bool _noProfile = false;
  bool _hasError = false;
  bool _loading = true;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final patientId = PatientDataService.getActivePatientId();
      if (patientId == null) {
        setState(() {
          _noProfile = true;
          _loading = false;
        });
        return;
      }
      _patientId = patientId;
      _zones = PatientDataService.getSafeZones(_patientId!);

      final granted = await SafeZoneLocationService.ensurePermission();
      if (!granted) {
        setState(() {
          _permissionDenied = true;
          _loading = false;
        });
        return;
      }

      // Isolated on purpose: if the background service fails to start
      // for any reason (native platform exception, plugin issue, etc.),
      // that alone shouldn't crash this screen — foreground tracking
      // below still works fine while the app is open.
      try {
        await startSafeZoneBackgroundService();
      } catch (e, st) {
        debugPrint('startSafeZoneBackgroundService() failed: $e\n$st');
      }

      await SafeZoneLocationService.start(
        patientId: _patientId!,
        zonesProvider: () {
          _zones = PatientDataService.getSafeZones(_patientId!);
          return _zones;
        },
      );

      final alwaysGranted = await SafeZoneLocationService.hasAlwaysPermission();
      if (mounted) setState(() => _alwaysGranted = alwaysGranted);

      _sub = SafeZoneLocationService.updates.listen((update) {
        if (!mounted) return;
        setState(() {
          _latest = update;
          _loading = false;
        });
        _mapController.move(
          ll.LatLng(update.position.latitude, update.position.longitude),
          16,
        );
      });

      // In case no position update has arrived yet (e.g. slow GPS fix),
      // stop showing the spinner once permission + zones are confirmed
      // rather than blocking indefinitely on the first fix.
      if (mounted && _loading) {
        setState(() => _loading = false);
      }
    } catch (e, st) {
      debugPrint('WhereAmIPage._init() failed: $e\n$st');
      if (mounted) {
        setState(() {
          _loading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    // Tracking intentionally keeps running via the background service
    // even after this screen closes — see safe_zone_background_service.dart.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SimpleTopBar(
        title: 'Where Am I',
        titleUrdu: 'میں کہاں ہوں',
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _hasError
                ? _buildMessage(
                    context,
                    'Something went wrong setting up location tracking. '
                        'Please try reopening this page.',
                    'مقام کی نگرانی ترتیب دیتے وقت کچھ غلط ہو گیا۔ براہ کرم یہ صفحہ دوبارہ کھولنے کی کوشش کریں۔',
                    icon: Icons.error_outline_rounded,
                  )
                : _noProfile
                ? _buildMessage(
                    context,
                    'No patient profile found on this device.',
                    'اس ڈیوائس پر مریض کی کوئی پروفائل نہیں ملی۔',
                  )
                    : _permissionDenied
                    ? _buildMessage(
                        context,
                        'Location access is needed for this feature to work. '
                            'Please enable it in your phone\'s Settings.',
                        'اس خصوصیت کے کام کرنے کے لیے مقام تک رسائی درکار ہے۔ براہ کرم اسے اپنے فون کی سیٹنگز میں فعال کریں۔',
                        icon: Icons.location_off_rounded,
                      )
                    : _buildContent(context),
      ),
    );
  }

  Widget _buildMessage(BuildContext context, String messageEn, String messageUr,
      {IconData icon = Icons.info_outline_rounded}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: AppColors.caregiver),
          const SizedBox(height: 16),
          BilingualLine(
            messageEn,
            messageUr,
            textAlign: TextAlign.center,
            wrap: true,
            maxLines: 4,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final position = _latest?.position;
    final currentZone = _latest?.currentZone;
    final center = position != null
        ? ll.LatLng(position.latitude, position.longitude)
        : (_zones.isNotEmpty
            ? ll.LatLng(_zones.first.latitude, _zones.first.longitude)
            : const ll.LatLng(0, 0));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_alwaysGranted) ...[
            AppListCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.warning,
                    background: AppColors.accentLight,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BilingualLine(
                          'Location access is limited to "While Using the App."',
                          'مقام تک رسائی صرف "ایپ استعمال کرتے وقت" تک محدود ہے۔',
                          wrap: true,
                          maxLines: 2,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        BilingualLine(
                          'Alerts won\'t work while the app is closed or the '
                              'screen is off. Tap below to allow it all the time.',
                          'ایپ بند ہونے یا اسکرین آف ہونے پر الرٹ کام نہیں کریں گے۔ ہر وقت اجازت دینے کے لیے نیچے تھپتھپائیں۔',
                          wrap: true,
                          maxLines: 3,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Geolocator.openAppSettings(),
              icon: const Icon(Icons.settings_rounded),
              label: const BilingualLine('Open Location Settings', 'مقام کی سیٹنگز کھولیں',
                  wrap: true, maxLines: 2),
            ),
            const SizedBox(height: 20),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 260,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(initialCenter: center, initialZoom: 16),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    // Set this to your real applicationId (see build.gradle).
                    userAgentPackageName: 'com.example.fyp_revised',
                  ),
                  CircleLayer(
                    circles: _zones
                        .map((z) => CircleMarker(
                              point: ll.LatLng(z.latitude, z.longitude),
                              radius: z.radiusMeters,
                              useRadiusInMeter: true,
                              color: AppColors.caregiver.withOpacity(0.15),
                              borderColor: AppColors.caregiver,
                              borderStrokeWidth: 2,
                            ))
                        .toList(),
                  ),
                  if (position != null)
                    MarkerLayer(markers: [
                      Marker(
                        point: ll.LatLng(position.latitude, position.longitude),
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.caregiver,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_pin_circle_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ),
                    ]),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          BilingualLine(
            currentZone != null ? 'You are safe at:' : 'You are currently at:',
            currentZone != null ? 'آپ محفوظ ہیں یہاں:' : 'آپ اس وقت یہاں ہیں:',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 6),
          // Zone's own name (caregiver-entered) or the fixed fallback
          // phrase — only the fallback is translated.
          currentZone != null
              ? Text(currentZone.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineLarge)
              : BilingualLine(
                  'Outside your safe zones',
                  'آپ کے محفوظ علاقوں سے باہر',
                  wrap: true,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),

          const SizedBox(height: 24),
          AppListCard(
            child: Row(
              children: [
                const IconBadge(
                    icon: Icons.access_time_rounded,
                    color: AppColors.primary,
                    background: AppColors.primaryLight),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BilingualLine('It is currently', 'ابھی وقت ہے',
                          style: TextStyle(fontSize: 14)),
                      const SizedBox(height: 2),
                      BilingualLine(
                        _formattedNow(),
                        _formattedNowUrdu(),
                        wrap: true,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          BigPrimaryButton(
            label: 'Call Caregiver',
            labelUrdu: 'نگہداشت کنندہ کو کال کریں',
            icon: Icons.phone_rounded,
            color: AppColors.caregiver,
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const BilingualLine('Calling…', 'کال ہو رہی ہے…',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  content: const BilingualLine(
                    'This is a UI placeholder — no call is actually placed.',
                    'یہ صرف ایک نمائشی صفحہ ہے — کوئی حقیقی کال نہیں کی جا رہی۔',
                    wrap: true,
                    maxLines: 2,
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const BilingualLine('Close', 'بند کریں')),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _formattedNow() {
    final now = DateTime.now();
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period · ${days[now.weekday - 1]}';
  }

  String _formattedNowUrdu() {
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period · ${_weekdaysUrdu[now.weekday - 1]}';
  }
}
