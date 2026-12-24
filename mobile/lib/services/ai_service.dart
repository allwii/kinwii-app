import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/database.dart';
import '../l10n/l10n.dart';

/// On-device AI with a template fallback.
///
/// iOS: Apple Foundation Models via the `kinwii/ai` method channel
/// (see ios/Runner/AppDelegate.swift). Android: Gemini Nano through ML Kit's
/// Prompt API (see android/.../KinwiiAi.kt), on phones that have it; on other
/// phones availability is "unsupported" and everything uses templates.
///
/// Every method returns a usable result whether or not AI is available.
/// Nothing ever leaves the device.
class AiService {
  AiService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('kinwii/ai');

  final MethodChannel _channel;
  bool? _available;

  /// The model's context window is small (~4K tokens), so inputs are capped.
  static const _maxInputChars = 6000;

  /// Whether on-device AI can run right now. Cached after the first check.
  Future<bool> isAvailable() async {
    if (_available != null) return _available!;
    try {
      final status = await _channel.invokeMethod<String>('availability');
      _available = status == 'available';
    } on MissingPluginException {
      _available = false;
    } on PlatformException {
      _available = false;
    }
    return _available!;
  }

  /// The app language in English (e.g. "German"), for the model's
  /// instructions: it writes plans and summaries in the user's language.
  static String get appLanguage {
    final l = L10n.locale;
    if (l.languageCode == 'zh') {
      return l.scriptCode == 'Hant' ? 'Traditional Chinese' : 'Simplified Chinese';
    }
    if (l.languageCode == 'pt') {
      return l.countryCode == 'PT' ? 'European Portuguese' : 'Brazilian Portuguese';
    }
    return _languageNames[l.languageCode] ?? 'English';
  }

  static const _languageNames = {
    'en': 'English', 'ar': 'Arabic', 'bn': 'Bangla', 'ca': 'Catalan',
    'cs': 'Czech', 'da': 'Danish', 'de': 'German', 'el': 'Greek',
    'es': 'Spanish', 'fi': 'Finnish', 'fr': 'French', 'gu': 'Gujarati',
    'he': 'Hebrew', 'hi': 'Hindi', 'hr': 'Croatian', 'hu': 'Hungarian',
    'id': 'Indonesian', 'it': 'Italian', 'ja': 'Japanese', 'kn': 'Kannada',
    'ko': 'Korean', 'ml': 'Malayalam', 'mr': 'Marathi', 'ms': 'Malay',
    'nb': 'Norwegian', 'nl': 'Dutch', 'or': 'Odia', 'pa': 'Punjabi',
    'pl': 'Polish', 'ro': 'Romanian', 'ru': 'Russian', 'sk': 'Slovak',
    'sl': 'Slovenian', 'sv': 'Swedish', 'ta': 'Tamil', 'te': 'Telugu',
    'th': 'Thai', 'tr': 'Turkish', 'uk': 'Ukrainian', 'ur': 'Urdu',
    'vi': 'Vietnamese',
  };

  static String get _writeInAppLanguage => ' Write everything in $appLanguage.';
  static const _writeInTheirLanguage =
      ' Write in the same language the person wrote in.';

  /// Ask the model for a list of `{kind, text}` items.
  Future<List<AiItem>?> _generate(String job, String instructions, String prompt) async {
    if (!await isAvailable()) return null;
    try {
      final result = await _channel.invokeMethod<List<Object?>>('generate', {
        'job': job,
        'instructions': instructions,
        'prompt': _truncate(prompt),
      });
      return result
          ?.whereType<Map<Object?, Object?>>()
          .map((m) => AiItem(
                kind: (m['kind'] as String? ?? '').trim().toLowerCase(),
                text: (m['text'] as String? ?? '').trim(),
              ))
          .where((i) => i.text.isNotEmpty)
          .toList();
    } on PlatformException catch (e) {
      debugPrint('On-device AI failed: ${e.message}');
      return null;
    }
  }

  // --- 1. Draft weekly priorities from a goal ---

