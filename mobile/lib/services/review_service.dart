import 'package:in_app_review/in_app_review.dart';

import '../data/repositories/settings_repository.dart';

/// Asks for an App Store / Play review after meaningful moments
/// (completed reflections and weekly reviews), rarely.
class ReviewService {
  ReviewService(this._settings);
  final SettingsRepository _settings;

  static const _key = 'review_state';
  static const _minScore = 4;
  static const _cooldownDays = 60;
  static const _maxPrompts = 3;

  Future<void> recordMeaningfulAction() async {
    final s = await _settings.getJson(_key) ?? {};
    final score = (s['score'] as int? ?? 0) + 1;
    final count = s['count'] as int? ?? 0;
    final last = DateTime.tryParse(s['last'] as String? ?? '');
    s['score'] = score;

    final due = score >= _minScore &&
        count < _maxPrompts &&
        (last == null || DateTime.now().difference(last).inDays >= _cooldownDays);
    if (due && await InAppReview.instance.isAvailable()) {
      await InAppReview.instance.requestReview();
      s['count'] = count + 1;
      s['last'] = DateTime.now().toIso8601String();
    }
    await _settings.setJson(_key, s);
  }
}
