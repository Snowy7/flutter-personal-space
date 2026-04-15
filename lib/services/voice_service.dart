import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final _recorder = AudioRecorder();
  final _player = AudioPlayer();

  Future<bool> requestMic() async {
    final s = await Permission.microphone.request();
    return s.isGranted;
  }

  Future<String> startRecording() async {
    if (!await requestMic()) {
      throw StateError('Microphone permission denied');
    }
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/voice_${const Uuid().v4()}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
      path: path,
    );
    return path;
  }

  Future<String?> stopRecording() async => await _recorder.stop();

  Future<void> cancelRecording() async {
    final path = await _recorder.stop();
    if (path != null) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
  }

  Stream<Amplitude> get amplitudeStream =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 200));

  Future<void> play(String path) async {
    await _player.stop();
    await _player.play(DeviceFileSource(path));
  }

  Future<void> pause() async => _player.pause();
  Future<void> stop() async => _player.stop();

  Stream<Duration> get position => _player.onPositionChanged;
  Stream<Duration> get duration => _player.onDurationChanged;
  Stream<PlayerState> get state => _player.onPlayerStateChanged;

  Future<void> delete(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}
