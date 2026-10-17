import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/safe_zone_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';
import 'caregiver_set_safe_zone_page.dart';

class CaregiverSafeZonePage extends StatefulWidget {
  const CaregiverSafeZonePage({super.key});

  @override
  State<CaregiverSafeZonePage> createState() => _CaregiverSafeZonePageState();
}

class _CaregiverSafeZonePageState extends State<CaregiverSafeZonePage> {
  String? _patientId;
  List<SafeZoneModel> zones = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final patientId = await PatientLookupService.getCurrentPatientId();
    if (!mounted) return;
    setState(() {
      _patientId = patientId;
      zones = patientId == null ? [] : PatientDataService.getSafeZones(patientId);
      _loading = false;
    });
  }

  Future<void> _addZone() async {
    if (_patientId == null) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CaregiverSetSafeZonePage(patientId: _patientId!),
      ),
    );
    if (result != null) _load();
  }

  Future<void> _editZone(SafeZoneModel zone) async {
    if (_patientId == null) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CaregiverSetSafeZonePage(
          patientId: _patientId!,
          existingZone: zone,
        ),
      ),
    );
    if (result != null) _load();
  }

  Future<void> _deleteZone(int index) async {
    if (_patientId == null) return;
    final zone = zones[index];
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.deleteSafeZone,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: Text(
          l10n.sureWantDeletePatientNoLonger(zone.name),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete,
                style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await PatientDataService.deleteSafeZone(_patientId!, zone.id);
    if (mounted) setState(() => zones.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(title: l10n.safeZones),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _patientId == null ? null : _addZone,
        backgroundColor: AppColors.danger,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addSafeZone),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : zones.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        l10n.noSafeZonesSetYetTapAddSafeZone,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    itemCount: zones.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final z = zones[i];
                      return AppListCard(
                        child: Row(
                          children: [
                            const IconBadge(
                              icon: Icons.shield_rounded,
                              color: AppColors.danger,
                              background: AppColors.dangerLight,
                              size: 60,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Caregiver's own free-text entry — not translated.
                                  Text(z.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.radiusMetersLabel(z.radiusMeters.round().toString()),
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                              onPressed: () => _editZone(z),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                              onPressed: () => _deleteZone(i),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}