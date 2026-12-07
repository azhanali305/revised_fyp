import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/memory_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';
import 'caregiver_add_memory_page.dart';
import 'dart:io';

const _palette = [
  (AppColors.accent, AppColors.accentLight),
  (AppColors.primary, AppColors.primaryLight),
  (AppColors.success, AppColors.successLight),
  (AppColors.danger, AppColors.dangerLight),
  (AppColors.caregiver, AppColors.caregiverLight),
];

class CaregiverMemoryPage extends StatefulWidget {
  const CaregiverMemoryPage({super.key});

  @override
  State<CaregiverMemoryPage> createState() => _CaregiverMemoryPageState();
}

class _CaregiverMemoryPageState extends State<CaregiverMemoryPage> {
  String? _patientId;
  List<MemoryModel> memories = [];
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
      memories = patientId == null
          ? []
          : PatientDataService.getMemories(patientId);
      _loading = false;
    });
  }

  Future<void> _addMemory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CaregiverAddMemoryPage()),
    );
    if (result == true) _load();
  }

  Future<void> _editMemory(MemoryModel memory) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CaregiverAddMemoryPage(memory: memory)),
    );
    if (result == true) _load();
  }

  Future<void> _deleteMemory(int index) async {
    if (_patientId == null) return;
    final memory = memories[index];
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.deleteMemory,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: Text(
          l10n.sureWantDeleteCannotUndone(memory.name),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.delete,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await PatientDataService.deleteMemory(_patientId!, memory.id);
    if (mounted) setState(() => memories.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(title: l10n.memoryPage),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMemory,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addMemory),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : memories.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    l10n.noMemoriesAddedYetTapAddMemory,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: memories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final m = memories[i];
                  final colors = _palette[i % _palette.length];
                  return AppListCard(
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
                              // Caregiver's own free-text entry — not translated.
                              Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.relation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    m.voiceNotePath != null
                                        ? Icons.mic_rounded
                                        : Icons.mic_off_rounded,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      m.voiceNotePath != null
                                          ? l10n.voiceNoteAdded
                                          : l10n.noVoiceNote,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () => _editMemory(m),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.danger,
                          ),
                          onPressed: () => _deleteMemory(i),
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
