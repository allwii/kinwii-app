import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../l10n/l10n.dart';

/// Optional Face ID / Touch ID / device-passcode lock for the journal.
class LockService {
  final _auth = LocalAuthentication();

  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: L10n.current.lockReason,
        persistAcrossBackgrounding: true,
      );
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }
}
