import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/big_action_tile.dart';
import '../../models/memory_model.dart';
import '../../l10n/app_localizations.dart';


class PatientMemoryDetailPage extends StatefulWidget {
  final MemoryModel memory;
  final Color color;
  final Color background;

  const PatientMemoryDetailPage({
    super.key,
    required this.memory,
    required this.color,
    required this.background,
  });

  @override
  State<PatientMemoryDetailPage> createState() => _PatientMemoryDetailPageState();
}

class _PatientMemoryDetailPageState extends State<PatientMemoryDetailPage> {
  final _player = AudioPlayer();
  bool isPlaying = false;

  bool get _hasVoiceNote => widget.memory.voiceNotePath != null;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => isPlaying = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (!_hasVoiceNote) return;

    if (isPlaying) {
      await _player.pause();
      setState(() => isPlaying = false);
      return;
    }

    await _player.play(DeviceFileSource(widget.memory.voiceNotePath!));
    setState(() => isPlaying = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final memory = widget.memory;

    return Scaffold(
      // Memory's own name — not translated.
      appBar: SimpleTopBar(title: memory.name),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              Container(
                height: 280,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: widget.background,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: memory.photoPath != null
                    ? Image.file(File(memory.photoPath!), fit: BoxFit.cover)
                    : Icon(Icons.image_rounded, size: 110, color: widget.color),
              ),
              const SizedBox(height: 22),
              Text(memory.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(memory.relation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 20),

              AppListCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.about,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    memory.description.isNotEmpty
                        // Caregiver's real description — not translated.
                        ? Text(memory.description, style: Theme.of(context).textTheme.bodyLarge)
                        : Text(
                            l10n.noDescriptionAddedYet,
                            maxLines: 2,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              BigPrimaryButton(
                label: !_hasVoiceNote
                    ? l10n.noVoiceRecording
                    : (isPlaying ? l10n.playing : l10n.playDescription),
                icon: !_hasVoiceNote
                    ? Icons.mic_off_rounded
                    : (isPlaying ? Icons.pause_rounded : Icons.volume_up_rounded),
                color: widget.color,
                onTap: _hasVoiceNote ? _togglePlayback : () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}