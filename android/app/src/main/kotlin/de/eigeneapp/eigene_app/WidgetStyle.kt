package de.eigeneapp.eigene_app

import android.graphics.Color
import android.graphics.Typeface
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.ForegroundColorSpan
import android.text.style.StyleSpan
import android.util.TypedValue
import android.widget.RemoteViews

/**
 * Darstellung der Startbildschirm-Widgets: Schriftgröße und Hintergrund, in der App unter
 * Einstellungen → Erinnerungen und Widget gewählt. Gilt für „Heute“ und „Übersicht“.
 */
class WidgetStyle(
    private val scale: Float,
    private val bg: Int,
    private val head: Int,
    private val btn: Int,
    private val text: Int,
    private val headText: Int,
    private val btnText: Int,
    /** Farben für Beträge: Plus (grün) und Minus (rot), passend zum Hintergrund. */
    val plus: Int = Color.parseColor("#8EF0A0"),
    val minus: Int = Color.parseColor("#FF9A8F")
) {
    /** Hintergrund des ganzen Widgets und der Kopfzeile (Datum). */
    fun applyFrame(views: RemoteViews, root: Int, headId: Int) {
        views.setInt(root, "setBackgroundResource", bg)
        views.setInt(headId, "setBackgroundResource", head)
        views.setTextColor(headId, headText)
        views.setTextViewTextSize(headId, TypedValue.COMPLEX_UNIT_SP, 14f * scale)
    }

    fun applyText(views: RemoteViews, id: Int, baseSp: Float) {
        views.setTextColor(id, text)
        views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, baseSp * scale)
    }

    fun applyButton(views: RemoteViews, id: Int, baseSp: Float) {
        views.setInt(id, "setBackgroundResource", btn)
        views.setTextColor(id, btnText)
        views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, baseSp * scale)
    }

    /**
     * Hängt eine Zeile an und macht Beträge der Form «p:…» (Plus, grün), «m:…» (Minus, rot)
     * und «n:…» (nur fett) sichtbar hervorgehoben; die Zeichen « » erscheinen nicht.
     */
    fun appendLine(body: SpannableStringBuilder, line: String) {
        var rest = line
        while (true) {
            val a = rest.indexOf('«')
            val b = if (a >= 0) rest.indexOf('»', a) else -1
            if (a < 0 || b < 0 || b - a < 3 || rest[a + 2] != ':') {
                body.append(rest)
                return
            }
            body.append(rest.substring(0, a))
            val art = rest[a + 1]
            val start = body.length
            body.append(rest.substring(a + 3, b))
            body.setSpan(StyleSpan(Typeface.BOLD), start, body.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            val farbe = when (art) {
                'p' -> plus
                'm' -> minus
                else -> null
            }
            if (farbe != null) body.setSpan(ForegroundColorSpan(farbe), start, body.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            rest = rest.substring(b + 1)
        }
    }

    companion object {
        fun of(schrift: String?, farbe: String?): WidgetStyle {
            val scale = when (schrift) {
                "klein" -> 0.85f
                "gross" -> 1.2f
                "sehrgross" -> 1.4f
                else -> 1f
            }
            val weiss = Color.WHITE
            return when (farbe) {
                "dunkel" -> WidgetStyle(
                    scale, R.drawable.widget_bg_dunkel, R.drawable.widget_head_dunkel, R.drawable.widget_btn_dunkel,
                    Color.parseColor("#F1F3F4"), weiss, weiss
                )
                "hell" -> WidgetStyle(
                    scale, R.drawable.widget_bg_hell, R.drawable.widget_head, R.drawable.widget_btn_hell,
                    Color.parseColor("#1B1B1B"), weiss, Color.parseColor("#0A4349"),
                    Color.parseColor("#1B7F2A"), Color.parseColor("#C62828")
                )
                "durchsichtig" -> WidgetStyle(
                    scale, R.drawable.widget_bg_durchsichtig, R.drawable.widget_head_durchsichtig, R.drawable.widget_btn_durchsichtig,
                    weiss, weiss, weiss
                )
                else -> WidgetStyle(
                    scale, R.drawable.widget_bg, R.drawable.widget_head, R.drawable.widget_btn,
                    weiss, weiss, weiss
                )
            }
        }
    }
}
