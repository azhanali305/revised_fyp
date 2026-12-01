import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;

import '../../core/auth_errors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/safe_zone_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/safe_zone_location_service.dart';
import '../../services/safe_zone_background_service.dart';
import '../../services/guidance_launcher.dart';
import '../../l10n/app_localizations.dart';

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
        if (mounted) {
          setState(() {
            _noProfile = true;
            _loading = false;
          });
        }
        return;
      }

      _patientId = patientId;
      _zones = PatientDataService.getSafeZones(_patientId!);

      final granted = await SafeZoneLocationService.ensurePermission();

      if (!granted) {
        if (mounted) {
          setState(() {
            _permissionDenied = true;
            _loading = false;
          });

          AuthErrors.show(
            context,
            AuthErrors.text(
              context,
              'Please ask your caregiver to allow location permission.',
              'براہ کرم اپنے کیئرگیور سے لوکیشن کی اجازت دینے کو کہیں۔',
            ),
          );
        }
        return;
      }

      try {
        await startSafeZoneBackgroundService();
      } catch (e, st) {
        debugPrint(
          'startSafeZoneBackgroundService() failed: $e\n$st',
        );
      }

      await SafeZoneLocationService.start(
        patientId: _patientId!,
        zonesProvider: () {
          _zones = PatientDataService.getSafeZones(_patientId!);
          return _zones;
        },
      );

      _sub = SafeZoneLocationService.updates.listen((update) {
        if (!mounted) return;

        setState(() {
          _latest = update;
          _loading = false;
        });

        _mapController.move(
          ll.LatLng(
            update.position.latitude,
            update.position.longitude,
          ),
          16,
        );
      });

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: SimpleTopBar(title: l10n.whereAmI),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _hasError
                ? _buildMessage(
                    context,
                    l10n.somethingWentWrongSettingUpLocation,
                    icon: Icons.error_outline_rounded,
                  )
                : _noProfile
                    ? _buildMessage(
                        context,
                        l10n.noPatientProfileFoundDevice,
                      )
                    : _permissionDenied
                        ? const SizedBox.shrink()
                        : _buildContent(context),
      ),
    );
  }

  Widget _buildMessage(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline_rounded,
  }) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: AppColors.caregiver,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 4,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final position = _latest?.position;
    final currentZone = _latest?.currentZone;

    final center = position != null
        ? ll.LatLng(
            position.latitude,
            position.longitude,
          )
        : (_zones.isNotEmpty
            ? ll.LatLng(
                _zones.first.latitude,
                _zones.first.longitude,
              )
            : const ll.LatLng(0, 0));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: SizedBox(
              height: 260,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 16,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.fyp_revised',
                  ),
                  CircleLayer(
                    circles: _zones
                        .map(
                          (z) => CircleMarker(
                            point: ll.LatLng(
                              z.latitude,
                              z.longitude,
                            ),
                            radius: z.radiusMeters,
                            useRadiusInMeter: true,
                            color: AppColors.caregiver.withOpacity(0.15),
                            borderColor: AppColors.caregiver,
                            borderStrokeWidth: 2,
                          ),
                        )
                        .toList(),
                  ),
                  if (position != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: ll.LatLng(
                            position.latitude,
                            position.longitude,
                          ),
                          width: 44,
                          height: 44,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.caregiver,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_pin_circle_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            currentZone != null ? l10n.safe : l10n.currentlyAt,
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 6),

          currentZone != null
              ? Text(
                  currentZone.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineLarge,
                )
              : Text(
                  l10n.outsideSafeZones,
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
                  background: AppColors.primaryLight,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.currently,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formattedNow(l10n),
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

          // Shown only when the patient is outside every safe zone.
          if (currentZone == null &&
              position != null &&
              _zones.isNotEmpty)
            BigPrimaryButton(
              label: Localizations.localeOf(context).languageCode == 'ur'
                  ? 'مجھے گھر لے چلیں'
                  : 'Take me home',
              icon: Icons.navigation_rounded,
              color: AppColors.caregiver,
              onTap: () {
                GuidanceLauncher.openFromButton();
              },
            ),

          // BigPrimaryButton(
          //   label: l10n.callCaregiver,
          //   icon: Icons.phone_rounded,
          //   color: AppColors.caregiver,
          //   onTap: () {
          //     showDialog(
          //       context: context,
          //       builder: (_) => AlertDialog(
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(20),
          //         ),
          //         title: Text(
          //           l10n.calling,
          //           style: const TextStyle(
          //             fontSize: 18,
          //             fontWeight: FontWeight.w700,
          //           ),
          //         ),
          //         content: Text(
          //           l10n.uiPlaceholderNoCallActuallyPlaced,
          //           maxLines: 2,
          //         ),
          //         actions: [
          //           TextButton(
          //             onPressed: () => Navigator.pop(context),
          //             child: Text(l10n.close),
          //           ),
          //         ],
          //       ),
          //     );
          //   },
          // ),
        ],
      ),
    );
  }

  String _formattedNow(AppLocalizations l10n) {
    final now = DateTime.now();

    final weekdays = [
      l10n.monday,
      l10n.tuesday,
      l10n.wednesday,
      l10n.thursday,
      l10n.friday,
      l10n.saturday,
      l10n.sunday,
    ];

    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final period = now.hour >= 12 ? l10n.pm : l10n.am;
    final minute = now.minute.toString().padLeft(2, '0');

    return '$hour12:$minute $period · ${weekdays[now.weekday - 1]}';
  }
}