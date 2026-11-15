// Place this file at: lib/screens/caregiver/caregiver_patient_list_page.dart
//
// Lets the caregiver:
//  - View all registered patients (Firestore, source of truth).
//  - See which one is this device's active patient.
//  - Select a patient as active (checks local cache first, per the
//    "Selecting a Patient" requirement — falls back to Firestore + caches
//    locally if this device has never seen that patient before).
//  - Add a new patient (disabled/hidden at the 5-patient limit).
//  - Edit a patient (reuses PatientRegistrationPage, pre-filled).
//  - Delete a patient (Firestore + all local data for that patient).
//
// _load() wraps the Firestore call in try/catch/finally so a failure
// always stops the spinner and surfaces a readable error instead of
// hanging forever.
//
// Language: top bar, empty/limit states, the "Active" badge, both
// confirmation dialogs, and the error-retry view are bilingual.
// Patient names/relationships are the caregiver's own data and are left
// as-is. SnackBar messages and the raw Firestore error text stay
// English-only (transient, narrow toast — not worth the overflow risk).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/patient_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../core/lang_text_scale.dart';
import '../patient/patient_registration_page.dart';

class CaregiverPatientListPage extends StatefulWidget {
  const CaregiverPatientListPage({super.key});

  @override
  State<CaregiverPatientListPage> createState() => _CaregiverPatientListPageState();
}

class _CaregiverPatientListPageState extends State<CaregiverPatientListPage> {
  List<Map<String, dynamic>> _patients = [];
  String? _activePatientId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final patients = await PatientLookupService.getAllPatients();
      if (!mounted) return;
      setState(() {
        _patients = patients;
        _activePatientId = PatientDataService.getActivePatientId();
        _loading = false;
      });
    } catch (e, st) {
      // Prints the real error to your debug console — check this first
      // if the list still won't load.
      debugPrint('CaregiverPatientListPage._load() failed: $e\n$st');
      if (!mounted) return;
      setState(() {
        _error = _friendlyError(e);
        _loading = false;
      });
    }
  }

  String _friendlyError(Object e) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return 'You\'re signed out. Please sign in again to see your patients.';
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Access denied loading patients. Check your Firestore security rules.';
      }
      if (e.code == 'unavailable') {
        return 'Couldn\'t reach the server. Check your internet connection and try again.';
      }
      return 'Firestore error (${e.code}). Tap to retry.';
    }
    return 'Something went wrong loading patients. Tap to retry.';
  }

  Future<void> _addPatient() async {
    if (_patients.length >= PatientLookupService.maxPatientsPerCaregiver) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Maximum of ${PatientLookupService.maxPatientsPerCaregiver} patients reached.'),
      ));
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again first.')),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PatientRegistrationPage(caregiverId: uid),
      ),
    );
    if (result == true) _load();
  }

  Future<void> _editPatient(Map<String, dynamic> patientData) async {
    final existing = PatientModel.fromMap(patientData);
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PatientRegistrationPage(
          caregiverId: existing.caregiverId,
          existingPatient: existing,
        ),
      ),
    );
    if (result == true) _load();
  }

  Future<void> _selectPatient(String patientId, String name) async {
    try {
      // "Selecting a Patient": check local data first, else fetch + cache.
      var profile = PatientDataService.getPatientProfile(patientId);

      if (profile == null) {
        final doc = await FirebaseFirestore.instance
            .collection('patients')
            .doc(patientId)
            .get();
        if (doc.exists) {
          profile = PatientModel.fromMap(doc.data()!);
          await PatientDataService.savePatientProfile(profile);
        }
      }

      await PatientDataService.setActivePatient(patientId);

      if (!mounted) return;
      setState(() => _activePatientId = patientId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name is now the active patient.')),
      );
    } catch (e) {
      debugPrint('CaregiverPatientListPage._selectPatient() failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select $name — check your connection and try again.')),
      );
    }
  }

  Future<void> _deletePatient(String patientId, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const BilingualLine('Delete Patient?', 'مریض حذف کریں؟',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: BilingualLine(
          'This removes $name and all their data (memories, routines, '
              'calming items) from this app. This cannot be undone.',
          '$name اور ان کا تمام ڈیٹا (یادیں، روٹینز، پرسکون اشیاء) اس ایپ سے حذف ہو جائے گا۔ اسے واپس نہیں لایا جا سکتا۔',
          wrap: true,
          maxLines: 4,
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

    try {
      await FirebaseFirestore.instance.collection('patients').doc(patientId).delete();
      await PatientDataService.deleteAllDataForPatient(patientId);
      _load();
    } catch (e) {
      debugPrint('CaregiverPatientListPage._deletePatient() failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete $name — check your connection and try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final atLimit = _patients.length >= PatientLookupService.maxPatientsPerCaregiver;

    return Scaffold(
      appBar: const SimpleTopBar(
        title: 'My Patients',
        titleUrdu: 'میرے مریض',
      ),
      floatingActionButton: atLimit
          ? null
          : FloatingActionButton.extended(
              onPressed: _addPatient,
              backgroundColor: AppColors.caregiver,
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Add Patient'),
            ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _buildError(context)
                : Column(
                children: [
                  if (atLimit)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.accentLight,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: BilingualLine(
                        'Maximum of ${PatientLookupService.maxPatientsPerCaregiver} patients reached.',
                        '${PatientLookupService.maxPatientsPerCaregiver} مریضوں کی زیادہ سے زیادہ حد مکمل ہو چکی۔',
                        wrap: true,
                        maxLines: 2,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent),
                      ),
                    ),
                  Expanded(
                    child: _patients.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: BilingualLine(
                                'No patients added yet.\nTap "Add Patient" to get started.',
                                'ابھی تک کوئی مریض شامل نہیں کیا گیا۔\nشروع کرنے کے لیے "مریض شامل کریں" پر تھپتھپائیں۔',
                                textAlign: TextAlign.center,
                                wrap: true,
                                maxLines: 3,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                            itemCount: _patients.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, i) {
                              final p = _patients[i];
                              final id = p['id'] as String;
                              final name = p['fullName'] as String? ?? 'Unnamed';
                              final relation = p['relationshipWithCaregiver'] as String? ?? '';
                              final isActive = id == _activePatientId;

                              return AppListCard(
                                onTap: () => _selectPatient(id, name),
                                child: Row(
                                  children: [
                                    IconBadge(
                                      icon: Icons.person_rounded,
                                      color: isActive ? AppColors.success : AppColors.caregiver,
                                      background: isActive ? AppColors.successLight : AppColors.caregiverLight,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.titleMedium),
                                              ),
                                              if (isActive) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.successLight,
                                                    borderRadius: BorderRadius.circular(AppRadius.chip),
                                                  ),
                                                  child: const BilingualLine(
                                                    'Active',
                                                    'فعال',
                                                    style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: AppColors.success),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          if (relation.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(relation,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context).textTheme.bodyMedium),
                                          ],
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                                      onPressed: () => _editPatient(p),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                                      onPressed: () => _deletePatient(id, name),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.danger),
            const SizedBox(height: 16),
            // Kept English-only: this is the raw/mapped Firestore error
            // text, not a fixed UI label.
            Text(_error!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
              label: const BilingualLine('Try Again', 'دوبارہ کوشش کریں'),
            ),
          ],
        ),
      ),
    );
  }
}
