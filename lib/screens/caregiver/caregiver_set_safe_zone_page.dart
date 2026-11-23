import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
// import '../../button.dart';
import '../../widgets/return_point_field.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/safe_zone_model.dart';
import '../../services/patient_data_service.dart';
import '../../l10n/app_localizations.dart';

class CaregiverSetSafeZonePage extends StatefulWidget {
  final String patientId;
  final SafeZoneModel? existingZone; // pass this to edit instead of create

  const CaregiverSetSafeZonePage({
    super.key,
    required this.patientId,
    this.existingZone,
  });

  @override
  State<CaregiverSetSafeZonePage> createState() =>
      _CaregiverSetSafeZonePageState();
}

class _CaregiverSetSafeZonePageState extends State<CaregiverSetSafeZonePage> {
  late ll.LatLng _center;
  double _radius = 150;
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final MapController _mapController = MapController();
  bool _saving = false;

  // Return point: the fixed spot inside the zone the patient is guided to.
  double? _returnLat;
  double? _returnLng;
  String? _returnLabel;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingZone;
    if (existing != null) {
      _center = ll.LatLng(existing.latitude, existing.longitude);
      _radius = existing.radiusMeters;
      _nameController.text = existing.name;
      _returnLat = existing.returnLat;
      _returnLng = existing.returnLng;
      _returnLabel = existing.returnLabel;
    } else {
      _center = const ll.LatLng(31.5204, 74.3587);
    }
  }

  Future<void> _searchAddress(String query) async {
    if (query.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      final results = await locationFromAddress(query);
      if (results.isNotEmpty) {
        final loc = results.first;
        setState(() => _center = ll.LatLng(loc.latitude, loc.longitude));
        _mapController.move(_center, 16);
      } else if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.addressFound)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.couldSearchThatAddress)));
      }
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.pleaseNameSafeZone)));
      return;
    }

    // The return point must lie inside the zone (re-checked here because the
    // caregiver may have moved the zone or shrunk the radius afterwards).
    if (_returnLat != null && _returnLng != null) {
      final d = Geolocator.distanceBetween(
          _center.latitude, _center.longitude, _returnLat!, _returnLng!);
      if (d > _radius) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'The return point is outside the safe zone. Move it closer or enlarge the zone.')));
        return;
      }
    }
    setState(() => _saving = true);

    final zone = SafeZoneModel(
      id: widget.existingZone?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: widget.patientId,
      name: _nameController.text.trim(),
      latitude: _center.latitude,
      longitude: _center.longitude,
      radiusMeters: _radius,
      createdAt: widget.existingZone?.createdAt ?? DateTime.now(),
      returnLat: _returnLat,
      returnLng: _returnLng,
      returnLabel: _returnLabel,
    );

    await PatientDataService.saveSafeZone(zone);

    if (mounted) Navigator.pop(context, zone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(
        title: widget.existingZone == null ? l10n.setSafeZone : l10n.editSafeZone,
      ),
      body: SafeArea(
        top: false,
        // Scrollable so the extra "return point" section fits on small screens.
        child: SingleChildScrollView(
         child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchAddress,
                  suffixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.card)),
                ),
                onSubmitted: _searchAddress,
              ),
            ),
            SizedBox(
              height: 300,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _center,
                  initialZoom: 16,
                  onTap: (tapPosition, point) => setState(() => _center = point),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.fyp_revised',
                  ),
                  CircleLayer(circles: [
                    CircleMarker(
                      point: _center,
                      radius: _radius,
                      useRadiusInMeter: true,
                      color: AppColors.caregiver.withOpacity(0.15),
                      borderColor: AppColors.caregiver,
                      borderStrokeWidth: 2,
                    ),
                  ]),
                  MarkerLayer(markers: [
                    Marker(
                      point: _center,
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.location_on_rounded,
                          color: AppColors.caregiver, size: 40),
                    ),
                    if (_returnLat != null && _returnLng != null)
                      Marker(
                        point: ll.LatLng(_returnLat!, _returnLng!),
                        width: 44,
                        height: 44,
                        child: const Icon(Icons.flag_rounded,
                            color: Colors.green, size: 36),
                      ),
                  ]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: l10n.zoneNameEGHome,
                      filled: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.card)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.radiusMetersLabel(_radius.round().toString()),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Slider(
                    value: _radius,
                    min: 30,
                    max: 200,
                    divisions: 17,
                    label: '${_radius.round()} m',
                    onChanged: (v) => setState(() => _radius = v),
                  ),
                  const SizedBox(height: 8),
                  // Fixed spot inside the zone the patient is guided back to.
                  ReturnPointField(
                    zoneLat: _center.latitude,
                    zoneLng: _center.longitude,
                    zoneRadius: _radius,
                    initialLat: _returnLat,
                    initialLng: _returnLng,
                    initialLabel: _returnLabel,
                    onChanged: (lat, lng, label, valid) => setState(() {
                      _returnLat = lat;
                      _returnLng = lng;
                      _returnLabel = label;
                    }),
                  ),
                  const SizedBox(height: 16),
                  BigPrimaryButton(
                    label: _saving ? l10n.saving : l10n.saveSafeZone,
                    icon: Icons.check_rounded,
                    color: AppColors.caregiver,
                    onTap: _saving ? () {} : _save,
                  ),
                ],
              ),
            ),
          ],
         ),
        ),
      ),
    );
  }
}