package com.allvii.kinwii

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// FlutterFragmentActivity is required by local_auth (Face ID / fingerprint lock).
class MainActivity : FlutterFragmentActivity() {
    private var ai: KinwiiAi? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ai = KinwiiAi(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        ai?.dispose()
        ai = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
