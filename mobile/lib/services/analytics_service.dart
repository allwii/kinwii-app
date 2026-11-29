import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

const _posthogKey = String.fromEnvironment('POSTHOG_KEY');
const _posthogHost =
    String.fromEnvironment('POSTHOG_HOST', defaultValue: 'https://us.i.posthog.com');

/// Anonymous product analytics. Never send user-written text: only event
/// names and small enums / counts.
///
/// No-op when POSTHOG_KEY isn't set (e.g. local development) or when the
/// user turns analytics off in Settings.
class Analytics {
  Analytics._();

  static bool _ready = false;
  static bool _enabled = true;

  static Future<void> init({required bool enabled}) async {
    _enabled = enabled;
    if (_posthogKey.isEmpty) return;
    try {
      final config = PostHogConfig(_posthogKey)
        ..host = _posthogHost
        ..captureApplicationLifecycleEvents = true
        ..optOut = !enabled
        ..debug = kDebugMode;
      await Posthog().setup(config);
      _ready = true;
    } catch (e) {
      debugPrint('Analytics init failed: $e');
    }
  }

  static Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!_ready) return;
    enabled ? await Posthog().optIn() : await Posthog().optOut();
  }

  static void track(String event, [Map<String, Object>? props]) {
    if (kDebugMode) debugPrint('[analytics] $event ${props ?? ''}');
    if (!_ready || !_enabled) return;
    Posthog().capture(eventName: event, properties: props);
  }

  static void screen(String name) {
    if (!_ready || !_enabled) return;
    Posthog().screen(screenName: name);
  }
}