  Future<AiResult<List<String>>> draftPriorities({
    required String goal,
    String? why,
    String? category,
    required int count,
    List<String> recentLearnings = const [],
  }) async {
    final items = await _generate(
      'priorities',
      'You help people turn a big goal into this week\'s priorities.$_writeInAppLanguage',
      [
        'Goal: $goal',
        'Return $count priorities.',
        if (why != null && why.isNotEmpty) 'Why it matters: $why',
        if (recentLearnings.isNotEmpty)
          'Recent learnings: ${recentLearnings.take(5).join('; ')}',
      ].join('\n'),
    );
    final ai = items?.map((i) => i.text).take(count).toList();
    if (ai != null && ai.isNotEmpty) return AiResult(ai, usedAi: true);
    return AiResult(_templatePriorities(goal, category, count), usedAi: false);
  }

  static List<String> _templatePriorities(
      String goal, String? category, int count) {
    final l = L10n.current;
    final templates = switch (category) {
      'business' => [l.aiPriorityBusiness1, l.aiPriorityBusiness2, l.aiPriorityBusiness3],
      'skill' => [l.aiPrioritySkill1, l.aiPrioritySkill2, l.aiPrioritySkill3],
      'fitness' => [l.aiPriorityFitness1, l.aiPriorityFitness2, l.aiPriorityFitness3],
      'career' => [l.aiPriorityCareer1, l.aiPriorityCareer2, l.aiPriorityCareer3],
      'money' => [l.aiPriorityMoney1, l.aiPriorityMoney2, l.aiPriorityMoney3],
      _ => [l.aiPriorityAny1(goal), l.aiPriorityAny2, l.aiPriorityAny3],
    };
    return templates.take(count).toList();
  }

  // --- 2. Sort a free write into learnings / mistakes / improvements ---

  Future<AiResult<List<({EntryKind kind, String text})>>> sortFreeWrite(
      String text) async {
    final items = await _generate(
      'sort',
      'You read a person\'s end-of-day journal and pull out what matters. '
          'Each sentence of the journal goes in at most one list. Write each '
          'item as one short first-person sentence, keeping their words where '
          'possible. Never invent anything that is not in the text.'
          '$_writeInTheirLanguage',
      text,
    );
    if (items != null) {
      final sorted = items
          .map((i) => (kind: _kindFrom(i.kind), text: i.text))
          .where((i) => i.kind != null)
          .map((i) => (kind: i.kind!, text: i.text))
          .toList();
      if (sorted.isNotEmpty) return AiResult(sorted, usedAi: true);
    }
    return AiResult(_heuristicSort(text), usedAi: false);
  }

  static EntryKind? _kindFrom(String kind) => switch (kind) {
        'learning' || 'learnings' || 'lesson' => EntryKind.learning,
        'mistake' || 'mistakes' => EntryKind.mistake,
        'improvement' || 'improvements' => EntryKind.improvement,
        'decision' || 'decisions' => EntryKind.decision,
        _ => null,
      };

  static final _mistakeWords = RegExp(
      r"\b(mistake|wrong|failed|fail|should have|shouldn't have|forgot|missed|wasted|procrastinat|didn't|did not|too late|distracted)",
      caseSensitive: false);
  static final _improveWords = RegExp(
      r"\b(next time|tomorrow|i will|i'll|going to|from now on|i should|plan to|need to|start)",
      caseSensitive: false);
  static final _decideWords = RegExp(
      r"\b(decided|decide to|decision|chose|chosen|committed to|opted|went with)",
      caseSensitive: false);
  static final _learnWords = RegExp(
      r'\b(learned|learnt|realized|realised|noticed|discovered|found out|turns out|understood|lesson|insight)',
      caseSensitive: false);

  /// The same keyword lists in the app's language (translated stems,
  /// matched anywhere since many languages have no word spaces). Null in
  /// English, where the lists above already apply.
  static RegExp? _localWords(String Function(AppLocalizations) pick) {
    if (L10n.locale.languageCode == 'en') return null;
    final words = pick(L10n.current)
        .split('|')
        .map((w) => w.trim())
        // Short Latin stems ("i", "to") would match almost any sentence.
        .where((w) => w.isNotEmpty && !(RegExp(r'^[a-z ]+$', caseSensitive: false).hasMatch(w) && w.length < 3))
        .map(RegExp.escape);
    if (words.isEmpty) return null;
    return RegExp('(${words.join('|')})', caseSensitive: false, unicode: true);
  }

  static bool _has(RegExp english, String Function(AppLocalizations) pick, String s) =>
      english.hasMatch(s) || (_localWords(pick)?.hasMatch(s) ?? false);

