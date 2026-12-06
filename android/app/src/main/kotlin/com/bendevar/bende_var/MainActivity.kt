package com.bendevar.bende_var

import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Paylaşım için ek paket yerine Android'in kendi paylaşım penceresi
/// (ACTION_SEND) kullanılır. Dart tarafı: lib/core/utils/share.dart
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bendevar/share")
            .setMethodCallHandler { call, result ->
                if (call.method == "shareText") {
                    val text = call.argument<String>("text") ?: ""
                    val title = call.argument<String>("title")
                    val send = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, text)
                    }
                    startActivity(Intent.createChooser(send, title))
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
        // Mail uygulamasını açar. Dart tarafı: lib/core/utils/mail_launcher.dart
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.bendevar.bende_var/mail")
            .setMethodCallHandler { call, result ->
                if (call.method == "openMailApp") {
                    val intent = Intent(Intent.ACTION_MAIN).apply {
                        addCategory(Intent.CATEGORY_APP_EMAIL)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (e: ActivityNotFoundException) {
                        result.success(false)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
