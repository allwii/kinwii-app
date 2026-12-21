import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinwii/l10n/l10n.dart';

void main() {
  test('paywallLocale is set only for languages the app lacks', () {
    expect(L10n.paywallLocaleFor(const [Locale('bg', 'BG')]), 'bg_BG');
    expect(
      L10n.paywallLocaleFor(const [
        Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn', countryCode: 'RS'),
      ]),
      'sr-Latn_RS',
    );
    expect(L10n.paywallLocaleFor(const [Locale('sw')]), 'sw');

    // The app has German and Traditional Chinese: iOS reports them itself.
    expect(L10n.paywallLocaleFor(const [Locale('de', 'AT')]), isNull);
    expect(L10n.paywallLocaleFor(const [Locale('zh', 'TW')]), isNull);
    expect(L10n.paywallLocaleFor(const []), isNull);
  });
}
