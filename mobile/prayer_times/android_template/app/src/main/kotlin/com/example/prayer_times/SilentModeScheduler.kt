package com.example.prayer_times

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.util.Log
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

internal object SilentModeScheduler {
    const val ACTION = "com.example.prayertimes.action.SILENT_MODE_BOUNDARY"
    private const val PREFS = "PrayerSilentMode"
    private const val REQUEST_ALARM = 5340
    private const val KEY_ENABLED = "enabled"
    private const val KEY_EVENTS = "events"
    private const val KEY_VERSION = "version"
    private const val KEY_OWNS_SILENCE = "owns_silence"
    private const val REQUEST_OPEN_APP = 5341
    private val allowedPrayerIds =
        setOf("fajrSecond", "dhuhr", "asr", "maghrib", "isha")
    private val alarmUri = Uri.parse("prayer-times://silent-mode/next")

    fun hasNotificationPolicyAccess(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return manager.isNotificationPolicyAccessGranted
    }

    fun canScheduleExactAlarms(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return manager.canScheduleExactAlarms()
    }

    fun sync(context: Context, enabled: Boolean, events: JSONArray) {
        if (enabled && !hasNotificationPolicyAccess(context)) {
            throw SecurityException("silent_mode_permission_required")
        }
        if (enabled && !canScheduleExactAlarms(context)) {
            throw SecurityException("silent_exact_alarm_permission_required")
        }

        val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val version = preferences.getLong(KEY_VERSION, 0L) + 1L
        preferences.edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putString(KEY_EVENTS, events.toString())
            .putLong(KEY_VERSION, version)
            .commit()

        cancelAlarm(context)
        applyCurrentMode(context)
        if (enabled && !scheduleNext(context)) {
            throw SecurityException("Could not schedule the next silent-mode boundary.")
        }
    }

    fun scheduleNext(context: Context): Boolean {
        val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        cancelAlarm(context)
        if (!preferences.getBoolean(KEY_ENABLED, false)) return true
        if (!hasNotificationPolicyAccess(context) || !canScheduleExactAlarms(context)) {
            return false
        }

        val now = System.currentTimeMillis()
        val next = savedEvents(preferences.getString(KEY_EVENTS, null))
            .flatMap { listOf(it.startAt, it.endAt) }
            .filter { it > now }
            .minOrNull() ?: return true

        val operation = PendingIntent.getBroadcast(
            context,
            REQUEST_ALARM,
            alarmIntent(context).apply {
                putExtra("version", preferences.getLong(KEY_VERSION, 0L))
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val openApp = PendingIntent.getActivity(
            context,
            REQUEST_OPEN_APP,
            context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return try {
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            // Alarm-clock boundaries receive Android's highest exact-alarm priority
            // while the phone is idle or the screen is locked.
            manager.setAlarmClock(
                AlarmManager.AlarmClockInfo(next, openApp),
                operation,
            )
            true
        } catch (error: SecurityException) {
            Log.e("PrayerSilentMode", "Exact silent-mode alarm permission is unavailable.", error)
            false
        }
    }

    fun onAlarm(context: Context, received: Intent) {
        val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (received.getLongExtra("version", -1L) !=
            preferences.getLong(KEY_VERSION, 0L)
        ) {
            scheduleNext(context)
            return
        }
        applyCurrentMode(context)
        scheduleNext(context)
    }

    fun refreshOnHostResume(context: Context) {
        applyCurrentMode(context)
        scheduleNext(context)
    }

    private fun applyCurrentMode(context: Context) {
        if (!hasNotificationPolicyAccess(context)) return

        val preferences = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val enabled = preferences.getBoolean(KEY_ENABLED, false)
        val active = enabled && savedEvents(preferences.getString(KEY_EVENTS, null))
            .any { now >= it.startAt && now < it.endAt }
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val ownsSilence = preferences.getBoolean(KEY_OWNS_SILENCE, false)

        if (active) {
            if (ownsSilence) {
                // Respect a manual sound-mode change made while silence is active.
                if (audio.ringerMode != AudioManager.RINGER_MODE_SILENT) {
                    preferences.edit().putBoolean(KEY_OWNS_SILENCE, false).apply()
                }
                return
            }
            val currentMode = audio.ringerMode
            if (currentMode == AudioManager.RINGER_MODE_SILENT) {
                // The configured window ends in normal ring mode even if the phone
                // was already silent when the window began.
                preferences.edit().putBoolean(KEY_OWNS_SILENCE, true).commit()
                return
            }

            preferences.edit()
                .putBoolean(KEY_OWNS_SILENCE, true)
                .commit()
            try {
                audio.ringerMode = AudioManager.RINGER_MODE_SILENT
                if (audio.ringerMode != AudioManager.RINGER_MODE_SILENT) {
                    preferences.edit().putBoolean(KEY_OWNS_SILENCE, false).apply()
                    Log.w("PrayerSilentMode", "Android did not apply silent ringer mode.")
                }
            } catch (error: SecurityException) {
                preferences.edit().putBoolean(KEY_OWNS_SILENCE, false).apply()
                Log.e("PrayerSilentMode", "Could not silence the phone.", error)
            }
            return
        }

        if (!ownsSilence) return
        if (audio.ringerMode != AudioManager.RINGER_MODE_SILENT) {
            preferences.edit().putBoolean(KEY_OWNS_SILENCE, false).apply()
            return
        }
        try {
            audio.ringerMode = AudioManager.RINGER_MODE_NORMAL
            if (audio.ringerMode == AudioManager.RINGER_MODE_NORMAL) {
                preferences.edit().putBoolean(KEY_OWNS_SILENCE, false).apply()
            } else {
                Log.w("PrayerSilentMode", "Android did not restore normal ring mode.")
            }
        } catch (error: SecurityException) {
            Log.e("PrayerSilentMode", "Could not restore normal ring mode.", error)
        }
    }

    private data class SilenceEvent(val startAt: Long, val endAt: Long)

    private fun savedEvents(raw: String?): List<SilenceEvent> {
        val array = try {
            JSONArray(raw ?: "[]")
        } catch (error: Exception) {
            Log.e("PrayerSilentMode", "Saved silent-mode schedule is invalid.", error)
            return emptyList()
        }
        return (0 until array.length()).mapNotNull { index ->
            val item = array.optJSONObject(index) ?: return@mapNotNull null
            if (item.optString("prayerId") !in allowedPrayerIds) {
                return@mapNotNull null
            }
            val startAt = parse(item.optString("startAt")) ?: return@mapNotNull null
            val endAt = parse(item.optString("endAt")) ?: return@mapNotNull null
            if (endAt <= startAt) return@mapNotNull null
            SilenceEvent(startAt, endAt)
        }
    }

    private fun parse(value: String): Long? = try {
        SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.ROOT).apply {
            isLenient = false
            timeZone = TimeZone.getDefault()
        }.parse(value)?.time
    } catch (_: Exception) {
        null
    }

    private fun cancelAlarm(context: Context) {
        val operation = PendingIntent.getBroadcast(
            context,
            REQUEST_ALARM,
            alarmIntent(context),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        manager.cancel(operation)
        operation.cancel()
    }

    private fun alarmIntent(context: Context) =
        Intent(context, SilentModeReceiver::class.java).apply {
            action = ACTION
            data = alarmUri
        }
}
