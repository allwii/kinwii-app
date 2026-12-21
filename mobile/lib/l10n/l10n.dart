import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// The app's strings in the user's language: `context.l10n.someKey`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Strings for code that runs without a BuildContext (notifications, AI
/// templates, demo data). Follows the device language, like the UI does.
class L10n {
  L10n._();

  /// Debug only (screenshots, layout checks): --dart-define=KINWII_LOCALE=de
  /// (or zh_Hant, pt_PT) runs the app in that language.
  static const _forced = String.fromEnvironment('KINWII_LOCALE');

  /// The supported locale that best matches the device's languages.
  static Locale get locale {
    const supported = AppLocalizations.supportedLocales;
    if (kDebugMode && _forced.isNotEmpty) {
      final p = _forced.split('_');
      final f = p.length == 1
          ? Locale(p[0])
          : p[1].length == 4
              ? Locale.fromSubtags(languageCode: p[0], scriptCode: p[1])
              : Locale(p[0], p[1]);
      if (supported.contains(f)) return f;
    }
    for (final want in PlatformDispatcher.instance.locales) {
      // Exact match (with script/country), then script, then language.
      for (final s in supported) {
        if (s == want) return s;
      }
      for (final s in supported) {
        if (s.languageCode == want.languageCode &&
            s.scriptCode != null &&
            s.scriptCode == _script(want)) {
          return s;
        }
      }
      for (final s in supported) {
        if (s.languageCode == want.languageCode &&
            s.countryCode == want.countryCode &&
            s.scriptCode == null &&
            want.countryCode != null) {
          return s;
        }
      }
      for (final s in supported) {
        if (s.languageCode == want.languageCode &&
            s.countryCode == null &&
            s.scriptCode == null) {
          return s;
        }
      }
    }
    return const Locale('en');
  }

  /// The phone's first language as a locale identifier (bg_BG, zh-Hant_TW),
  /// when the app has no translation for that language; otherwise null.
  /// iOS then reports the app's fallback language (English) as the current
  /// locale, so Superwall would show an English paywall even though the
  /// paywall has a catalog in the phone's language.
  static String? get paywallLocale => paywallLocaleFor(PlatformDispatcher.instance.locales);

  @visibleForTesting
  static String? paywallLocaleFor(List<Locale> locales) {
    if (locales.isEmpty) return null;
    final want = locales.first;
    const app = AppLocalizations.supportedLocales;
    if (app.any((l) => l.languageCode == want.languageCode)) return null;
    final script = want.scriptCode == null ? '' : '-${want.scriptCode}';
    final region = want.countryCode == null ? '' : '_${want.countryCode}';
    return '${want.languageCode}$script$region';
  }

  /// Chinese locales often arrive as zh_TW / zh_HK without a script code.
  static String? _script(Locale l) {
    if (l.scriptCode != null) return l.scriptCode;
    if (l.languageCode == 'zh') {
      return const {'TW', 'HK', 'MO'}.contains(l.countryCode) ? 'Hant' : 'Hans';
    }
    return null;
  }

  /// [locale] as an intl locale name, for dates and numbers.
  static String get intlLocale {
    final l = locale;
    if (l.languageCode == 'zh') return l.scriptCode == 'Hant' ? 'zh_TW' : 'zh_CN';
    if (l.languageCode == 'pt' && l.countryCode == null) return 'pt_BR';
    return l.countryCode == null ? l.languageCode : '${l.languageCode}_${l.countryCode}';
  }

  static AppLocalizations get current => lookupAppLocalizations(locale);

  /// Picks the same locale as [locale] for MaterialApp, so the UI and the
  /// context-free strings never disagree.
  static Locale resolve(List<Locale>? _, Iterable<Locale> __) => locale;

  /// Uppercase that follows the app language's rules, for all-caps labels:
  /// Turkish dotted i (i → İ), and Greek capitals without accents.
  static String upper(String s) {
    switch (locale.languageCode) {
      case 'tr':
        return s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
      case 'el':
        const plain = {'Ά': 'Α', 'Έ': 'Ε', 'Ή': 'Η', 'Ί': 'Ι', 'Ό': 'Ο', 'Ύ': 'Υ', 'Ώ': 'Ω', 'ΐ': 'Ϊ', 'ΰ': 'Ϋ'};
        return s
            .toUpperCase()
            .split('')
            .map((c) => plain[c] ?? c)
            .join();
      default:
        return s.toUpperCase();
    }
  }
}
