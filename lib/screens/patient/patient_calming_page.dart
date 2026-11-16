import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/calming_item_model.dart';
import '../../services/patient_data_service.dart';
import '../../l10n/app_localizations.dart';

const _typeStyles = {
  CalmingItemModel.typeAudio: (
    Icons.music_note_rounded,
    AppColors.caregiver,
    AppColors.caregiverLight,
  ),
  CalmingItemModel.typeVideo: (
    Icons.videocam_rounded,
    AppColors.primary,
    AppColors.primaryLight,
  ),
};

(IconData, Color, Color) _styleFor(String type) {
  return _typeStyles[type] ??
      _typeStyles[CalmingItemModel.typeAudio]!;
}

String _typeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case CalmingItemModel.typeAudio:
      return l10n.audio;
    case CalmingItemModel.typeVideo:
      return l10n.video;
    default:
      return type;
  }
}

class PatientCalmingPage extends StatefulWidget {
  const PatientCalmingPage({super.key});

  @override
  State<PatientCalmingPage> createState() =>
      _PatientCalmingPageState();
}

class _PatientCalmingPageState extends State<PatientCalmingPage> {
  List<CalmingItemModel> items = [];

  @override
  void initState() {
    super.initState();

    final patientId = PatientDataService.getActivePatientId();

    items = patientId == null
        ? []
        : PatientDataService.getCalmingItems(patientId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: SimpleTopBar(title: l10n.calmDown),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              l10n.chooseSomethingHelpFeelRelaxed,
              maxLines: 2,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            for (final item in items) ...[
              AppListCard(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CalmingSessionPage(item: item),
                    ),
                  );
                },
                child: Row(
                  children: [
                    IconBadge(
                      icon: _styleFor(item.type).$1,
                      color: _styleFor(item.type).$2,
                      background: _styleFor(item.type).$3,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _typeLabel(l10n, item.type),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class CalmingSessionPage extends StatefulWidget {
  final CalmingItemModel item;

  const CalmingSessionPage({
    super.key,
    required this.item,
  });

  @override
  State<CalmingSessionPage> createState() =>
      _CalmingSessionPageState();
}

class _CalmingSessionPageState extends State<CalmingSessionPage> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<StreamSubscription<dynamic>> _audioSubscriptions = [];

  VideoPlayerController? _video;

  bool _audioPlaying = false;
  bool _audioLoaded = false;
  bool _audioCompleted = false;
  bool _videoReady = false;
  bool _busy = false;
  bool _seeking = false;
  bool _failed = false;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  double? _dragPositionMs;

  bool get isVideo => widget.item.isVideo;

  IconData get _icon => _styleFor(widget.item.type).$1;
  Color get _color => _styleFor(widget.item.type).$2;
  Color get _background => _styleFor(widget.item.type).$3;

  bool get _isPlaying {
    return isVideo
        ? (_video?.value.isPlaying ?? false)
        : _audioPlaying;
  }

  Duration get _currentPosition {
    return isVideo
        ? (_video?.value.position ?? Duration.zero)
        : _position;
  }

  Duration get _totalDuration {
    return isVideo
        ? (_video?.value.duration ?? Duration.zero)
        : _duration;
  }

  bool get _mediaReady {
    return isVideo ? _videoReady : _audioLoaded;
  }

  bool get _canPlay {
    return !_failed && !_busy && !_seeking && _mediaReady;
  }

  bool get _canSeek {
    return _canPlay && _totalDuration.inMilliseconds > 0;
  }

  @override
  void initState() {
    super.initState();

    if (isVideo) {
      _initVideo();
    } else {
      _initAudioListeners();
      _initAudio();
    }
  }

  void _initAudioListeners() {
    _audioSubscriptions.add(
      _audioPlayer.onDurationChanged.listen((duration) {
        if (!mounted) return;

        setState(() {
          _duration = duration;
        });
      }),
    );

    _audioSubscriptions.add(
      _audioPlayer.onPositionChanged.listen((position) {
        if (!mounted || _seeking || _audioCompleted) return;

        setState(() {
          _position = position;
        });
      }),
    );

    _audioSubscriptions.add(
      _audioPlayer.onPlayerStateChanged.listen((state) {
        if (!mounted) return;

        setState(() {
          _audioPlaying = state == PlayerState.playing;
        });
      }),
    );

    _audioSubscriptions.add(
      _audioPlayer.onPlayerComplete.listen((_) {
        if (!mounted) return;

        setState(() {
          _audioPlaying = false;
          _audioCompleted = true;
          _position = _duration;
        });
      }),
    );
  }

  void _reportError() {
    if (!mounted) return;

    setState(() {
      _failed = true;
      _busy = false;
      _dragPositionMs = null;
    });
  }

  String _getMediaPath() {
    final path = widget.item.mediaPath;

    if (path == null || path.trim().isEmpty) {
      throw Exception('No media path was saved for this item.');
    }

    return path;
  }

  Future<File> _validateLocalFile(String path) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'Local device file playback is not supported here.',
      );
    }

    final uri = Uri.tryParse(path);

    final isWindowsPath =
        RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path);

    if (uri != null &&
        uri.hasScheme &&
        uri.scheme != 'file' &&
        !isWindowsPath) {
      throw UnsupportedError('Expected a local file path.');
    }

    final File file;

    if (uri != null && uri.scheme == 'file') {
      file = File.fromUri(uri);
    } else {
      file = File(path);
    }

    if (!await file.exists()) {
      throw FileSystemException(
        'The saved media file does not exist.',
        file.path,
      );
    }

    if (await file.length() == 0) {
      throw Exception('The selected media file is empty.');
    }

    return file;
  }

