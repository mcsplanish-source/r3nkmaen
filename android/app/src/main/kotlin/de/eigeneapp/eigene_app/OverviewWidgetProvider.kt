package de.eigeneapp.eigene_app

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

/**
 * Zweites Startbildschirm-Widget „Übersicht“: Heute, Finanzen, Hinweise und drei Schnellknöpfe.
 * Welche Teile erscheinen, entscheidet die App (Einstellungen); hier wird nur angezeigt.
 */
class OverviewWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, build(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            Intent.ACTION_DATE_CHANGED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED ->
                refreshAll(context)
        }
    }

    companion object {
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
            fun teil(titel: String, arr: org.json.JSONArray) {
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
                for (n in 0 until arr.length()) {
                    body.append("\n")
                    style.appendLine(body, arr.getString(n))
                }
            }
            if (data == null) {
                body.append("Inhalte in der App einschalten:\nEinstellungen → Erinnerungen und Widget")
            } else {
                val list = data.optJSONArray("teile")
                if (list != null) {
                    for (n in 0 until list.length()) {
                        val t = list.optJSONObject(n) ?: continue
                        teil(t.optString("titel"), t.optJSONArray("zeilen") ?: continue)
                    }
                } else {
                    // Gespeichert von einer Version vor 2.30: Teile als Objekt.
                    val parts = data.optJSONObject("abschnitte")
                    if (parts != null) {
                        val keys = parts.keys()
                        while (keys.hasNext()) {
                            val k = keys.next()
                            teil(k, parts.optJSONArray(k) ?: continue)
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
