import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class RecorderService {
  final _recorder = AudioRecorder();
  String? _currentPath;
  DateTime? _startedAt;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/echo_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
      path: path,
    );
    _currentPath = path;
    _startedAt = DateTime.now();
  }

  /// Returns (filePath, durationSeconds).
  Future<(String, int)> stop() async {
    final path = await _recorder.stop();
    final secs = _startedAt == null ? 0 : DateTime.now().difference(_startedAt!).inSeconds;
    _startedAt = null;
    return (path ?? _currentPath ?? '', secs);
  }

  Future<void> dispose() => _recorder.dispose();
}