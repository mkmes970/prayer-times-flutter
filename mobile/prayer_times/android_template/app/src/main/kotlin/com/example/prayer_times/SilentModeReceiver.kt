package com.example.prayer_times

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class SilentModeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != SilentModeScheduler.ACTION) return
        SilentModeScheduler.onAlarm(context, intent)
    }
}