  Future<void> _initAudio() async {
    try {
      final path = _getMediaPath();

      late final Source source;

      if (widget.item.isAsset) {
        final assetPath = path.startsWith('assets/')
            ? path.substring('assets/'.length)
            : path;

        source = AssetSource(assetPath);
      } else {
        final file = await _validateLocalFile(path);

        if (!mounted) return;

        source = DeviceFileSource(file.path);
      }

      await _audioPlayer.setReleaseMode(ReleaseMode.stop);

      if (!mounted) return;

      await _audioPlayer.setSource(source);

      if (!mounted) return;

      final duration = await _audioPlayer.getDuration();

      if (!mounted) return;

      setState(() {
        _audioLoaded = true;

        if (duration != null) {
          _duration = duration;
        }
      });
    } catch (_) {
      _reportError();
    }
  }

  Future<void> _initVideo() async {
    try {
      final path = _getMediaPath();

      late final VideoPlayerController controller;

      if (widget.item.isAsset) {
        controller = VideoPlayerController.asset(path);
      } else {
        final file = await _validateLocalFile(path);

        if (!mounted) return;

        controller = VideoPlayerController.file(file);
      }

      _video = controller;
      controller.addListener(_onVideoChanged);

      await controller.initialize();

      if (!mounted || _failed) return;

      if (controller.value.hasError) {
        throw Exception(
          controller.value.errorDescription ??
              'Video initialization failed.',
        );
      }

      setState(() {
        _videoReady = true;
      });
    } catch (_) {
      _reportError();
    }
  }

  void _onVideoChanged() {
    if (!mounted) return;

    final controller = _video;

    if (controller == null) return;

    if (controller.value.hasError) {
      if (!_failed) {
        _reportError();
      }

      return;
    }

    setState(() {});
  }

