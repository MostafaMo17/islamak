package com.islamak.app.platform

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import java.io.File

/** Hands a file to the share sheet through a temporary, read-only link. */
class FileSharer(private val activity: Activity) {
    fun share(bytes: ByteArray, fileName: String, mimeType: String, text: String?) {
        val folder = File(activity.cacheDir, "shared")
        folder.mkdirs()
        // Earlier shares have been read by now, or never will be.
        folder.listFiles()?.forEach { it.delete() }
        val file = File(folder, File(fileName).name)
        file.writeBytes(bytes)

        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
        val intent = Intent(Intent.ACTION_SEND)
            .setType(mimeType)
            .putExtra(Intent.EXTRA_STREAM, uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        // The share sheet needs the link here as well, to show a preview.
        intent.clipData = ClipData.newRawUri(null, uri)
        if (text != null) intent.putExtra(Intent.EXTRA_TEXT, text)
        activity.startActivity(Intent.createChooser(intent, null))
    }
}
