import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/calming_item_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';

class CaregiverAddCalmingPage extends StatefulWidget {
  const CaregiverAddCalmingPage({super.key});

  @override
  State<CaregiverAddCalmingPage> createState() => _CaregiverAddCalmingPageState();
}

class _CaregiverAddCalmingPageState extends State<CaregiverAddCalmingPage> {
  final types = const [
    (CalmingItemModel.typeAudio, Icons.music_note_rounded),
    (CalmingItemModel.typeVideo, Icons.videocam_rounded),
  ];
  String selectedType = CalmingItemModel.typeAudio;
  String? filePath;
  bool get fileAdded => filePath != null;
  bool get _isVideo => selectedType == CalmingItemModel.typeVideo;
  bool _isSaving = false;
  final titleController = TextEditingController();

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  String _typeLabel(AppLocalizations l10n, String type) =>
      type == CalmingItemModel.typeVideo ? l10n.video : l10n.audio;

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context)!;
    final allowed = _isVideo
        ? CalmingItemModel.videoExtensions
        : CalmingItemModel.audioExtensions;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowed,
    );
    final picked = result?.files.single;
    final path = picked?.path;
    if (picked == null || path == null) return;

    // Some pickers ignore allowedExtensions, so check again ourselves and
    // refuse to upload anything that doesn't match the chosen type.
    final ext = (picked.extension ?? path.split('.').last).toLowerCase();
    if (!allowed.contains(ext)) {
      if (mounted) {
        _showError(_isVideo ? l10n.invalidVideoFile : l10n.invalidAudioFile);
      }
      return;
    }

    final saved = await PatientDataService.persistFile(
        path, _isVideo ? 'calming_video' : 'calming_audio');
    if (!mounted) return;
    setState(() => filePath = saved);
  }

  Future<void> _saveItem() async {
    final l10n = AppLocalizations.of(context)!;
    if (titleController.text.trim().isEmpty) {
      _showError(l10n.enterTitle);
      return;
    }
    if (filePath == null) {
      _showError(_isVideo ? l10n.uploadVideoFile : l10n.uploadAudioFile);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final patientId = await PatientLookupService.getCurrentPatientId();
      if (patientId == null) {
        throw Exception('No patient found for this caregiver yet.');
      }

      final item = CalmingItemModel(
        id: PatientDataService.newId(),
        patientId: patientId,
        title: titleController.text.trim(),
        type: selectedType,
        audioPath: _isVideo ? null : filePath,
        videoPath: _isVideo ? filePath : null,
        isAsset: false,
        createdAt: DateTime.now(),
      );

      await PatientDataService.addCalmingItem(item);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        _showError(l10n.couldSaveItem(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SimpleTopBar(title: l10n.addCalmingItem),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.type, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: types.map((t) {
                  final selected = selectedType == t.$1;
                  return ChoiceChip(
                    label: Text(_typeLabel(l10n, t.$1)),
                    avatar: Icon(t.$2, size: 18, color: selected ? Colors.white : AppColors.primary),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      if (selectedType != t.$1) {
                        selectedType = t.$1;
                        // A file picked for the other type is not valid here.
                        filePath = null;
                      }
                    }),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      side: BorderSide.none,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              Text(l10n.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: titleController,
                decoration: InputDecoration(hintText: l10n.eGOceanWaves),
              ),
              const SizedBox(height: 18),

              Text(l10n.uploadFile, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        fileAdded ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                        color: AppColors.success,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          fileAdded
                              ? (_isVideo ? l10n.videoFileAdded : l10n.audioFileAdded)
                              : (_isVideo ? l10n.tapUploadVideoFile : l10n.tapUploadAudioFile),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              BigPrimaryButton(
                label: _isSaving ? l10n.saving : l10n.saveItem,
                icon: Icons.check_rounded,
                color: AppColors.success,
                onTap: _isSaving ? () {} : _saveItem,
              ),
            ],
          ),
        ),
      ),
    );
  }
}