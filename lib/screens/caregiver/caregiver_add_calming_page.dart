import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/calming_item_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../l10n/app_localizations.dart';

class CaregiverAddCalmingPage extends StatefulWidget {
  /// Pass null to add a new item, or an existing item to edit it.
  final CalmingItemModel? item;

  const CaregiverAddCalmingPage({super.key, this.item});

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
  bool get isEditing => widget.item != null;
  bool _isSaving = false;
  bool _isPickingFile = false;
  final titleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadExistingItem();
  }

  /// Fills the form with the saved values when editing.
  void _loadExistingItem() {
    final item = widget.item;
    if (item == null) return;

    titleController.text = item.title;
    selectedType = item.type;
    filePath = _originalPath;
  }

  /// The saved file of the item being edited (null when adding).
  String? get _originalPath {
    final item = widget.item;
    if (item == null) return null;
    return item.type == CalmingItemModel.typeVideo
        ? item.videoPath
        : item.audioPath;
  }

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

  void _selectType(String type) {
    if (selectedType == type) return;
    setState(() {
      selectedType = type;
      // A file picked for the other type is not valid here. When switching
      // back to the item's original type, restore its saved file.
      filePath = widget.item?.type == type ? _originalPath : null;
    });
  }

  Future<void> _pickFile() async {
    if (_isPickingFile || _isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final isVideo = _isVideo;
    final allowed = isVideo
        ? CalmingItemModel.videoExtensions
        : CalmingItemModel.audioExtensions;

    // Blocks saving and type changes until the file has been copied.
    setState(() => _isPickingFile = true);

    try {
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
          _showError(isVideo ? l10n.invalidVideoFile : l10n.invalidAudioFile);
        }
        return;
      }

      final saved = await PatientDataService.persistFile(
          path, isVideo ? 'calming_video' : 'calming_audio');
      if (!mounted) return;
      setState(() => filePath = saved);
    } catch (e) {
      if (mounted) _showError(l10n.couldSaveItem(e.toString()));
    } finally {
      if (mounted) setState(() => _isPickingFile = false);
    }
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
      final existing = widget.item;
      final patientId = existing?.patientId ??
          await PatientLookupService.getCurrentPatientId();
      if (patientId == null) {
        throw Exception('No patient found for this caregiver yet.');
      }

      // A built-in asset stays an asset unless its file is replaced.
      final isAsset = existing != null &&
          existing.isAsset &&
          existing.type == selectedType &&
          _originalPath == filePath;

      final item = CalmingItemModel(
        // Keep the same id and creation date when editing.
        id: existing?.id ?? PatientDataService.newId(),
        patientId: patientId,
        title: titleController.text.trim(),
        type: selectedType,
        audioPath: _isVideo ? null : filePath,
        videoPath: _isVideo ? filePath : null,
        isAsset: isAsset,
        createdAt: existing?.createdAt ?? DateTime.now(),
      );

      if (isEditing) {
        await PatientDataService.updateCalmingItem(item);
      } else {
        await PatientDataService.addCalmingItem(item);
      }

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
    final isBusy = _isSaving || _isPickingFile;
    return Scaffold(
      appBar: SimpleTopBar(
        title: isEditing ? l10n.editCalmingItem : l10n.addCalmingItem,
      ),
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
                    onSelected: isBusy ? null : (_) => _selectType(t.$1),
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
                  constraints: const BoxConstraints(minHeight: 110),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isPickingFile)
                        const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.success,
                          ),
                        )
                      else ...[
                        Icon(
                          fileAdded ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                          color: AppColors.success,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fileAdded
                              ? (_isVideo ? l10n.videoFileAdded : l10n.audioFileAdded)
                              : (_isVideo ? l10n.tapUploadVideoFile : l10n.tapUploadAudioFile),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success),
                        ),
                        if (fileAdded) ...[
                          const SizedBox(height: 4),
                          Text(
                            l10n.change,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              BigPrimaryButton(
                label: _isSaving ? l10n.saving : l10n.saveItem,
                icon: Icons.check_rounded,
                color: AppColors.success,
                onTap: isBusy ? () {} : _saveItem,
              ),
            ],
          ),
        ),
      ),
    );
  }
}