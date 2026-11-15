// Place this file at: lib/screens/caregiver/caregiver_memory_page.dart
//
// UI/layout is untouched. Logic changes only:
//  - The hardcoded `memories` list is replaced with real ones loaded from
//    Hive (via PatientDataService) for the caregiver's patient.
//  - Delete now removes the item from Hive, not just from memory.
//  - Since real memories don't carry a caregiver-picked icon/color, list
//    rows cycle through the same palette your dummy data used, purely for
//    visual variety — nothing is persisted for it.
//
// Language: top bar title, empty state, and the delete-confirmation
// dialog are bilingual. The FAB label is kept English-only (compact,
// fixed-height Material widget). Memory names/relations are the
// caregiver's own free-text entries and aren't auto-translated.

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/memory_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../core/lang_text_scale.dart';
import 'caregiver_add_memory_page.dart';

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
      memories = patientId == null ? [] : PatientDataService.getMemories(patientId);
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

  Future<void> _deleteMemory(int index) async {
    if (_patientId == null) return;
    final memory = memories[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const BilingualLine('Delete Memory?', 'یاد حذف کریں؟',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        content: BilingualLine(
          'Are you sure you want to delete "${memory.name}"? This cannot be undone.',
          '"${memory.name}" کو حذف کرنے کا ارادہ ہے؟ اسے واپس نہیں لایا جا سکتا۔',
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

    await PatientDataService.deleteMemory(_patientId!, memory.id);
    if (mounted) setState(() => memories.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SimpleTopBar(
        title: 'Memory Page',
        titleUrdu: 'یادوں کا صفحہ',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMemory,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Memory'),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : memories.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: BilingualLine(
                        'No memories added yet.\nTap "Add Memory" to get started.',
                        'ابھی تک کوئی یاد شامل نہیں کی گئی۔\nشروع کرنے کے لیے "یاد شامل کریں" پر تھپتھپائیں۔',
                        textAlign: TextAlign.center,
                        wrap: true,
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
                            IconBadge(
                              icon: Icons.image_rounded,
                              color: colors.$1,
                              background: colors.$2,
                              size: 60,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Caregiver's own free-text entry — not translated.
                                  Text(m.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(m.relation,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodyMedium),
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
                                        child: BilingualLine(
                                          m.voiceNotePath != null
                                              ? 'Voice note added'
                                              : 'No voice note',
                                          m.voiceNotePath != null
                                              ? 'صوتی نوٹ شامل ہے'
                                              : 'کوئی صوتی نوٹ نہیں',
                                          style: const TextStyle(
                                              fontSize: 13, color: AppColors.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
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