  /// Keyword-based fallback: splits into sentences and tags the ones that
  /// clearly read as a learning, mistake or improvement.
  static List<({EntryKind kind, String text})> _heuristicSort(String text) {
    final sentences = text
        .split(RegExp(r'(?<=[.!?؟।۔])\s+|(?<=[。！？])|\n+'))
        .map((s) => s.trim())
        // CJK sentences are short in characters.
        .where((s) => s.runes.length > 4);
    final result = <({EntryKind kind, String text})>[];
    for (final s in sentences) {
      final kind = _has(_decideWords, (l) => l.aiKeywordsDecision, s)
          ? EntryKind.decision
          : _has(_learnWords, (l) => l.aiKeywordsLearning, s)
          ? EntryKind.learning
          : _has(_mistakeWords, (l) => l.aiKeywordsMistake, s)
              ? EntryKind.mistake
              : _has(_improveWords, (l) => l.aiKeywordsImprovement, s)
                  ? EntryKind.improvement
                  : null;
      if (kind != null) result.add((kind: kind, text: s));
    }
    return result.take(8).toList();
  }

  // --- 3. Turn an improvement into a task for tomorrow ---

  Future<AiResult<String>> improvementToTask(String improvement) async {
    final items = await _generate(
      'task',
      'Turn a person\'s note about what they will do differently into one '
          'concrete task for tomorrow.$_writeInTheirLanguage',
      improvement,
    );
    final ai = items?.firstOrNull?.text;
    if (ai != null) return AiResult(ai, usedAi: true);
    return AiResult(_templateTask(improvement), usedAi: false);
  }

  static String _templateTask(String improvement) {
    var t = improvement.trim().split(RegExp(r'(?<=[.!?؟।۔])\s|(?<=[。！？])')).first;
    t = t.replaceFirst(
        RegExp(r"^(next time,?\s*|tomorrow,?\s*|i will\s+|i'll\s+|i should\s+|i need to\s+|i'm going to\s+|going to\s+)+",
            caseSensitive: false),
        '');
    final local = _localWords((l) => l.aiTaskPrefixes);
    if (local != null) {
      t = t.replaceFirst(RegExp('^(${local.pattern}[,，、]?\\s*)+', caseSensitive: false, unicode: true), '');
    }
    t = t.replaceAll(RegExp(r'[.!。！।۔]+$'), '');
    if (t.isEmpty) return improvement.trim();
    return t[0].toUpperCase() + t.substring(1);
  }

  // --- 4. Weekly summary ---

  /// Returns null without AI; the weekly review then shows stats and grouped
  /// entries only.
  Future<WeeklyInsight?> weeklySummary({
    required List<Entry> entries,
    required int focusDone,
    required int focusPlanned,
    required List<String> priorities,
    required List<String> mostCarried,
  }) async {
    if (entries.isEmpty && focusPlanned == 0) return null;
    String line(Entry e) {
      final body = e.body.length > 160 ? '${e.body.substring(0, 160)}…' : e.body;
      return '- ${e.kind.name}: $body';
    }

    final items = await _generate(
      'week',
      'You help a person review their week, calmly and honestly, grounded '
          'only in the data given.$_writeInAppLanguage',
      [
        'Priorities: ${priorities.join('; ')}',
        'Focus tasks done: $focusDone of $focusPlanned',
        if (mostCarried.isNotEmpty)
          'Tasks carried over repeatedly: ${mostCarried.join('; ')}',
        'Journal entries:',
        ...entries.take(40).map(line),
      ].join('\n'),
    );
    if (items == null) return null;
    final summary = items.where((i) => i.kind == 'summary').firstOrNull?.text;
    if (summary == null) return null;
    return WeeklyInsight(
      summary: summary,
      repeats: items.where((i) => i.kind == 'repeat').map((i) => i.text).toList(),
    );
  }

  static String _truncate(String s) =>
      s.length <= _maxInputChars ? s : s.substring(0, _maxInputChars);
}

class AiItem {
  AiItem({required this.kind, required this.text});
  final String kind;
  final String text;
}

class AiResult<T> {
  AiResult(this.value, {required this.usedAi});
  final T value;
  final bool usedAi;
}

class WeeklyInsight {
  WeeklyInsight({required this.summary, required this.repeats});
  final String summary;
  final List<String> repeats;
}
