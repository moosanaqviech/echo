import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/entry.dart';

class ExportService {
  Future<void> exportAsText(List<JournalEntry> entries) async {
    final buffer = StringBuffer();
    buffer.writeln('echo');
    buffer.writeln('${entries.length} entries');
    buffer.writeln('Exported ${DateFormat.yMMMMd().format(DateTime.now())}');
    buffer.writeln();
    buffer.writeln('---');
    buffer.writeln();

    for (final e in entries) {
      final date = DateFormat('EEEE, MMMM d, y').format(e.createdAt);
      final time = DateFormat('h:mm a').format(e.createdAt);
      buffer.writeln(date);
      buffer.writeln('$time · ${e.readMinutes} min read');
      buffer.writeln();
      if (e.caveatLine != null) {
        buffer.writeln('"${e.caveatLine}"');
        buffer.writeln();
      }
      buffer.writeln(e.title);
      buffer.writeln();
      buffer.writeln(e.polishedBody);
      if (e.tags.isNotEmpty) {
        buffer.writeln();
        buffer.writeln(e.tags.map((t) => '#$t').join(' '));
      }
      buffer.writeln();
      buffer.writeln('---');
      buffer.writeln();
    }

    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final file = File('${dir.path}/echo-export-$stamp.txt');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Echo entries — $stamp',
    );
  }
}