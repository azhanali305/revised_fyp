import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/memory_model.dart';
import '../../services/patient_data_service.dart';
import '../../services/face_recognition_service.dart';
import '../../l10n/app_localizations.dart';

enum _ScanState {
  idle,
  scanning,
  matched,
  noMatch,
  error,
}

class FaceScanPage extends StatefulWidget {
  const FaceScanPage({super.key});

  @override
  State<FaceScanPage> createState() => _FaceScanPageState();
}

class _FaceScanPageState extends State<FaceScanPage> {
  _ScanState state = _ScanState.idle;

  String? errorMessage;
  FaceMatch? result;

  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  CameraLensDirection _lensDirection = CameraLensDirection.back;

  Future<void>? _initFuture;
  bool _isSwitchingCamera = false;

  @override
  void initState() {
    super.initState();
    _initFuture = _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw Exception('No cameras available');
      }

      final camera = _cameras.firstWhere(
        (c) => c.lensDirection == _lensDirection,
        orElse: () => _cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        state = _ScanState.error;
        errorMessage =
            AppLocalizations.of(context)!.couldntAccessCameraCheckCameraPermission;
      });
    }
  }

  bool get _hasBothCameras {
    final hasFront = _cameras.any((c) => c.lensDirection == CameraLensDirection.front);
    final hasBack = _cameras.any((c) => c.lensDirection == CameraLensDirection.back);
    return hasFront && hasBack;
  }

  Future<void> _switchCamera() async {
    if (_isSwitchingCamera) return;

    if (!_hasBothCameras) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.deviceDoesHaveBothFrontBack),
        ),
      );
      return;
    }

    setState(() => _isSwitchingCamera = true);

    try {
      final oldController = _controller;
      if (mounted) {
        setState(() => _controller = null);
      } else {
        _controller = null;
      }
      await oldController?.dispose();

      _lensDirection = _lensDirection == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      await _setupCamera();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        state = _ScanState.error;
        errorMessage = AppLocalizations.of(context)!.couldntSwitchCameraPleaseTryAgain;
      });
    } finally {
      if (mounted) {
        setState(() => _isSwitchingCamera = false);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    setState(() {
      state = _ScanState.scanning;
      errorMessage = null;
      result = null;
    });

    try {
      if (!FaceRecognitionService.isReady) {
        await FaceRecognitionService.init();
      }

      final shot = await controller.takePicture();
      final embedding = await FaceRecognitionService.generateEmbeddingFromFile(
        File(shot.path),
      );

      if (embedding == null) {
        if (!mounted) return;
        setState(() => state = _ScanState.noMatch);
        return;
      }

      final patientId = PatientDataService.getActivePatientId();
      final memories = patientId == null
          ? <MemoryModel>[]
          : PatientDataService.getMemories(patientId);

      final match = FaceRecognitionService.findBestMatch(
        embedding,
        memories,
      );

      if (!mounted) return;

      setState(() {
        result = match;
        state = match != null ? _ScanState.matched : _ScanState.noMatch;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        state = _ScanState.error;
        // Note: the raw exception is intentionally not shown to the user —
        // only a generic message is. Log `e` elsewhere if needed for debugging.
        errorMessage = AppLocalizations.of(context)!.somethingWentWrongPleaseTryAgain;
      });
    }
  }

  void _reset() {
    setState(() {
      state = _ScanState.idle;
      result = null;
      errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: kToolbarHeight + 18,
        title: Text(
          l10n.who,
          style: const TextStyle(color: Colors.white),
          maxLines: 1,
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FutureBuilder<void>(
                    future: _initFuture,
                    builder: (context, snapshot) {
                      final controller = _controller;
                      if (controller == null || !controller.value.isInitialized) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.grey.shade900,
                                Colors.black,
                              ],
                            ),
                          ),
                          child: _isSwitchingCamera
                              ? const Center(
                                  child: CircularProgressIndicator(color: Colors.white),
                                )
                              : null,
                        );
                      }
                      return CameraPreview(controller);
                    },
                  ),
                  Center(
                    child: Container(
                      width: 280,
                      height: 340,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: state == _ScanState.matched
                              ? AppColors.success
                              : Colors.white.withOpacity(0.7),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(170),
                      ),
                    ),
                  ),
                  if (state == _ScanState.scanning)
                    Positioned(
                      bottom: 40,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          const SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.scanning,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: SafeArea(
                      bottom: false,
                      child: GestureDetector(
                        onTap: _isSwitchingCamera ? null : _switchCamera,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            shape: BoxShape.circle,
                          ),
                          child: _isSwitchingCamera
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Icon(
                                  Icons.flip_camera_ios_rounded,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: _buildBottomPanel(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    switch (state) {
      case _ScanState.matched:
        if (result == null) return const SizedBox.shrink();
        return _MatchResult(
          memory: result!.memory,
          onScanAgain: _reset,
        );

      case _ScanState.noMatch:
        return _NoMatchResult(onScanAgain: _reset);

      case _ScanState.error:
        return _ErrorResult(
          message: errorMessage ?? l10n.somethingWentWrongPleaseTryAgain,
          onRetry: () {
            _reset();
            setState(() {
              _initFuture = _setupCamera();
            });
          },
        );

      case _ScanState.idle:
      case _ScanState.scanning:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.pointCameraPersonsFaceTapScan,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            BigPrimaryButton(
              label: state == _ScanState.scanning ? l10n.scanning : l10n.scanFace,
              icon: Icons.camera_alt_rounded,
              color: AppColors.danger,
              onTap: state == _ScanState.scanning ? () {} : _startScan,
            ),
          ],
        );
    }
  }
}

