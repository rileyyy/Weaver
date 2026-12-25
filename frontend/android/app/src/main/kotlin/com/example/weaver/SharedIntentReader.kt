package com.example.weaver

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns

/**
 * Turns an incoming intent into the map Dart's `SharedPayload.fromChannel`
 * reads, or null when the intent isn't a capture.
 *
 * Shared files are read into memory here because a `content://` grant only
 * lasts as long as the intent that carried it.
 */
class SharedIntentReader(private val context: Context) {

    fun read(intent: Intent?): Map<String, Any?>? = when (intent?.action) {
        MainActivity.ACTION_QUICK_CAPTURE -> mapOf("origin" to "widget")
        Intent.ACTION_SEND -> share(intent, listOfNotNull(singleStream(intent)))
        Intent.ACTION_SEND_MULTIPLE -> share(intent, multipleStreams(intent))
        else -> null
    }

    private fun share(intent: Intent, uris: List<Uri>): Map<String, Any?> = mapOf(
        "origin" to "share",
        "text" to intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString(),
        "subject" to intent.getStringExtra(Intent.EXTRA_SUBJECT),
        "files" to uris.take(MAX_FILES).mapNotNull { file(it, intent.type) },
    )

    private fun file(uri: Uri, fallbackType: String?): Map<String, Any?>? {
        val resolver = context.contentResolver
        return try {
            val bytes = resolver.openInputStream(uri)?.use { input ->
                // Read one byte past the cap to tell "exactly the cap" from
                // "too big" without trusting the provider's reported size.
                val data = input.readNBytesCompat(MAX_FILE_BYTES + 1)
                if (data.size > MAX_FILE_BYTES) null else data
            } ?: return null
            mapOf(
                "name" to displayName(uri),
                "contentType" to (resolver.getType(uri) ?: fallbackType),
                "bytes" to bytes,
            )
        } catch (e: Exception) {
            // A provider that refuses or vanishes costs only that file; the
            // text of the share still arrives.
            null
        }
    }

    private fun displayName(uri: Uri): String? =
        context.contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            } ?: uri.lastPathSegment

    @Suppress("DEPRECATION")
    private fun singleStream(intent: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        }

    @Suppress("DEPRECATION")
    private fun multipleStreams(intent: Intent): List<Uri> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM)
        }.orEmpty()

    private fun java.io.InputStream.readNBytesCompat(limit: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        val buffer = ByteArray(64 * 1024)
        var total = 0
        while (total < limit) {
            val read = read(buffer, 0, minOf(buffer.size, limit - total))
            if (read < 0) break
            out.write(buffer, 0, read)
            total += read
        }
        return out.toByteArray()
    }

    companion object {
        // Guards memory, not policy: the server enforces its own (configurable)
        // size limit and explains a refusal, which the capture sheet shows.
        private const val MAX_FILE_BYTES = 50 * 1024 * 1024
        private const val MAX_FILES = 10
    }
}
