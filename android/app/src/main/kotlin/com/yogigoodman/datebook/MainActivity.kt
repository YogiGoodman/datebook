package com.yogigoodman.datebook

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private val waiting = mutableListOf<Map<String, Any>>()
    private var listening = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "datebook/opened_files").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "listen") {
                    listening = true
                    result.success(waiting.toList())
                    waiting.clear()
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A restored activity or one opened from Recents carries the old intent.
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }

    /// Hands a file opened in or shared to Datebook to Dart (spec 012 story 2.1).
    private fun receive(intent: Intent) {
        val uri = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> stream(intent)
            else -> null
        } ?: return
        val file = read(uri, intent.type ?: contentResolver.getType(uri))
        if (listening) channel?.invokeMethod("opened", file) else waiting.add(file)
    }

    private fun stream(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }

    // An unreadable file goes on with no name, so Dart says it couldn't read it.
    private fun read(uri: Uri, type: String?): Map<String, Any> =
        try {
            val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() } ?: ByteArray(0)
            mapOf("name" to name(uri, type), "bytes" to bytes)
        } catch (e: Exception) {
            mapOf("name" to "", "bytes" to ByteArray(0))
        }

    // The readers go by extension, so a name without one takes it from the type.
    private fun name(uri: Uri, type: String?): String {
        val shown = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            ?: uri.lastPathSegment
            ?: ""
        if (shown.contains('.')) return shown
        val extension = when (type?.lowercase()) {
            "application/vnd.datebook" -> "datebook"
            "text/vcard", "text/x-vcard" -> "vcf"
            "text/calendar" -> "ics"
            "text/csv", "text/comma-separated-values" -> "csv"
            else -> return shown
        }
        return "$shown.$extension"
    }
}
