import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/calming_item_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';
import 'caregiver_add_calming_page.dart';

const _typeStyles = {
  CalmingItemModel.typeAudio:
      (Icons.music_note_rounded, AppColors.caregiver, AppColors.caregiverLight),
  CalmingItemModel.typeVideo:
      (Icons.videocam_rounded, AppColors.primary, AppColors.primaryLight),
};

// The values stored on CalmingItemModel.type are lookup keys, not display text.
String _typeLabel(AppLocalizations l10n, String type) {
  if (type == CalmingItemModel.typeAudio) return l10n.audio;
  if (type == CalmingItemModel.typeVideo) return l10n.video;
  return type;
}

class CaregiverCalmingPage extends StatefulWidget {
  const CaregiverCalmingPage({super.key});

  @override
  State<CaregiverCalmingPage> createState() => _CaregiverCalmingPageState();
}

class _CaregiverCalmingPageState extends State<CaregiverCalmingPage> {
  String? _patientId;
  List<CalmingItemModel> items = [];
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
      items = patientId == null ? [] : PatientDataService.getCalmingItems(patientId);
      _loading = false;
    });
  }

  Future<void> _addItem() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CaregiverAddCalmingPage()),
    );
    if (result == true) _load();
  }

  Future<void> _editItem(CalmingItemModel item) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CaregiverAddCalmingPage(item: item)),
    );
    if (result == true) _load();
  }

  Future<void> _deleteItem(int index) async {
    if (_patientId == null) return;
    final item = items[index];
    await PatientDataService.deleteCalmingItem(_patientId!, item.id);
    if (mounted) setState(() => items.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(title: l10n.calmingPage),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        backgroundColor: AppColors.success,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addItem),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  final item = items[i];
                  final style = _typeStyles[item.type] ??
                      (Icons.graphic_eq_rounded, AppColors.primary, AppColors.primaryLight);
                  return AppListCard(
                    child: Row(
                      children: [
                        IconBadge(icon: style.$1, color: style.$2, background: style.$3),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: style.$3,
                                  borderRadius: BorderRadius.circular(AppRadius.chip),
                                ),
                                child: Text(_typeLabel(l10n, item.type),
                                    style: TextStyle(
                                        fontSize: 12, fontWeight: FontWeight.w700, color: style.$2)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: AppColors.textSecondary),
                          onPressed: () => _editItem(item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                          onPressed: () => _deleteItem(i),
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