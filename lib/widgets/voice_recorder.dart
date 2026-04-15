import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:record/record.dart';

import '../services/voice_service.dart';
import '../theme/app_colors.dart';

/// Real mic recorder that asks for permission, records to m4a,
/// reports audio path + duration via [onComplete].
class VoiceRecorder extends StatefulWidget {
  const VoiceRecorder({
    super.key,
    required this.onComplete,
    this.onError,
  });

  final void Function(String audioPath, Duration duration) onComplete;
  final ValueChanged<String>? onError;

  @override
  State<VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends State<VoiceRecorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  StreamSubscription<Amplitude>? _ampSub;

  String? _path;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  double _level = 0; // 0..1
  bool _starting = false;
  bool _recording = false;
  bool _paused = false;

  // Playback
  bool _playing = false;
  StreamSubscription<PlayerState>? _playerSub;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _playerSub = VoiceService.instance.state.listen((s) {
      if (!mounted) return;
      setState(() => _playing = s == PlayerState.playing);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ampSub?.cancel();
    _playerSub?.cancel();
    _pulse.dispose();
    VoiceService.instance.stop();
    super.dispose();
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    HapticFeedback.lightImpact();
    try {
      final path = await VoiceService.instance.startRecording();
      _path = path;
      _elapsed = Duration.zero;
      _pulse.repeat(reverse: true);
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (!mounted) return;
        setState(() => _elapsed += const Duration(milliseconds: 200));
      });
      _ampSub = VoiceService.instance.amplitudeStream.listen((a) {
        if (!mounted) return;
        // Amplitude is in dB, typically -60..0. Map to 0..1.
        final db = a.current;
        final norm = ((db + 45) / 45).clamp(0.0, 1.0);
        setState(() => _level = norm);
      });
      setState(() {
        _recording = true;
        _paused = false;
      });
    } catch (e) {
      widget.onError?.call(e.toString());
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _stop() async {
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    _ampSub?.cancel();
    _pulse.stop();
    _pulse.value = 0;
    final p = await VoiceService.instance.stopRecording();
    setState(() {
      _recording = false;
      _paused = false;
      _path = p;
    });
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    _ampSub?.cancel();
    _pulse.stop();
    await VoiceService.instance.cancelRecording();
    if (!mounted) return;
    setState(() {
      _recording = false;
      _paused = false;
      _path = null;
      _elapsed = Duration.zero;
    });
  }

  Future<void> _playPause() async {
    if (_path == null) return;
    if (_playing) {
      await VoiceService.instance.pause();
    } else {
      await VoiceService.instance.play(_path!);
    }
  }

  void _submit() {
    if (_path != null) {
      widget.onComplete(_path!, _elapsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasRecording = !_recording && _path != null && _elapsed.inMilliseconds > 0;

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) {
                  final scale =
                      1 + (_pulse.value * 0.25 + _level * 0.25);
                  return Container(
                    width: 110 * scale,
                    height: 110 * scale,
                    decoration: BoxDecoration(
                      color: AppColors.brand
                          .withValues(alpha: 0.08 + _level * 0.18),
                      shape: BoxShape.circle,
                    ),
                  );
                },
              ),
              GestureDetector(
                onTap: () {
                  if (_recording) {
                    _stop();
                  } else if (!hasRecording) {
                    _start();
                  }
                },
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: _recording ? AppColors.red : cs.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.brand.withValues(alpha: 0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand.withValues(alpha: 0.25),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    _recording ? LucideIcons.square : LucideIcons.mic,
                    size: 34,
                    color: _recording ? Colors.white : AppColors.brand,
                  ),
                ),
              ),
              if (hasRecording)
                Positioned(
                  right: 2,
                  top: 20,
                  child: IconButton(
                    tooltip: 'Discard',
                    icon: const Icon(LucideIcons.x),
                    onPressed: _cancel,
                  ),
                ),
              if (hasRecording)
                Positioned(
                  left: 2,
                  top: 20,
                  child: IconButton(
                    tooltip: _playing ? 'Pause' : 'Play',
                    icon: Icon(_playing ? LucideIcons.pause : LucideIcons.play),
                    onPressed: _playPause,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _formatDuration(_elapsed),
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
        const SizedBox(height: 4),
        Text(
          _recording
              ? 'Recording — tap to stop'
              : hasRecording
                  ? 'Preview your recording'
                  : _starting
                      ? 'Starting…'
                      : 'Tap the mic to record',
          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6)),
        ),
        if (hasRecording) ...[
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _submit,
            child: const Text('Save voice note'),
          ),
        ],
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