class _MatchResult extends StatefulWidget {
  final MemoryModel memory;
  final VoidCallback onScanAgain;

  const _MatchResult({
    required this.memory,
    required this.onScanAgain,
  });

  @override
  State<_MatchResult> createState() => _MatchResultState();
}

class _MatchResultState extends State<_MatchResult> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (!mounted) return;
      setState(() => _isPlaying = playerState == PlayerState.playing);
    });
  }

  Future<void> _playInfo() async {
    final voicePath = widget.memory.voiceNotePath;
    final l10n = AppLocalizations.of(context)!;

    if (voicePath == null || voicePath.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noVoiceInformationAvailablePerson)),
      );
      return;
    }

    final file = File(voicePath);
    if (!await file.exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.savedVoiceRecordingCouldFound)),
      );
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer.stop();
        return;
      }
      await _audioPlayer.play(DeviceFileSource(voicePath));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldPlayVoiceInformation)),
      );
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = widget.memory.photoPath;
    final hasPhoto = photoPath != null && File(photoPath).existsSync();
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            hasPhoto
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(photoPath),
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  )
                : const IconBadge(
                    icon: Icons.face_rounded,
                    color: AppColors.accent,
                    background: AppColors.accentLight,
                    size: 72,
                  ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.matchFound,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.memory.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    widget.memory.relation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: BigPrimaryButton(
                label: _isPlaying ? l10n.stopInfo : l10n.playInfo,
                icon: _isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                color: AppColors.primary,
                onTap: _playInfo,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: widget.onScanAgain,
            child: Text(
              l10n.scanAgain,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoMatchResult extends StatelessWidget {
  final VoidCallback onScanAgain;

  const _NoMatchResult({required this.onScanAgain});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.help_outline_rounded,
          color: AppColors.textSecondary,
          size: 48,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.weCouldntFindMatchPerson,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: BigPrimaryButton(
            label: l10n.scanAgain,
            icon: Icons.camera_alt_rounded,
            color: AppColors.danger,
            onTap: onScanAgain,
          ),
        ),
      ],
    );
  }
}

class _ErrorResult extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorResult({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        BigPrimaryButton(
          label: l10n.tryAgain,
          icon: Icons.refresh_rounded,
          color: AppColors.danger,
          onTap: onRetry,
        ),
      ],
    );
  }
}