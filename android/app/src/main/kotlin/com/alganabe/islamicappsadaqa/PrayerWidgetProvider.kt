package com.alganabe.islamicappsadaqa
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.widget.RemoteViews
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class PrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { updateWidget(context, manager, it) }
    }
    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PrayerWidgetProvider::class.java))
            ids.forEach { updateWidget(context, manager, it) }
        }
        private fun updateWidget(context: Context, manager: AppWidgetManager, id: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val city = prefs.getString("flutter.widgetCity", "") ?: ""
            val raw = prefs.getString("flutter.widgetPrayers", "[]") ?: "[]"
            var name = "افتح التطبيق"; var time = 0L
            try {
                val arr = JSONArray(raw); val now = System.currentTimeMillis()
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i); val t = o.getLong("t")
                    if (t > now) { name = o.getString("n"); time = t; break }
                }
            } catch (_: Exception) {}
            views.setTextViewText(R.id.widget_title, "الصلاة القادمة")
            views.setTextViewText(R.id.widget_name, name)
            views.setTextViewText(R.id.widget_city, city)
            if (time > 0) {
                views.setTextViewText(R.id.widget_time, SimpleDateFormat("HH:mm", Locale.getDefault()).format(Date(time)))
                val remaining = time - System.currentTimeMillis()
                views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime() + remaining, "المتبقي %s", true)
                views.setChronometerCountDown(R.id.widget_countdown, true)
            } else {
                views.setTextViewText(R.id.widget_time, "--:--")
                views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime(), "المتبقي --:--", false)
            }
            val intent = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            manager.updateAppWidget(id, views)
        }
    }
}
