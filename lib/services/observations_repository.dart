import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/echo_observation.dart';
import '../models/entry.dart';
import 'claude_service.dart';

class ObservationsRepository {
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _doc => FirebaseFirestore.instance
      .collection('users')
      .doc(_uid)
      .collection('meta')
      .doc('current_observation');

  Future<EchoObservation?> getCurrent() async {
    final snap = await _doc.get();
    if (!snap.exists) return null;
    return EchoObservation.fromMap(snap.data()!);
  }

  Future<void> _save(EchoObservation obs) => _doc.set(obs.toMap());

  Future<void> _clear() => _doc.delete();

  /// Refreshes the observation if the cached one is stale or absent.
  /// Returns the current observation (which may be null if no pattern exists).
  Future<EchoObservation?> refreshIfNeeded(List<JournalEntry> entries) async {
    final current = await getCurrent();
    if (current != null && !current.isStale) return current;

    if (entries.length < 3) {
      if (current != null) await _clear();
      return null;
    }

    // Use the 10 most recent entries — enough to spot patterns, not so many
    // the prompt explodes.
    final recent = entries.take(10).toList();
    final text = await ClaudeService().notice(recent);

    if (text == null) {
      if (current != null) await _clear();
      return null;
    }

    final fresh = EchoObservation(
      text: text,
      generatedAt: DateTime.now(),
      entriesConsidered: recent.length,
    );
    await _save(fresh);
    return fresh;
  }
}