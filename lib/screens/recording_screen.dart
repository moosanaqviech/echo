import 'dart:async';
import 'package:flutter/material.dart';
import '../services/recorder_service.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import 'processing_screen.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});
  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  final _recorder = RecorderService();
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final ok = await _recorder.hasPermission();
    if (!ok) {
      if (mounted) Navigator.pop(context);
      return;
    }
    await _recorder.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
    });
    setState(() => _ready = true);
  }

 Future<void> _stop() async {
  _ticker?.cancel();
  final (path, secs) = await _recorder.stop();
  if (!mounted || path.isEmpty) return;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => ProcessingScreen(audioPath: path, durationSeconds: secs),
    ),
  );
}

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _stop,
                    child: Text('← back',
                        style: EchoType.monoLabel(size: 14, color: EchoColors.ink)),
                  ),
                  Text(_fmt(_elapsed),
                      style: EchoType.monoLabel(size: 14, color: EchoColors.ochre)),
                ],
              ),
              const SizedBox(height: 60),
              Text("I'm listening.", style: EchoType.serifItalic(size: 20)),
              const Spacer(),
              GestureDetector(
                onTap: _ready ? _stop : null,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: EchoColors.ochre,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: EchoColors.paper),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}