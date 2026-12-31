package com.islamak.app.adhan

import android.content.Context
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import java.io.File

/** Something a [MediaPlayer] can open. */
sealed class AdhanSource {
    abstract fun open(context: Context, player: MediaPlayer)

    class Bundled(private val resourceId: Int) : AdhanSource() {
        override fun open(context: Context, player: MediaPlayer) {
            context.resources.openRawResourceFd(resourceId).use { file ->
                player.setDataSource(file.fileDescriptor, file.startOffset, file.length)
            }
        }
    }

    class Imported(private val file: File) : AdhanSource() {
        override fun open(context: Context, player: MediaPlayer) {
            player.setDataSource(file.path)
        }
    }

    /** A sound of the phone itself. Repeats until it is stopped. */
    class Tone(private val uri: Uri) : AdhanSource() {
        override fun open(context: Context, player: MediaPlayer) {
            player.setDataSource(context, uri)
        }
    }
}

/**
 * Finds the sound of a voice. The ids are the keys of `Muadhin` in Dart, whose list
 * also says where a voice can be downloaded. A missing file is not an error.
 */
object AdhanVoices {
    const val CUSTOM = "custom"

    /** In the order in which they stand in for a missing one. */
    private val bundledIds = listOf("aaqib", "abdelbasset", "refaat", "afasy", "makkah")

    val allIds: List<String> = bundledIds + "casablanca" + CUSTOM

    fun isAvailable(context: Context, id: String): Boolean = find(context, id) != null

    /** The voice itself, or `null` while its file is missing. */
    fun find(context: Context, id: String): AdhanSource? {
        if (id == CUSTOM) {
            val file = AdhanPrefsStore(context).customAudioFile
            return if (file.exists()) AdhanSource.Imported(file) else null
        }
        // Written by Dart, and complete whenever it exists. Not readable before the
        // first unlock after a restart, when a bundled voice stands in.
        val downloaded = File(context.filesDir, "adhan_voices/$id.mp3")
        if (downloaded.canRead()) return AdhanSource.Imported(downloaded)
        // By name, because the files are optional. res/raw/keep.xml stops the
        // release build from removing them as unused.
        val resourceId = context.resources.getIdentifier("adhan_$id", "raw", context.packageName)
        return if (resourceId != 0) AdhanSource.Bundled(resourceId) else null
    }

    /** The chosen voice, then any other, then the sounds of the phone. */
    fun playbackOrder(context: Context, id: String): List<AdhanSource> {
        val sources = mutableListOf<AdhanSource>()
        find(context, id)?.let { sources.add(it) }
        for (other in bundledIds) {
            if (other != id) find(context, other)?.let { sources.add(it) }
        }
        for (type in listOf(RingtoneManager.TYPE_ALARM, RingtoneManager.TYPE_NOTIFICATION)) {
            RingtoneManager.getDefaultUri(type)?.let { sources.add(AdhanSource.Tone(it)) }
        }
        return sources
    }
}
