import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// Covers the app with a lock screen when Face ID lock is on: at launch,
/// and when returning after more than a minute in the background.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child, required this.initiallyLocked});
  final Widget child;
  final bool initiallyLocked;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> with WidgetsBindingObserver {
  static const _graceAway = Duration(minutes: 1);

  late bool _locked = widget.initiallyLocked;
  DateTime? _pausedAt;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _lockEnabled =>
      ref.read(settingsProvider).valueOrNull?.lockEnabled ?? widget.initiallyLocked;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // The Face ID sheet itself backgrounds the app briefly; ignore that.
      if (!_authenticating) _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final away = _pausedAt == null ? Duration.zero : DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
      if (_lockEnabled && !_locked && away > _graceAway) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_authenticating) return;
    _authenticating = true;
    final ok = await ref.read(lockServiceProvider).authenticate();
    _authenticating = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_locked)
          Positioned.fill(
            child: Material(
              color: AppColors.background,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline, size: 48, color: AppColors.kiwi500),
                      const SizedBox(height: 16),
                      Text(context.l10n.lockTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 24),
                      ElevatedButton(onPressed: _unlock, child: Text(context.l10n.lockUnlock)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
