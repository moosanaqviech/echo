import 'package:cloud_firestore/cloud_firestore.dart';

enum EntryCategory { reflection, gratitude, vent, win, freeForm }

class JournalEntry {
  final String id;
  final DateTime createdAt;
  final int durationSeconds;
  final String rawTranscript;
  final String polishedBody;
  final String title;
  final String? caveatLine;
  final List<String> tags;
  final EntryCategory category;
  final String? echoNoticed;
  final String? audioUrl;
  final String? language;

  const JournalEntry({
    required this.id,
    required this.createdAt,
    required this.durationSeconds,
    required this.rawTranscript,
    required this.polishedBody,
    required this.title,
    this.caveatLine,
    this.tags = const [],
    required this.category,
    this.echoNoticed,
    this.audioUrl,
    this.language,
  });

  int get readMinutes =>
      (polishedBody.split(RegExp(r'\s+')).length / 200).ceil().clamp(1, 99);

  Map<String, dynamic> toMap() => {
        'createdAt': Timestamp.fromDate(createdAt),
        'durationSeconds': durationSeconds,
        'rawTranscript': rawTranscript,
        'polishedBody': polishedBody,
        'title': title,
        'caveatLine': caveatLine,
        'tags': tags,
        'category': category.name,
        'echoNoticed': echoNoticed,
        'audioUrl': audioUrl,
      };

  factory JournalEntry.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return JournalEntry(
      id: doc.id,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      durationSeconds: d['durationSeconds'] as int,
      rawTranscript: d['rawTranscript'] as String? ?? '',
      polishedBody: d['polishedBody'] as String,
      title: d['title'] as String,
      caveatLine: d['caveatLine'] as String?,
      tags: (d['tags'] as List?)?.cast<String>() ?? const [],
      category: EntryCategory.values.firstWhere(
        (c) => c.name == d['category'],
        orElse: () => EntryCategory.freeForm,
      ),
      echoNoticed: d['echoNoticed'] as String?,
      audioUrl: d['audioUrl'] as String?,
    );
  }
}