  Future<void> _toggle() async {
    if (!_canPlay) return;

    setState(() {
      _busy = true;
    });

    try {
      if (isVideo) {
        final controller = _video;

        if (controller == null) {
          throw Exception('Video player is not initialized.');
        }

        if (controller.value.isPlaying) {
          await controller.pause();
        } else {
          if (controller.value.position >= controller.value.duration) {
            await controller.seekTo(Duration.zero);
          }

          if (!mounted) return;

          await controller.play();
        }
      } else {
        if (_audioPlaying) {
          await _audioPlayer.pause();
        } else {
          if (_audioCompleted ||
              (_duration > Duration.zero &&
                  _position >= _duration)) {
            await _audioPlayer.seek(Duration.zero);

            if (!mounted) return;

            setState(() {
              _audioCompleted = false;
              _position = Duration.zero;
            });
          }

          await _audioPlayer.resume();
        }
      }
    } catch (_) {
      _reportError();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _seekTo(Duration target) async {
    if (!_canSeek) return;

    final totalMilliseconds = _totalDuration.inMilliseconds;

    final milliseconds = target.inMilliseconds
        .clamp(0, totalMilliseconds)
        .toInt();

    final position = Duration(milliseconds: milliseconds);

    setState(() {
      _seeking = true;
    });

    try {
      if (isVideo) {
        final controller = _video;

        if (controller == null) return;

        await controller.seekTo(position);
      } else {
        await _audioPlayer.seek(position);

        if (!mounted) return;

        setState(() {
          _position = position;
          _audioCompleted = milliseconds >= totalMilliseconds;
        });
      }
    } catch (_) {
      _reportError();
    } finally {
      if (mounted) {
        setState(() {
          _seeking = false;
          _dragPositionMs = null;
        });
      }
    }
  }

  Future<void> _skip(int seconds) async {
    await _seekTo(
      _currentPosition + Duration(seconds: seconds),
    );
  }

  String _formatTime(Duration duration) {
    final totalSeconds = duration.inSeconds < 0
        ? 0
        : duration.inSeconds;

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds ~/ 60) % 60;
    final seconds = totalSeconds % 60;

    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');

    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  @override
  void dispose() {
    for (final subscription in _audioSubscriptions) {
      subscription.cancel();
    }

    _audioPlayer.dispose();

    _video?.removeListener(_onVideoChanged);
    _video?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;

    return Scaffold(
      backgroundColor: _background,
      appBar: SimpleTopBar(
        title: item.title,
        color: _color,
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 24),

                    if (_failed)
                      _buildError(l10n)
                    else if (isVideo)
                      _buildVideo()
                    else
                      _buildAudioArtwork(),

                    const SizedBox(height: 30),

                    Text(
                      item.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _typeLabel(l10n, item.type),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),

                    const SizedBox(height: 30),

                    if (!_failed)
                      _buildPlayerControls(),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAudioArtwork() {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        color: _color.withOpacity(0.18),
        shape: BoxShape.circle,
      ),
      child: !_audioLoaded
          ? Center(
              child: CircularProgressIndicator(
                color: _color,
              ),
            )
          : Icon(
              _icon,
              size: 100,
              color: _color,
            ),
    );
  }

  Widget _buildPlayerControls() {
    final duration = _totalDuration;
    final durationMs = duration.inMilliseconds;

    final rawPositionMs = _dragPositionMs ??
        _currentPosition.inMilliseconds.toDouble();

    final positionMs = durationMs > 0
        ? rawPositionMs.clamp(0.0, durationMs.toDouble()).toDouble()
        : 0.0;

    final displayedPosition = Duration(
      milliseconds: positionMs.round(),
    );

    return Column(
      children: [
        Slider(
          min: 0,
          max: durationMs > 0 ? durationMs.toDouble() : 1.0,
          value: positionMs,
          activeColor: _color,
          inactiveColor: Colors.white,
          onChangeStart: _canSeek
              ? (value) {
                  setState(() {
                    _dragPositionMs = value;
                  });
                }
              : null,
          onChanged: _canSeek
              ? (value) {
                  setState(() {
                    _dragPositionMs = value;
                  });
                }
              : null,
          onChangeEnd: _canSeek
              ? (value) {
                  _seekTo(
                    Duration(milliseconds: value.round()),
                  );
                }
              : null,
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTime(displayedPosition),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                _formatTime(duration),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: IconButton(
                  tooltip: 'Backward 10 seconds',
                  onPressed: _canSeek ? () => _skip(-10) : null,
                  icon: const Icon(Icons.replay_10_rounded),
                  iconSize: 42,
                  color: _color,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),

            SizedBox(
              width: 88,
              height: 88,
              child: ElevatedButton(
                onPressed: _canPlay ? _toggle : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _color,
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                ),
                child: _busy || _seeking || !_mediaReady
                    ? const SizedBox(
                        width: 30,
                        height: 30,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
              ),
            ),

            Expanded(
              child: Center(
                child: IconButton(
                  tooltip: 'Forward 10 seconds',
                  onPressed: _canSeek ? () => _skip(10) : null,
                  icon: const Icon(Icons.forward_10_rounded),
                  iconSize: 42,
                  color: _color,
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: _canSeek
              ? () => _seekTo(Duration.zero)
              : null,
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Restart'),
          style: TextButton.styleFrom(
            foregroundColor: _color,
          ),
        ),
      ],
    );
  }

  Widget _buildError(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.couldNotPlayThisFile,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildVideo() {
    if (!_videoReady) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final controller = _video!;
    final ratio = controller.value.aspectRatio;

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 320,
          ),
          child: AspectRatio(
            aspectRatio: ratio > 0 ? ratio : 16 / 9,
            child: GestureDetector(
              onTap: _toggle,
              child: VideoPlayer(controller),
            ),
          ),
        ),
      ),
    );
  }
}