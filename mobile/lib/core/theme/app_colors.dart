import 'package:flutter/material.dart';

/// Kinwii's palette. Every text colour meets WCAG AA (4.5:1) on the
/// backgrounds it's used on: white cards, [background], [surfaceAlt] and the
/// pale kiwi tints. Ratios are noted against [background] unless stated.
class AppColors {
  AppColors._();

  // Background: a soft sage-tinted off-white, so white cards stand out.
  static const background = Color(0xFFF5F7F3);
  static const surfaceAlt = Color(0xFFEEF1EB);

  // Kiwi green scale. 50–300 are tints for fills and decoration only;
  // 400 and up are dark enough for white text on them, or as text themselves.
  static const kiwi50 = Color(0xFFF0FBE8);
  static const kiwi100 = Color(0xFFDDF5CC);
  static const kiwi200 = Color(0xFFBDEB9F);
  static const kiwi300 = Color(0xFF95DC68);
  static const kiwi400 = Color(0xFF357A22); // primary: white on it 5.3:1
  static const kiwi500 = Color(0xFF2E6B1D); // 6.5:1 on white
  static const kiwi600 = Color(0xFF285E19); // 7.3:1 on kiwi50
  static const kiwi700 = Color(0xFF1F4A14); // 9.6:1 on kiwi50

  // Content: green-tinted ink and greys.
  static const content = Color(0xFF18201B); // 15:1
  static const contentSecondary = Color(0xFF4A534D); // 7.4:1
  static const contentTertiary = Color(0xFF646D67); // 5.0:1 (4.7 on surfaceAlt)
  static const borderSubtle = Color(0xFFDCE1D8);

  // Journal entry kinds: text colour on its own tint.
  static const learning = Color(0xFF2E6B1D); // 6.1:1
  static const learningBg = Color(0xFFF0FBE8);
  static const mistake = Color(0xFF9A4508); // 5.9:1
  static const mistakeBg = Color(0xFFFEF3E2);
  static const improvement = Color(0xFF1D4ED8); // 5.9:1
  static const improvementBg = Color(0xFFEAF1FE);
  static const decision = Color(0xFF6D28D9);
  static const decisionBg = Color(0xFFF3EEFE);
  static const note = Color(0xFF4A534D);
  static const noteBg = Color(0xFFEEF1EB);

  static const danger = Color(0xFFC81E1E);
}
