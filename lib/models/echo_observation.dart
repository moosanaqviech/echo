import 'package:cloud_firestore/cloud_firestore.dart';

class EchoObservation {
  final String text;
  final DateTime generatedAt;
  final int entriesConsidered;

  const EchoObservation({
    required this.text,
    required this.generatedAt,
    required this.entriesConsidered,
  });

  Map<String, dynamic> toMap() => {
        'text': text,
        'generatedAt': Timestamp.fromDate(generatedAt),
        'entriesConsidered': entriesConsidered,
      };

  factory EchoObservation.fromMap(Map<String, dynamic> d) => EchoObservation(
        text: d['text'] as String,
        generatedAt: (d['generatedAt'] as Timestamp).toDate(),
        entriesConsidered: d['entriesConsidered'] as int,
      );

  bool get isStale =>
      DateTime.now().difference(generatedAt) > const Duration(hours: 24);
}