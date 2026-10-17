import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/patient_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';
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
      debugPrint('CaregiverPatientListPage._load() failed: $e\n$st');
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _error = _friendlyError(l10n, e);
        _loading = false;
      });
    }
  }

  String _friendlyError(AppLocalizations l10n, Object e) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return l10n.youreSignedOutPleaseSignAgain;
    }
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return l10n.accessDeniedLoadingPatientsCheckFirestore;
      }
      if (e.code == 'unavailable') {
        return l10n.couldntReachServerCheckInternetConnection;
      }
      return l10n.firestoreErrorTapRetry(e.code);
    }
    return l10n.somethingWentWrongLoadingPatientsTap;
  }

  Future<void> _addPatient() async {
    final l10n = AppLocalizations.of(context)!;
    if (_patients.length >= PatientLookupService.maxPatientsPerCaregiver) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.maximumPatientsReached(
            PatientLookupService.maxPatientsPerCaregiver.toString())),
      ));
      return;
    }

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSignAgainFirst)),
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
    final l10n = AppLocalizations.of(context)!;
    try {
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
        SnackBar(content: Text(l10n.nowActivePatient(name))),
      );
    } catch (e) {
      debugPrint('CaregiverPatientListPage._selectPatient() failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldSelectCheckConnectionTryAgain(name))),
      );
    }
  }

  Future<void> _deletePatient(String patientId, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.deletePatient,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: Text(
          l10n.removesAllTheirDataMemoriesRoutines(name),
          maxLines: 4,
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

    try {
      await FirebaseFirestore.instance.collection('patients').doc(patientId).delete();
      await PatientDataService.deleteAllDataForPatient(patientId);
      _load();
    } catch (e) {
      debugPrint('CaregiverPatientListPage._deletePatient() failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldDeleteCheckConnectionTryAgain(name))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final atLimit = _patients.length >= PatientLookupService.maxPatientsPerCaregiver;

    return Scaffold(
      appBar: SimpleTopBar(title: l10n.myPatients),
      floatingActionButton: atLimit
          ? null
          : FloatingActionButton.extended(
              onPressed: _addPatient,
              backgroundColor: AppColors.caregiver,
              icon: const Icon(Icons.person_add_rounded),
              label: Text(l10n.addPatient),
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
                      child: Text(
                        l10n.maximumPatientsReached(
                            PatientLookupService.maxPatientsPerCaregiver.toString()),
                        maxLines: 2,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent),
                      ),
                    ),
                  Expanded(
                    child: _patients.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                l10n.noPatientsAddedYetTapAddPatient,
                                textAlign: TextAlign.center,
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
                              final name = p['fullName'] as String? ?? l10n.unnamed;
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
                                                  child: Text(
                                                    l10n.active,
                                                    style: const TextStyle(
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
    final l10n = AppLocalizations.of(context)!;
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
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}