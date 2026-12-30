package com.islamak.app.adhan

import android.content.Intent

/** One prayer of the schedule. Flutter already formatted the texts. */
data class ScheduledPrayer(
    val slot: String,
    val label: String,
    val timeMillis: Long,
    val timeLabel: String,
    val dateLabel: String,
    val adhanEnabled: Boolean,
)

/** Everything needed to ring without Flutter. */
data class AdhanSchedule(
    val prayers: List<ScheduledPrayer>,
    val city: String,
    val muadhinId: String,
    /** `null` turns the reminder before the adhan off. */
    val preAdhanMinutes: Int?,
    val respectSilentMode: Boolean,
)

/** What one alarm shows. Travels as intent extras from alarm to screen. */
data class AdhanAlert(
    val title: String,
    val timeLabel: String,
    val city: String,
    val timeMillis: Long,
    val minutesBefore: Int = 0,
) {
    val details: String
        get() = listOf(timeLabel, city).filter { it.isNotEmpty() }.joinToString("، ")

    fun writeTo(intent: Intent): Intent = intent
        .putExtra(EXTRA_TITLE, title)
        .putExtra(EXTRA_TIME_LABEL, timeLabel)
        .putExtra(EXTRA_CITY, city)
        .putExtra(EXTRA_TIME, timeMillis)
        .putExtra(EXTRA_MINUTES, minutesBefore)

    companion object {
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TIME_LABEL = "timeLabel"
        private const val EXTRA_CITY = "city"
        private const val EXTRA_TIME = "timeMillis"
        private const val EXTRA_MINUTES = "minutesBefore"

        fun readFrom(intent: Intent): AdhanAlert? {
            val title = intent.getStringExtra(EXTRA_TITLE) ?: return null
            return AdhanAlert(
                title = title,
                timeLabel = intent.getStringExtra(EXTRA_TIME_LABEL).orEmpty(),
                city = intent.getStringExtra(EXTRA_CITY).orEmpty(),
                timeMillis = intent.getLongExtra(EXTRA_TIME, 0L),
                minutesBefore = intent.getIntExtra(EXTRA_MINUTES, 0),
            )
        }
    }
}
