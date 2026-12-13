package de.eigeneapp.eigene_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Locale

/**
 * Startbildschirm-Widget: Datum und, wenn in den Einstellungen eingeschaltet, Dienst und Termine von heute.
 * Aktualisiert sich nach Mitternacht; Antippen öffnet die App.
 */
class DayWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, build(context))
        scheduleMidnight(context)
    }

    override fun onEnabled(context: Context) = scheduleMidnight(context)

    override fun onDisabled(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(alarmIntent(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_MIDNIGHT, Intent.ACTION_DATE_CHANGED, Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                refreshAll(context)
                scheduleMidnight(context)
            }
        }
    }

    companion object {
        private const val ACTION_MIDNIGHT = "de.eigeneapp.eigene_app.WIDGET_MIDNIGHT"

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DayWidgetProvider::class.java))
            for (id in ids) manager.updateAppWidget(id, build(context))
        }

        private fun build(context: Context): RemoteViews {
            val now = Calendar.getInstance()
            val views = RemoteViews(context.packageName, R.layout.widget_day)
            val wd = now.getDisplayName(Calendar.DAY_OF_WEEK, Calendar.LONG, Locale.GERMAN) ?: ""
            val month = now.getDisplayName(Calendar.MONTH, Calendar.LONG, Locale.GERMAN) ?: ""
            views.setTextViewText(
                R.id.widget_head,
                String.format(Locale.GERMAN, "%s, %d. %s", wd, now.get(Calendar.DAY_OF_MONTH), month)
            )
            val iso = String.format(
                Locale.ROOT, "%04d-%02d-%02d",
                now.get(Calendar.YEAR), now.get(Calendar.MONTH) + 1, now.get(Calendar.DAY_OF_MONTH)
            )
            val lines = try {
                PhoneStore.widgetLines(context, iso)
            } catch (e: Exception) {
                null
            }
            val body = when {
                lines == null -> "Inhalte in der App einschalten:\nEinstellungen → Erinnerungen und Widget"
                lines.isEmpty() -> "Bitte die App öffnen, um zu aktualisieren."
                else -> lines.take(6).joinToString("\n")
            }
            views.setTextViewText(R.id.widget_body, body)
            val style = PhoneStore.style(context)
            style.applyFrame(views, R.id.widget_root, R.id.widget_head)
            style.applyText(views, R.id.widget_body, 13f)
            val launch = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            }
            val pi = PendingIntent.getActivity(
                context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pi)
            return views
        }

        private fun alarmIntent(context: Context): PendingIntent {
            val i = Intent(context, DayWidgetProvider::class.java).apply { action = ACTION_MIDNIGHT }
            return PendingIntent.getBroadcast(
                context, 1, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        /** Nächste Aktualisierung kurz nach Mitternacht (ungenau erlaubt, braucht keine Sonderrechte). */
        private fun scheduleMidnight(context: Context) {
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 5)
                set(Calendar.MILLISECOND, 0)
            }
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.set(AlarmManager.RTC, next.timeInMillis, alarmIntent(context))
        }
    }
}
