import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'preferences_service.dart';

class WhisperService {
  static const _endpoint =
      'https://api.groq.com/openai/v1/audio/transcriptions';

  /// Short, neutral sentence in the target script. Whisper uses this as a
  /// style/script hint for its output. Content doesn't matter — only the
  /// script does. Keep them generic so they don't bias vocabulary.
  static const _scriptHints = <String, String>{
    'hi': 'यह एक डायरी प्रविष्टि है।',          // Devanagari
    'ur': 'یہ ایک ڈائری اندراج ہے۔',           // Nastaliq (Urdu)
    'ar': 'هذه مذكرة يومية.',                  // Arabic
    'zh': '这是一篇日记。',                       // Simplified Chinese
    'ja': 'これは日記の一節です。',                // Japanese
    'ko': '이것은 일기 항목입니다.',              // Korean
    'ru': 'Это запись из дневника.',           // Cyrillic
    'th': 'นี่คือบันทึกประจำวัน',                // Thai
    'he': 'זוהי רשומה מיומן.',                  // Hebrew
    'bn': 'এটি একটি ডায়েরি এন্ট্রি।',           // Bengali
    'ta': 'இது ஒரு நாட்குறிப்பு பதிவு.',         // Tamil
    // Latin-script languages don't need a hint — Whisper defaults there.
  };

  Future<String> transcribe(String filePath) async {
    final key = dotenv.env['GROQ_API_KEY']!;
    final preferredLang = await PreferencesService().getPreferredLanguage();

    final req = http.MultipartRequest('POST', Uri.parse(_endpoint))
      ..headers['Authorization'] = 'Bearer $key'
      ..fields['model'] = 'whisper-large-v3'
      ..fields['response_format'] = 'text'
      ..fields['temperature'] = '0'
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    if (preferredLang != null) {
      req.fields['language'] = preferredLang;
      final hint = _scriptHints[preferredLang];
      if (hint != null) {
        req.fields['prompt'] = hint;
      }
    }

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      throw Exception('Groq Whisper failed (${streamed.statusCode}): $body');
    }
    return body.trim();
  }
}