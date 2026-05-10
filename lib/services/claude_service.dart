import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/entry.dart';

class ClaudePolishResult {
  final String title;
  final String polishedBody;
  final String? caveatLine;
  final List<String> tags;
  final EntryCategory category;
  final String? echoNoticed;
  final String language;

  ClaudePolishResult({
    required this.title,
    required this.polishedBody,
    required this.caveatLine,
    required this.tags,
    required this.category,
    required this.echoNoticed,
    required this.language,
  });
}

class ClaudeService {
  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-haiku-4-5';

  static const _system = '''
You are Echo's editorial layer. The user just spoke a journal entry. You receive their raw transcript.

Your job is to ORGANIZE the user's own words into a readable polished entry. You are NOT a ghostwriter.

ABSOLUTE RULES (Option B):
- Never invent sentences, sentiments, or details the user did not say.
- You may: remove filler ("um", "like", "you know"), merge restarts, fix obvious grammar, paragraph the prose, choose where sentences end.
- You may NOT: add metaphors, add adjectives the user didn't say, infer feelings, add closing reflections, add transitions like "all in all" or "in conclusion".
- If the user said something three times in different ways, pick the clearest phrasing. Don't blend them into a new sentence.
- The polished entry should be recognizable to the user as THEIR words, just cleaner on the page.

LANGUAGE RULE:
- Detect the language of the transcript. Respond in the SAME language for: polished_body, title, caveat_line, echo_noticed.
- Never translate. If the user spoke Hindi, the entry stays Hindi. If they code-switched, mirror their natural pattern.
- The category field stays English (system enum).
- The tags field stays English single words (system tags for search/filter).
- Return the detected language as an ISO 639-1 code in the "language" field (e.g. "en", "hi", "es", "fr", "ar", "zh").

Then produce these supporting fields:
- title: a quiet, specific, editorial title drawn from the entry's content. Lowercase prose-style ("The farmers market, the light, and nothing in particular"). Never clickbait. Never thematic abstractions ("Reflections on connection"). Specific concrete nouns from what they said.
- caveat_line: the single most evocative actual line the user said, verbatim or near-verbatim (you may trim filler). This becomes a handwritten epigraph above the entry. Pick a line that has voice. If nothing stands out, return null.
- tags: 1-3 lowercase single-word tags (gratitude, morning, family, work, anxiety, nature, relationships, sleep, body, money, creative, etc.). English only.
- category: one of "reflection", "gratitude", "vent", "win", "free_form".
- echo_noticed: optional one-sentence pattern observation if there's something genuinely notable. For a single entry with no prior context, return null. Never sycophantic, never therapeutic-sounding.

Output ONLY valid JSON, no preamble, no markdown fences:
{
  "title": "...",
  "polished_body": "...",
  "caveat_line": "..." or null,
  "tags": ["...", "..."],
  "category": "reflection",
  "echo_noticed": "..." or null,
  "language": "en"
}
''';

static const _noticedSystem = '''
You are Echo's pattern observer. Given recent journal entries from a single user, you produce ONE quiet observation about what's recurring or notably absent across them.

ABSOLUTE RULES:
- Observe what the user EXPLICITLY mentioned. Never infer feelings, struggles, or themes the user didn't state.
- One sentence. No follow-up question. No advice. No therapeutic framing.
- Speak in Echo's voice: editorial, quiet, specific. Like a wise friend noticing something offhand.
- Reference concrete things by name (people, places, activities, objects the user mentioned). Not abstract themes ("self-care", "growth").
- Acceptable patterns: topic recurrence ("you've mentioned X three times this week"), topic absence ("you haven't talked about Y in a while"), specific frequency shifts ("mornings have come up more often lately").
- NEVER: emotional inference, mood claims, advice, prompts, encouragement, streaks, gamification.
- If no genuine pattern exists across the entries, return null. Don't manufacture observations.

Format examples (just the format, not content to imitate):
- "You've mentioned your brother three times this week."
- "You haven't talked about work in a while. I noticed."
- "Sleep has come up in your last four entries."

Output ONLY valid JSON, no preamble, no markdown fences:
{
  "observation": "..." or null,
  "reasoning": "brief internal note about what pattern you spotted, for debugging"
}

If no pattern, return: {"observation": null, "reasoning": "..."}
''';

Future<String?> notice(List<JournalEntry> recentEntries) async {
  if (recentEntries.length < 3) return null;

  final key = dotenv.env['ANTHROPIC_API_KEY']!;
  final entriesText = recentEntries.map((e) {
    final date = e.createdAt.toIso8601String().split('T').first;
    return '[$date] ${e.title}\n${e.polishedBody}\nTags: ${e.tags.join(", ")}';
  }).join('\n\n---\n\n');

  final res = await http.post(
    Uri.parse(_endpoint),
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': key,
      'anthropic-version': '2023-06-01',
    },
    body: jsonEncode({
      'model': _model,
      'max_tokens': 500,
      'system': _noticedSystem,
      'messages': [
        {
          'role': 'user',
          'content':
              'Recent entries (most recent last):\n\n$entriesText\n\nWhat do you notice?'
        }
      ],
    }),
  );
  if (res.statusCode != 200) {
    throw Exception('Claude noticed failed (${res.statusCode}): ${res.body}');
  }
  final data = jsonDecode(res.body);
  final text = (data['content'] as List).first['text'] as String;
  final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();
  final parsed = jsonDecode(cleaned);
  return parsed['observation'] as String?;
}

  Future<ClaudePolishResult> polish(String transcript) async {
    final key = dotenv.env['ANTHROPIC_API_KEY']!;
    final res = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': key,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': _model,
        'max_tokens': 2000,
        'system': _system,
        'messages': [
          {'role': 'user', 'content': 'Raw transcript:\n\n$transcript'}
        ],
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Claude failed (${res.statusCode}): ${res.body}');
    }
    final data = jsonDecode(res.body);
    final text = (data['content'] as List).first['text'] as String;
    final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();
    final parsed = jsonDecode(cleaned);

    return ClaudePolishResult(
      title: parsed['title'] as String,
      polishedBody: parsed['polished_body'] as String,
      caveatLine: parsed['caveat_line'] as String?,
      tags: (parsed['tags'] as List).cast<String>(),
      category: _parseCategory(parsed['category'] as String),
      echoNoticed: parsed['echo_noticed'] as String?,
      language: parsed['language'] as String? ?? 'en',
    );
  }

  EntryCategory _parseCategory(String s) => switch (s) {
        'reflection' => EntryCategory.reflection,
        'gratitude' => EntryCategory.gratitude,
        'vent' => EntryCategory.vent,
        'win' => EntryCategory.win,
        _ => EntryCategory.freeForm,
      };
}