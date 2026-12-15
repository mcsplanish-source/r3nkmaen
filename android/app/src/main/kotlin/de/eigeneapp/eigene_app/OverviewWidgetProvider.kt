package de.eigeneapp.eigene_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Typeface
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.RelativeSizeSpan
import android.text.style.StyleSpan
import android.text.style.UnderlineSpan
import android.view.View
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Locale
import org.json.JSONObject

/**
 * Zweites Startbildschirm-Widget „Übersicht“: Heute, Morgen, nächste 7 Tage, Finanzen, Hinweise und drei Schnellknöpfe.
 * Welche Teile erscheinen, entscheidet die App (Einstellungen). Die Tagesteile wählt das Widget nach dem
 * aktuellen Datum aus den mitgegebenen Tagen aus und aktualisiert sich kurz nach Mitternacht.
 */
class OverviewWidgetProvider : AppWidgetProvider() {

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
            ACTION_MIDNIGHT, Intent.ACTION_DATE_CHANGED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> {
                refreshAll(context)
                scheduleMidnight(context)
            }
        }
    }

    companion object {
        private const val ACTION_MIDNIGHT = "de.eigeneapp.eigene_app.OVERVIEW_MIDNIGHT"

        private fun alarmIntent(context: Context): PendingIntent {
            val i = Intent(context, OverviewWidgetProvider::class.java).apply { action = ACTION_MIDNIGHT }
            return PendingIntent.getBroadcast(
                context, 2, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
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

        /** ISO-Datum von heute plus [plus] Tage. */
        private fun iso(plus: Int): String {
            val d = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, plus) }
            return String.format(
                Locale.ROOT, "%04d-%02d-%02d",
                d.get(Calendar.YEAR), d.get(Calendar.MONTH) + 1, d.get(Calendar.DAY_OF_MONTH)
            )
        }

        private fun liste(arr: org.json.JSONArray?): List<String> =
            if (arr == null) emptyList() else (0 until arr.length()).map { arr.optString(it) }

        /**
         * Zeilen eines Tagesteils (heute, morgen, woche) nach dem aktuellen Datum.
         * `null`, wenn die App noch keine Tage mitgegeben hat (dann gilt der Stand beim Abgleich).
         */
        private fun tagesZeilen(data: JSONObject, tag: String): List<String>? {
            val tage = data.optJSONObject("tage") ?: return null
            if (!tage.has(iso(0))) return listOf("Bitte die App öffnen, um zu aktualisieren.")
            return when (tag) {
                "heute" -> liste(tage.optJSONObject(iso(0))?.optJSONArray("zeilen"))
                "morgen" -> liste(tage.optJSONObject(iso(1))?.optJSONArray("zeilen"))
                "woche" -> {
                    val ab = data.optInt("wocheAb", 1)
                    val out = mutableListOf<String>()
                    for (n in ab..7) {
                        val t = tage.optJSONObject(iso(n)) ?: continue
                        if (t.isNull("kurz")) continue
                        val k = t.optString("kurz")
                        if (k.isNotEmpty()) out.add(k)
                    }
                    if (out.isEmpty()) listOf("Nichts eingetragen") else out
                }
                else -> null
            }
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, OverviewWidgetProvider::class.java))
            for (id in ids) manager.updateAppWidget(id, build(context))
        }

        private fun launch(context: Context, code: Int, ziel: String?): PendingIntent {
            val i = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
                if (ziel != null) putExtra("ziel", ziel)
            }
            return PendingIntent.getActivity(
                context, code, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun build(context: Context): RemoteViews {
            val now = Calendar.getInstance()
            val views = RemoteViews(context.packageName, R.layout.widget_overview)
            val wd = now.getDisplayName(Calendar.DAY_OF_WEEK, Calendar.LONG, Locale.GERMAN) ?: ""
            val month = now.getDisplayName(Calendar.MONTH, Calendar.LONG, Locale.GERMAN) ?: ""
            views.setTextViewText(
                R.id.ov_head,
                String.format(Locale.GERMAN, "%s, %d. %s", wd, now.get(Calendar.DAY_OF_MONTH), month)
            )
            val data = try {
                PhoneStore.overview(context)
            } catch (e: Exception) {
                null
            }
            val style = PhoneStore.style(context)
            val body = SpannableStringBuilder()
            fun teil(titel: String, zeilen: List<String>) {
                if (body.isNotEmpty()) {
                    // Abstand zwischen den Teilen: eine halbhohe Leerzeile.
                    body.append("\n")
                    val gap = body.length
                    body.append(" \n")
                    body.setSpan(RelativeSizeSpan(0.6f), gap, body.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
                }
                val start = body.length
                body.append(titel)
                // Überschriften fett und unterstrichen.
                body.setSpan(StyleSpan(Typeface.BOLD), start, body.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
                body.setSpan(UnderlineSpan(), start, body.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
                for (z in zeilen) {
                    body.append("\n")
                    style.appendLine(body, z)
                }
            }
            if (data == null) {
                body.append("Inhalte in der App einschalten:\nEinstellungen → Erinnerungen und Widget")
            } else {
                val list = data.optJSONArray("teile")
                if (list != null) {
                    for (n in 0 until list.length()) {
                        val t = list.optJSONObject(n) ?: continue
                        val tag = t.optString("tag", "")
                        val zeilen = (if (tag.isNotEmpty()) tagesZeilen(data, tag) else null)
                            ?: liste(t.optJSONArray("zeilen") ?: continue)
                        teil(t.optString("titel"), zeilen)
                    }
                } else {
                    // Gespeichert von einer Version vor 2.30: Teile als Objekt.
                    val parts = data.optJSONObject("abschnitte")
                    if (parts != null) {
                        val keys = parts.keys()
                        while (keys.hasNext()) {
                            val k = keys.next()
                            teil(k, liste(parts.optJSONArray(k) ?: continue))
                        }
                    }
                }
                if (body.isEmpty()) body.append("Keine Teile eingeschaltet.")
            }
            views.setTextViewText(R.id.ov_body, body)
            val schnell = data?.optBoolean("schnell", true) ?: false
            views.setViewVisibility(R.id.ov_buttons, if (schnell) View.VISIBLE else View.GONE)
            style.applyFrame(views, R.id.ov_root, R.id.ov_head)
            style.applyText(views, R.id.ov_body, 12f)
            for (b in intArrayOf(R.id.ov_b1, R.id.ov_b2, R.id.ov_b3)) style.applyButton(views, b, 12f)
            views.setOnClickPendingIntent(R.id.ov_root, launch(context, 20, null))
            views.setOnClickPendingIntent(R.id.ov_b1, launch(context, 21, "termin"))
            views.setOnClickPendingIntent(R.id.ov_b2, launch(context, 22, "aufgabe"))
            views.setOnClickPendingIntent(R.id.ov_b3, launch(context, 23, "buchung"))
            return views
        }
    }
}
