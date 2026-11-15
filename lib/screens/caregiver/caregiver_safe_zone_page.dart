// Place this file at: lib/screens/caregiver/caregiver_safe_zone_page.dart
//
// Mirrors caregiver_memory_page.dart's structure exactly: loads the
// active patient via PatientLookupService (not a passed-in patientId),
// lists items in AppListCard rows, FAB to add, edit/delete per row.
//
// Language: top bar, empty state, "Radius: X m" label, and the delete
// dialog are bilingual. The zone's own name is the caregiver's free-text
// entry and is left as-is. FAB label kept English-only.

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/safe_zone_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../core/lang_text_scale.dart';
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

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const BilingualLine('Delete Safe Zone?', 'محفوظ علاقہ حذف کریں؟',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: BilingualLine(
          'Are you sure you want to delete "${zone.name}"? '
              'The patient will no longer be alerted for this area.',
          '"${zone.name}" کو حذف کرنے کا ارادہ ہے؟ مریض کو اس علاقے کے لیے مزید الرٹ نہیں ملے گا۔',
          wrap: true,
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const BilingualLine('Cancel', 'منسوخ کریں'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const BilingualLine('Delete', 'حذف کریں',
                style: TextStyle(color: AppColors.danger)),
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
    return Scaffold(
      appBar: const SimpleTopBar(
        title: 'Safe Zones',
        titleUrdu: 'محفوظ علاقے',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _patientId == null ? null : _addZone,
        backgroundColor: AppColors.danger,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Safe Zone'),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : zones.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: BilingualLine(
                        'No safe zones set yet.\nTap "Add Safe Zone" to set one, like "Home".',
                        'ابھی تک کوئی محفوظ علاقہ مقرر نہیں کیا گیا۔\n"محفوظ علاقہ شامل کریں" پر تھپتھپا کر ایک مقرر کریں، جیسے "گھر"۔',
                        textAlign: TextAlign.center,
                        wrap: true,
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
                                  BilingualLine(
                                    'Radius: ${z.radiusMeters.round()} m',
                                    'رداس: ${z.radiusMeters.round()} میٹر',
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
