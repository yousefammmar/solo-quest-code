package com.soloquestapp.soloquest

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import org.json.JSONArray

/** The app writes finished strings; these only choose which of them is current. */
abstract class QuestWidget(private val layout: Int, private val route: String) : HomeWidgetProvider() {
    abstract fun fill(context: Context, v: RemoteViews, d: SharedPreferences, sameDay: Boolean)

    final override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        for (id in appWidgetIds) {
            val v = RemoteViews(context.packageName, layout)
            v.setInt(R.id.root, "setLayoutDirection", if (widgetData.getBoolean("rtl", false)) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
            v.setOnClickPendingIntent(R.id.root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("soloquest://$route")))
            fill(context, v, widgetData, widgetData.getString("day", null) == today)
            appWidgetManager.updateAppWidget(id, v)
        }
    }

    protected fun pose(v: RemoteViews, d: SharedPreferences, key: String) {
        val b = d.getString(key, null)?.let { BitmapFactory.decodeFile(it, BitmapFactory.Options().apply { inSampleSize = 2 }) }
        if (b != null) v.setImageViewBitmap(R.id.pose, b)
        v.setViewVisibility(R.id.pose, if (b == null) View.GONE else View.VISIBLE)
    }
}

class NextPrayerWidget : QuestWidget(R.layout.widget_prayer, "prayer") {
    override fun fill(context: Context, v: RemoteViews, d: SharedPreferences, sameDay: Boolean) {
        val list = JSONArray(d.getString("prayers", "[]"))
        val now = System.currentTimeMillis()
        val next = (0 until list.length()).map { list.getJSONObject(it) }.firstOrNull { it.getLong("t") > now }
        v.setTextViewText(R.id.label, d.getString("prayerLabel", context.getString(R.string.widget_prayer)))
        v.setTextViewText(R.id.title, next?.getString("n") ?: d.getString("prayerEmpty", context.getString(R.string.widget_open)))
        v.setTextViewText(R.id.time, next?.getString("c") ?: "")
    }
}

class StreakWidget : QuestWidget(R.layout.widget_streak, "home") {
    override fun fill(context: Context, v: RemoteViews, d: SharedPreferences, sameDay: Boolean) {
        v.setTextViewText(R.id.title, d.getString("streakText", context.getString(R.string.widget_open)))
        pose(v, d, "poseStreak")
    }
}

class TodayWidget : QuestWidget(R.layout.widget_today, "quests") {
    override fun fill(context: Context, v: RemoteViews, d: SharedPreferences, sameDay: Boolean) {
        val items = if (sameDay) JSONArray(d.getString("items", "[]")) else JSONArray()
        v.setTextViewText(R.id.title, d.getString(if (sameDay) "todayText" else "newDayText", context.getString(R.string.widget_open)))
        listOf(R.id.item1, R.id.item2, R.id.item3).forEachIndexed { i, id ->
            v.setViewVisibility(id, if (i < items.length()) View.VISIBLE else View.GONE)
            if (i < items.length()) v.setTextViewText(id, "○  " + items.getString(i))
        }
        pose(v, d, "poseToday")
    }
}

class WaterWidget : QuestWidget(R.layout.widget_water, "water") {
    override fun fill(context: Context, v: RemoteViews, d: SharedPreferences, sameDay: Boolean) {
        v.setTextViewText(R.id.title, d.getString(if (sameDay) "waterText" else "waterZero", context.getString(R.string.widget_open)))
        v.setProgressBar(R.id.bar, 100, if (sameDay) d.getInt("waterPct", 0) else 0, false)
        v.setContentDescription(R.id.add, d.getString("addLabel", context.getString(R.string.widget_water)))
        v.setOnClickPendingIntent(R.id.add, HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("soloquest://water/add")))
        pose(v, d, "poseWater")
    }
}
