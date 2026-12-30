package com.islamak.app.platform

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.MediaPlayer
import android.net.Uri
import android.provider.OpenableColumns
import com.islamak.app.adhan.AdhanPrefsStore
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Copies a sound the user picks into the app, so that the adhan still works after
 * the original has been deleted.
 */
class CustomAudioPicker(private val activity: Activity) {
    /** [name] is `null` when the user closed the picker. */
    interface Callback {
        fun onPicked(name: String?)
        fun onError(code: String)
    }

    private val store = AdhanPrefsStore(activity)
    private var pending: Callback? = null

    fun pick(callback: Callback) {
        pending?.onPicked(null)
        pending = callback
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("audio/*")
        try {
            activity.startActivityForResult(intent, REQUEST)
        } catch (error: ActivityNotFoundException) {
            pending = null
            callback.onError("NO_FILE_PICKER")
        }
    }

    fun clear() {
        store.customAudioFile.delete()
        store.customAudioName = null
    }

    /** Returns whether the result belonged to this picker. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST) return false
        val callback = pending ?: return true
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            callback.onPicked(null)
            return true
        }
        thread(name = "custom-adhan-import") {
            val error = copyFrom(uri)
            val name = store.customAudioName
            activity.runOnUiThread {
                if (error == null) callback.onPicked(name) else callback.onError(error)
            }
        }
        return true
    }

    /** Returns an error code, or `null`. The previous sound stays on failure. */
    private fun copyFrom(uri: Uri): String? {
        val target = store.customAudioFile
        val copy = File(target.path + ".new")
        try {
            val input = activity.contentResolver.openInputStream(uri) ?: return "UNREADABLE_FILE"
            input.use { source ->
                copy.outputStream().use { destination ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val count = source.read(buffer)
                        if (count < 0) break
                        total += count
                        if (total > MAX_BYTES) return "FILE_TOO_LARGE"
                        destination.write(buffer, 0, count)
                    }
                }
            }
            if (!isPlayable(copy)) return "NOT_PLAYABLE"
            if (!copy.renameTo(target)) return "UNREADABLE_FILE"
            store.customAudioName = displayName(uri)
            return null
        } catch (error: IOException) {
            return "UNREADABLE_FILE"
        } catch (error: SecurityException) {
            return "UNREADABLE_FILE"
        } finally {
            copy.delete()
        }
    }

    private fun isPlayable(file: File): Boolean {
        val player = MediaPlayer()
        return try {
            player.setDataSource(file.path)
            player.prepare()
            player.duration > 0
        } catch (error: Exception) {
            false
        } finally {
            player.release()
        }
    }

    private fun displayName(uri: Uri): String {
        val columns = arrayOf(OpenableColumns.DISPLAY_NAME)
        val name = activity.contentResolver.query(uri, columns, null, null, null)?.use { cursor ->
            if (cursor.moveToFirst()) cursor.getString(0) else null
        }
        return name?.substringBeforeLast('.')?.takeIf { it.isNotBlank() } ?: "صوت من جهازك"
    }

    private companion object {
        const val REQUEST = 4201
        const val MAX_BYTES = 25L * 1024 * 1024
    }
}
