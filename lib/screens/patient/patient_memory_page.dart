import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/memory_model.dart';
import '../../services/patient_data_service.dart';
import '../../l10n/app_localizations.dart';
import 'patient_memory_detail_page.dart';
import 'dart:io';

const _palette = [
  (AppColors.accent, AppColors.accentLight),
  (AppColors.primary, AppColors.primaryLight),
  (AppColors.success, AppColors.successLight),
  (AppColors.danger, AppColors.dangerLight),
  (AppColors.caregiver, AppColors.caregiverLight),
];

class PatientMemoryPage extends StatefulWidget {
  const PatientMemoryPage({super.key});

  @override
  State<PatientMemoryPage> createState() => _PatientMemoryPageState();
}

class _PatientMemoryPageState extends State<PatientMemoryPage> {
  List<MemoryModel> memories = [];

  @override
  void initState() {
    super.initState();
    final patientId = PatientDataService.getActivePatientId();
    memories = patientId == null ? [] : PatientDataService.getMemories(patientId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: SimpleTopBar(title: l10n.myMemories),
      body: SafeArea(
        top: false,
        child: memories.isEmpty
            ? Center(
                child: Text(
                  l10n.noMemoriesAddedYet,
                  maxLines: 2,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: memories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final m = memories[i];
                  final colors = _palette[i % _palette.length];
                  return AppListCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PatientMemoryDetailPage(
                          memory: m,
                          color: colors.$1,
                          background: colors.$2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: colors.$2,
                          backgroundImage: m.photoPath != null
                              ? FileImage(File(m.photoPath!))
                              : null,
                          child: m.photoPath == null
                              ? Icon(
                                  Icons.image_rounded,
                                  color: colors.$1,
                                  size: 30,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Caregiver-entered name/relation — not translated.
                              Text(m.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 4),
                              Text(m.relation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}