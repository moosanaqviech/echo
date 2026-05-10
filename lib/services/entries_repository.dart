import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/entry.dart';

class EntriesRepository {
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore.instance
      .collection('users')
      .doc(_uid)
      .collection('entries');

  Stream<List<JournalEntry>> watch() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(JournalEntry.fromDoc).toList());

  Future<String> _uploadAudio(String localPath) async {
    final file = File(localPath);
    if (!file.existsSync()) return '';
    final fileName = localPath.split('/').last;
    final ref = FirebaseStorage.instance.ref('users/$_uid/audio/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  /// Saves an entry. Uploads audio in the background — entry is written
  /// immediately so the UI doesn't wait on the audio upload.
  Future<JournalEntry> save(JournalEntry entry, {String? localAudioPath}) async {
    final docRef = await _col.add(entry.toMap());
    final saved = JournalEntry(
      id: docRef.id,
      createdAt: entry.createdAt,
      durationSeconds: entry.durationSeconds,
      rawTranscript: entry.rawTranscript,
      polishedBody: entry.polishedBody,
      title: entry.title,
      caveatLine: entry.caveatLine,
      tags: entry.tags,
      category: entry.category,
      echoNoticed: entry.echoNoticed,
    );

    // Fire-and-forget audio upload.
    if (localAudioPath != null) {
      _uploadAudio(localAudioPath).then((url) {
        if (url.isNotEmpty) docRef.update({'audioUrl': url});
      }).catchError((_) {/* audio upload is non-critical */});
    }
    return saved;
  }

  Future<void> delete(String entryId) => _col.doc(entryId).delete();
}