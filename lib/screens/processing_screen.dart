import 'package:flutter/material.dart';
import '../models/entry.dart';
import '../services/claude_service.dart';
import '../services/entries_repository.dart';
import '../services/whisper_service.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import 'entry_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String audioPath;
  final int durationSeconds;
  const ProcessingScreen({super.key, required this.audioPath, required this.durationSeconds});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  String _status = 'transcribing';

  @override
  void initState() {
    super.initState();
    _process();
  }

  Future<void> _process() async {
  try {
    final transcript = await WhisperService().transcribe(widget.audioPath);
    if (!mounted) return;
    setState(() => _status = 'composing');

    final polish = await ClaudeService().polish(transcript);
    if (!mounted) return;

    final draft = JournalEntry(
            id: '',
            createdAt: DateTime.now(),
            durationSeconds: widget.durationSeconds,
            rawTranscript: transcript,
            polishedBody: polish.polishedBody,
            title: polish.title,
            caveatLine: polish.caveatLine,
            tags: polish.tags,
            category: polish.category,
            echoNoticed: polish.echoNoticed,
            language: polish.language,
          );

    final saved = await EntriesRepository().save(draft, localAudioPath: widget.audioPath);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => EntryScreen(entry: saved)),
    );
  } catch (e) {
    if (!mounted) return;
    setState(() => _status = 'error: $e');
  }
}

  String get _statusText => switch (_status) {
        'transcribing' => 'transcribing…',
        'composing' => 'echo is composing…',
        _ => _status,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 28, height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(EchoColors.ochre),
                ),
              ),
              const SizedBox(height: 32),
              Text(_statusText, style: EchoType.serifItalic(size: 18)),
            ],
          ),
        ),
      ),
    );
  }
}