package com.alganabe.islamicappsadaqa
import android.app.Activity
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.icu.util.IslamicCalendar
import android.os.Bundle
import android.os.SystemClock
import android.view.Gravity
import android.widget.*
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.*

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
        private fun fmt(t: Long): String {
            val c = Calendar.getInstance(); c.timeInMillis = t
            var h = c.get(Calendar.HOUR_OF_DAY); val suffix = if (h < 12) "ص" else "م"
            h %= 12; if (h == 0) h = 12
            return String.format(Locale.US, "%02d:%02d %s", h, c.get(Calendar.MINUTE), suffix)
        }
        private fun updateWidget(context: Context, manager: AppWidgetManager, id: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_prayer)
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val city = prefs.getString("flutter.widgetCity", "") ?: ""
            val raw = prefs.getString("flutter.widgetPrayers", "[]") ?: "[]"
            val wp = context.getSharedPreferences("widget_settings", Context.MODE_PRIVATE)
            val transparency = wp.getInt("transparency", 20)
            val dayNight = wp.getBoolean("dayNight", true)
            val entries = mutableListOf<Pair<String, Long>>()
            try {
                val arr = JSONArray(raw)
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i); entries.add(o.getString("n") to o.getLong("t"))
                }
            } catch (_: Exception) {}
            val now = System.currentTimeMillis()
            val next = entries.firstOrNull { it.second > now && it.first != "الشروق" }
            // today's row: entries whose date == today, else first 6
            val today = entries.filter {
                val c = Calendar.getInstance(); c.timeInMillis = it.second
                val n = Calendar.getInstance()
                c.get(Calendar.YEAR) == n.get(Calendar.YEAR) && c.get(Calendar.DAY_OF_YEAR) == n.get(Calendar.DAY_OF_YEAR)
            }
            val row = if (today.size >= 6) today.take(6) else entries.take(6)
            val ids6 = listOf(R.id.w_fajr_time, R.id.w_sunrise_time, R.id.w_dhuhr_time, R.id.w_asr_time, R.id.w_maghrib_time, R.id.w_isha_time)
            row.forEachIndexed { i, e -> if (i < 6) views.setTextViewText(ids6[i], fmt(e.second)) }
            views.setTextViewText(R.id.widget_city, city)
            views.setTextViewText(R.id.widget_name, next?.first ?: "افتح التطبيق")
            if (next != null) {
                views.setChronometer(R.id.widget_countdown, SystemClock.elapsedRealtime() + (next.second - now), "- %s", true)
                views.setChronometerCountDown(R.id.widget_countdown, true)
            }
            // dates
            try {
                val ic = IslamicCalendar()
                val months = listOf("محرم","صفر","ربيع الأول","ربيع الثاني","جمادى الأولى","جمادى الثانية","رجب","شعبان","رمضان","شوال","ذو القعدة","ذو الحجة")
                val days = listOf("الأحد","الاثنين","الثلاثاء","الأربعاء","الخميس","الجمعة","السبت")
                val wd = days[Calendar.getInstance().get(Calendar.DAY_OF_WEEK) - 1]
                views.setTextViewText(R.id.widget_hijri, "$wd ${ic.get(IslamicCalendar.DAY_OF_MONTH)} ${months[ic.get(IslamicCalendar.MONTH)]} ${ic.get(IslamicCalendar.YEAR)}")
            } catch (_: Exception) {}
            views.setTextViewText(R.id.widget_greg, SimpleDateFormat("dd-MM-yyyy", Locale.US).format(Date()))
            // day/night + transparency
            val sunrise = row.getOrNull(1)?.second ?: 0L; val maghrib = row.getOrNull(4)?.second ?: 0L
            val isDay = dayNight && sunrise > 0 && now in sunrise..maghrib
            val alpha = (255 * (100 - transparency) / 100).coerceIn(0, 255)
            val bg = if (isDay) Color.argb(alpha, 245, 240, 225) else Color.argb(alpha, 10, 22, 34)
            views.setInt(R.id.widget_root, "setBackgroundColor", bg)
            val fg = if (isDay) Color.rgb(20, 40, 30) else Color.WHITE
            listOf(R.id.widget_city, R.id.widget_menu, R.id.widget_name, R.id.widget_countdown, R.id.widget_hijri, R.id.widget_greg,
                R.id.w_fajr_name, R.id.w_sunrise_name, R.id.w_dhuhr_name, R.id.w_asr_name, R.id.w_maghrib_name, R.id.w_isha_name,
                R.id.w_fajr_time, R.id.w_sunrise_time, R.id.w_dhuhr_time, R.id.w_asr_time, R.id.w_maghrib_time, R.id.w_isha_time)
                .forEach { views.setTextColor(it, fg) }
            val open = PendingIntent.getActivity(context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_root, open)
            val settings = PendingIntent.getActivity(context, 1, Intent(context, WidgetSettingsActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.widget_menu, settings)
            manager.updateAppWidget(id, views)
        }
    }
}

class WidgetSettingsActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val wp = getSharedPreferences("widget_settings", Context.MODE_PRIVATE)
        var transparency = wp.getInt("transparency", 20)
        val root = LinearLayout(this); root.orientation = LinearLayout.VERTICAL; root.setPadding(64, 64, 64, 64)
        root.layoutDirection = android.view.View.LAYOUT_DIRECTION_RTL
        val title = TextView(this); title.text = "إعدادات الويدجت"; title.textSize = 24f; root.addView(title)
        val toggle = Switch(this); toggle.text = "نظام الصباح والمساء"; toggle.textSize = 19f
        toggle.isChecked = wp.getBoolean("dayNight", true); root.addView(toggle)
        val label = TextView(this); label.text = "درجة الشفافية"; label.textSize = 19f
        label.setPadding(0, 48, 0, 16); root.addView(label)
        val group = RadioGroup(this)
        listOf(0, 20, 40, 60, 80, 100).forEach { v ->
            val rb = RadioButton(this); rb.text = "$v%"; rb.textSize = 18f; rb.id = 1000 + v
            rb.isChecked = v == transparency; group.addView(rb)
        }
        group.setOnCheckedChangeListener { _, checkedId -> transparency = checkedId - 1000 }
        root.addView(group)
        val save = Button(this); save.text = "حفظ"; save.textSize = 20f
        val lp = LinearLayout.LayoutParams(-1, 160); lp.topMargin = 64; root.addView(save, lp)
        save.setOnClickListener {
            wp.edit().putInt("transparency", transparency).putBoolean("dayNight", toggle.isChecked).apply()
            PrayerWidgetProvider.refreshAll(this); finish()
        }
        setContentView(root)
    }
}
