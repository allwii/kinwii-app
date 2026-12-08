import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/database.dart';

/// On-device AI with a template fallback.
///
/// iOS: Apple Foundation Models via the `kinwii/ai` method channel
/// (see ios/Runner/AppDelegate.swift). Android: not implemented yet, so the
/// channel is missing and everything falls back to templates.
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
      'You help people turn a big goal into this week\'s priorities.',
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
    final templates = switch (category) {
      'business' => [
          'Talk to 5 potential customers',
          'Ship one small piece of the product',
          'Set up one way to reach new people',
        ],
      'skill' => [
          'Practice 4 focused sessions',
          'Finish one lesson, chapter or module',
          'Make one small thing using the skill',
        ],
      'fitness' => [
          'Complete 3 workouts',
          'Sleep 7+ hours on 5 nights',
          'Plan and prep healthy meals',
        ],
      'career' => [
          'Finish one visible piece of work',
          'Have one career conversation',
          'Learn one thing that moves you up',
        ],
      'money' => [
          'Review every expense from last week',
          'Move money to savings or debt',
          'Cut or renegotiate one cost',
        ],
      _ => [
          'Take the first concrete step on "$goal"',
          'Block 3 focused sessions for it',
          'Remove one thing that gets in the way',
        ],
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
          'possible. Never invent anything that is not in the text.',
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

  /// Keyword-based fallback: splits into sentences and tags the ones that
  /// clearly read as a learning, mistake or improvement.
  static List<({EntryKind kind, String text})> _heuristicSort(String text) {
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+|\n+'))
        .map((s) => s.trim())
        .where((s) => s.length > 8);
    final result = <({EntryKind kind, String text})>[];
    for (final s in sentences) {
      final kind = _decideWords.hasMatch(s)
          ? EntryKind.decision
          : _learnWords.hasMatch(s)
          ? EntryKind.learning
          : _mistakeWords.hasMatch(s)
              ? EntryKind.mistake
              : _improveWords.hasMatch(s)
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
          'concrete task for tomorrow.',
      improvement,
    );
    final ai = items?.firstOrNull?.text;
    if (ai != null) return AiResult(ai, usedAi: true);
    return AiResult(_templateTask(improvement), usedAi: false);
  }

  static String _templateTask(String improvement) {
    var t = improvement.trim().split(RegExp(r'(?<=[.!?])\s')).first;
    t = t.replaceFirst(
        RegExp(r"^(next time,?\s*|tomorrow,?\s*|i will\s+|i'll\s+|i should\s+|i need to\s+|i'm going to\s+|going to\s+)+",
            caseSensitive: false),
        '');
    t = t.replaceAll(RegExp(r'[.!]+$'), '');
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
          'only in the data given.',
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
