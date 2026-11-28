import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

import '../../l10n/app_localizations.dart';
import '../../models/memory_model.dart';
import '../../services/face_recognition_service.dart';
import '../../services/patient_data_service.dart';
import '../../services/patient_lookup_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';

class CaregiverAddMemoryPage extends StatefulWidget {
  /// Pass null to add a new memory, or an existing memory to edit it.
  final MemoryModel? memory;

  const CaregiverAddMemoryPage({super.key, this.memory});

  @override
  State<CaregiverAddMemoryPage> createState() => _CaregiverAddMemoryPageState();
}

class _CaregiverAddMemoryPageState extends State<CaregiverAddMemoryPage> {
  bool get isEditing => widget.memory != null;

  String? photoPath;
  bool get photoAdded => photoPath != null;

  List<double>? _faceEmbedding;
  bool _isProcessingPhoto = false;
  bool _photoHasNoDetectableFace = false;

  final _recorder = AudioRecorder();
  bool isRecording = false;
  String? recordingPath;
  bool get recordingSaved => recordingPath != null;

  bool _isSaving = false;

  final nameController = TextEditingController();
  final relationController = TextEditingController();
  final descriptionController = TextEditingController();

  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadExistingMemory();
  }

  /// Fills the form with the saved values when editing.
  void _loadExistingMemory() {
    final memory = widget.memory;
    if (memory == null) return;

    nameController.text = _textOrEmpty(memory.name);
    relationController.text = _textOrEmpty(memory.relation);
    descriptionController.text = _textOrEmpty(memory.description);
    photoPath = memory.photoPath;
    recordingPath = memory.voiceNotePath;
    _faceEmbedding = memory.faceEmbedding;
    _photoHasNoDetectableFace =
        memory.photoPath != null && memory.faceEmbedding == null;
  }

  String _textOrEmpty(String? value) => value ?? '';

  @override
  void dispose() {
    nameController.dispose();
    relationController.dispose();
    descriptionController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  void _showPhotoSourceSheet() {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded,
                  color: AppColors.primary),
              title: Text(l10n.takePhoto),
              onTap: () {
                Navigator.pop(sheetContext);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.primary),
              title: Text(l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    );
    if (picked == null) return;
    await _handlePickedPhoto(picked.path);
  }

  Future<void> _pickFromGallery() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = result?.files.single.path;
    if (path == null) return;
    await _handlePickedPhoto(path);
  }

  Future<void> _handlePickedPhoto(String rawPath) async {
    if (!mounted) return;
    setState(() => _isProcessingPhoto = true); // blocks Save while copying

    final String saved;
    try {
      saved = await PatientDataService.persistFile(rawPath, 'memory_photo');
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessingPhoto = false);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.couldSaveMemory(e.toString()))));
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      photoPath = saved;
      _faceEmbedding = null;
      _photoHasNoDetectableFace = false;
    });

    try {
      if (!FaceRecognitionService.isReady) {
        await FaceRecognitionService.init();
      }
      final embedding =
          await FaceRecognitionService.generateEmbeddingFromFile(File(saved));
      if (!mounted) return;
      setState(() {
        _faceEmbedding = embedding;
        _photoHasNoDetectableFace = embedding == null;
        _isProcessingPhoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _photoHasNoDetectableFace = true;
        _isProcessingPhoto = false;
      });
    }
  }

  Future<void> _toggleRecording() async {
    final l10n = AppLocalizations.of(context)!;
    if (isRecording) {
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        isRecording = false;
        if (path != null) recordingPath = path;
      });
      return;
    }

    if (!await _recorder.hasPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.microphonePermissionRequiredRecord)),
        );
      }
      return;
    }

    final docsPath = await PatientDataService.appDocumentsPath();
    final destPath =
        '$docsPath/voice_${DateTime.now().microsecondsSinceEpoch}.m4a';

    await _recorder.start(const RecordConfig(), path: destPath);
    if (!mounted) return;
    setState(() => isRecording = true);
  }

  Future<void> _saveMemory() async {
    final l10n = AppLocalizations.of(context)!;
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.enterMemoryName)));
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Finish an active recording so it is included in the saved memory.
      if (isRecording) {
        await _toggleRecording();
      }

      final existing = widget.memory;
      final patientId = existing?.patientId ??
          await PatientLookupService.getCurrentPatientId();
      if (patientId == null) {
        throw Exception('No patient found for this caregiver yet.');
      }

      final memory = MemoryModel(
        // Keep the same id and creation date when editing.
        id: existing?.id ?? PatientDataService.newId(),
        patientId: patientId,
        name: nameController.text.trim(),
        relation: relationController.text.trim(),
        photoPath: photoPath,
        description: descriptionController.text.trim(),
        voiceNotePath: recordingPath,
        createdAt: existing?.createdAt ?? DateTime.now(),
        faceEmbedding: _faceEmbedding,
      );

      if (isEditing) {
        await PatientDataService.updateMemory(memory);
      } else {
        await PatientDataService.addMemory(memory);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.couldSaveMemory(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildPhotoPicker(AppLocalizations l10n) {
    return GestureDetector(
      onTap: _isSaving || _isProcessingPhoto ? null : _showPhotoSourceSheet,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          // Taller box once a photo is added, so portraits are easy to see.
          height: photoAdded ? 320 : 200,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: photoAdded
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    // BoxFit.contain shows the whole photo without cropping.
                    Image.file(
                      File(photoPath!),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          size: 48,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    if (_isProcessingPhoto)
                      _buildProcessingOverlay(l10n)
                    else
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: _buildChangeChip(l10n),
                      ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_rounded,
                        size: 48, color: AppColors.primary),
                    const SizedBox(height: 10),
                    Text(
                      l10n.tapAddPhoto,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay(AppLocalizations l10n) {
    return Container(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.checkingPhoto,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChangeChip(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            l10n.change,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const labelStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: SimpleTopBar(title: isEditing ? l10n.editMemory : l10n.addMemory),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPhotoPicker(l10n),
              if (photoAdded &&
                  !_isProcessingPhoto &&
                  _photoHasNoDetectableFace) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 18, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.noFaceWasDetectedPhotoSo,
                        maxLines: 4,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 22),

              Text(l10n.name, style: labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(hintText: l10n.eGSarah),
              ),
              const SizedBox(height: 18),

              Text(l10n.relationCategory, style: labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: relationController,
                decoration:
                    InputDecoration(hintText: l10n.eGDaughterFavoritePlace),
              ),
              const SizedBox(height: 18),

              Text(l10n.description, style: labelStyle),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: l10n.writeShortSimpleDescriptionPatientHear,
                ),
              ),
              const SizedBox(height: 22),

              Text(l10n.voiceDescription, style: labelStyle),
              const SizedBox(height: 8),
              Text(
                l10n.recordVoiceDescribingPhotoPatientHear,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              AppListCard(
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isRecording
                            ? AppColors.dangerLight
                            : AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                        color:
                            isRecording ? AppColors.danger : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        isRecording
                            ? l10n.recording
                            : recordingSaved
                                ? l10n.recordingSaved
                                : l10n.noRecordingYet,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: _isSaving ? null : _toggleRecording,
                      child: Text(
                        isRecording ? l10n.stop : l10n.record,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              BigPrimaryButton(
                label: _isSaving ? l10n.saving : l10n.saveMemory,
                icon: Icons.check_rounded,
                color: AppColors.primary,
                onTap: _isSaving || _isProcessingPhoto ? () {} : _saveMemory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}