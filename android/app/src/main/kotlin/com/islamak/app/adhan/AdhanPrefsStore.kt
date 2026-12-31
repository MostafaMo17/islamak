package com.islamak.app.adhan

import android.content.Context
import java.io.File
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/**
 * What the alarms need when Flutter is not running. Kept in device-protected
 * storage, so the adhan also rings after a restart before the first unlock.
 */
class AdhanPrefsStore(context: Context) {
    private val storage = context.createDeviceProtectedStorageContext()
    private val prefs = storage.getSharedPreferences("islamak_adhan_prefs", Context.MODE_PRIVATE)

    /** A sound the user picked from the phone. */
    val customAudioFile: File
        get() = File(storage.filesDir, "custom_adhan.mp3")

    var customAudioName: String?
        get() = prefs.getString("customAudioName", null)
        set(value) = prefs.edit().putString("customAudioName", value).apply()

    /** How many request codes the last schedule used, to cancel exactly those. */
    var armedCount: Int
        get() = prefs.getInt("armedCount", 0)
        set(value) = prefs.edit().putInt("armedCount", value).apply()

    var hasAskedForNotifications: Boolean
        get() = prefs.getBoolean("hasAskedForNotifications", false)
        set(value) = prefs.edit().putBoolean("hasAskedForNotifications", value).apply()

    /** Empty until the user turns one on. */
    var reminders: List<QuietReminder>
        get() {
            val source = prefs.getString("reminders", null) ?: return emptyList()
            return try {
                val array = JSONArray(source)
                List(array.length()) { index ->
                    val item = array.getJSONObject(index)
                    QuietReminder(
                        id = item.getString("id"),
                        title = item.getString("title"),
                        text = item.getString("text"),
                        route = item.getString("route"),
                        minutesOfDay = item.getInt("minutesOfDay"),
                        dayOfWeek = item.getInt("dayOfWeek"),
                    )
                }
            } catch (error: JSONException) {
                emptyList()
            }
        }
        set(value) {
            val array = JSONArray()
            for (reminder in value) {
                array.put(
                    JSONObject()
                        .put("id", reminder.id)
                        .put("title", reminder.title)
                        .put("text", reminder.text)
                        .put("route", reminder.route)
                        .put("minutesOfDay", reminder.minutesOfDay)
                        .put("dayOfWeek", reminder.dayOfWeek),
                )
            }
            prefs.edit().putString("reminders", array.toString()).apply()
        }

    fun saveSchedule(schedule: AdhanSchedule) {
        prefs.edit().putString("schedule", toJson(schedule).toString()).apply()
    }

    fun clearSchedule() {
        prefs.edit().remove("schedule").apply()
    }

    fun loadSchedule(): AdhanSchedule? {
        val source = prefs.getString("schedule", null) ?: return null
        return try {
            fromJson(JSONObject(source))
        } catch (error: JSONException) {
            null
        }
    }

    private fun toJson(schedule: AdhanSchedule): JSONObject {
        val prayers = JSONArray()
        for (prayer in schedule.prayers) {
            prayers.put(
                JSONObject()
                    .put("slot", prayer.slot)
                    .put("label", prayer.label)
                    .put("timeMillis", prayer.timeMillis)
                    .put("timeLabel", prayer.timeLabel)
                    .put("dateLabel", prayer.dateLabel)
                    .put("adhanEnabled", prayer.adhanEnabled),
            )
        }
        val json = JSONObject()
            .put("prayers", prayers)
            .put("city", schedule.city)
            .put("muadhinId", schedule.muadhinId)
            .put("respectSilentMode", schedule.respectSilentMode)
        if (schedule.preAdhanMinutes != null) {
            json.put("preAdhanMinutes", schedule.preAdhanMinutes)
        }
        return json
    }

    private fun fromJson(json: JSONObject): AdhanSchedule {
        val array = json.getJSONArray("prayers")
        val prayers = List(array.length()) { index ->
            val prayer = array.getJSONObject(index)
            ScheduledPrayer(
                slot = prayer.getString("slot"),
                label = prayer.getString("label"),
                timeMillis = prayer.getLong("timeMillis"),
                timeLabel = prayer.getString("timeLabel"),
                dateLabel = prayer.getString("dateLabel"),
                adhanEnabled = prayer.getBoolean("adhanEnabled"),
            )
        }
        return AdhanSchedule(
            prayers = prayers,
            city = json.getString("city"),
            muadhinId = json.getString("muadhinId"),
            preAdhanMinutes = if (json.has("preAdhanMinutes")) json.getInt("preAdhanMinutes") else null,
            respectSilentMode = json.getBoolean("respectSilentMode"),
        )
    }
}
