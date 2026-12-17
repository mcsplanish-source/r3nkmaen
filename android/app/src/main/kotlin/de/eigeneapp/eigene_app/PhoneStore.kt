package de.eigeneapp.eigene_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import org.json.JSONArray
import org.json.JSONObject

/**
 * Merkt Erinnerungen und Widget-Zeilen auf dem Handy, damit sie auch ohne laufende App
 * (und nach einem Neustart) erscheinen. Die Datenbank der App selbst bleibt verschlüsselt.
 */
object PhoneStore {
    private const val PREFS = "r3nk_phone"
    const val ACTION_REMIND = "de.eigeneapp.eigene_app.REMIND"
    const val ACTION_SNOOZE = "de.eigeneapp.eigene_app.SNOOZE"

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** [slot] unterscheidet den Alarm (geschlummerte Erinnerungen: eigener Alarm, gleiche Kennung). */
    private fun pending(c: Context, key: String, title: String, text: String, slot: String = key): PendingIntent {
        val i = Intent(c, ReminderReceiver::class.java).apply {
            action = ACTION_REMIND
            putExtra("key", key)
            putExtra("title", title)
            putExtra("text", text)
        }
        return PendingIntent.getBroadcast(
            c, slot.hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    /** Knopf „Später“ in der Benachrichtigung: schlummert [min] Minuten. */
    fun snoozeIntent(c: Context, key: String, title: String, text: String, min: Int): PendingIntent {
        val i = Intent(c, ReminderReceiver::class.java).apply {
            action = ACTION_SNOOZE
            putExtra("key", key)
            putExtra("title", title)
            putExtra("text", text)
            putExtra("min", min)
        }
        return PendingIntent.getBroadcast(
            c, "$key#snooze$min".hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    /** Stellt die Erinnerung in [min] Minuten noch einmal (bleibt auch über einen Neustart erhalten). */
    fun snooze(c: Context, key: String, title: String, text: String, min: Int) {
        val at = System.currentTimeMillis() + min * 60_000L
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(c, key, title, text, "$key#s"))
        val now = System.currentTimeMillis()
        val old = JSONArray(prefs(c).getString("snoozed", "[]"))
        val neu = JSONArray()
        for (n in 0 until old.length()) {
            val o = old.getJSONObject(n)
            if (o.getLong("at") > now && o.getString("key") != key) neu.put(o)
        }
        neu.put(JSONObject().put("key", key).put("at", at).put("title", title).put("text", text))
        prefs(c).edit().putString("snoozed", neu.toString()).apply()
    }

    /** Inhalt auf dem gesperrten Bildschirm verbergen? (Schalter in der App, Standard aus) */
    fun privat(c: Context): Boolean = prefs(c).getBoolean("privat", false)

    private fun cancelAll(c: Context) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val old = JSONArray(prefs(c).getString("reminders", "[]"))
        for (n in 0 until old.length()) {
            val o = old.getJSONObject(n)
            am.cancel(pending(c, o.getString("key"), o.getString("title"), o.getString("text")))
        }
    }

    /** Erinnerungen aus: auch geschlummerte nicht mehr zeigen. */
    private fun cancelSnoozed(c: Context) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val old = JSONArray(prefs(c).getString("snoozed", "[]"))
        for (n in 0 until old.length()) {
            val o = old.getJSONObject(n)
            val key = o.getString("key")
            am.cancel(pending(c, key, o.getString("title"), o.getString("text"), "$key#s"))
        }
        prefs(c).edit().remove("snoozed").apply()
    }

    /** Setzt die Alarme neu; ein leerer Satz löscht alle. */
    fun schedule(c: Context, reminders: JSONArray) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        for (n in 0 until reminders.length()) {
            val o = reminders.getJSONObject(n)
            val at = o.getLong("at")
            if (at <= now) continue
            am.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, at, pending(c, o.getString("key"), o.getString("title"), o.getString("text"))
            )
        }
    }

    /** Schnellknopf des Übersichts-Widgets, bis die App ihn abgeholt hat. */
    @Volatile var target: String? = null

    fun sync(
        c: Context,
        reminders: List<Map<String, Any?>>,
        widget: Map<String, List<String>>?,
        overview: Map<String, Any?>? = null,
        format: Map<String, String>? = null,
        privat: Boolean = false,
        an: Boolean = true
    ) {
        cancelAll(c)
        if (!an) cancelSnoozed(c)
        val arr = JSONArray()
        for (r in reminders) {
            arr.put(
                JSONObject()
                    .put("key", r["key"] as String)
                    .put("at", (r["at"] as Number).toLong())
                    .put("title", r["title"] as String)
                    .put("text", r["text"] as String)
            )
        }
        val e = prefs(c).edit()
        e.putString("reminders", arr.toString())
        e.putBoolean("privat", privat)
        if (widget == null) {
            e.remove("widget")
        } else {
            val w = JSONObject()
            for ((k, v) in widget) w.put(k, JSONArray(v))
            e.putString("widget", w.toString())
        }
        if (overview == null) {
            e.remove("overview")
        } else {
            val o = JSONObject()
            // Als Liste, damit die in der App gewählte Reihenfolge erhalten bleibt.
            val parts = JSONArray()
            for (t in (overview["teile"] as? List<*>) ?: emptyList<Any?>()) {
                val m = t as? Map<*, *> ?: continue
                val lines = JSONArray()
                for (x in (m["zeilen"] as? List<*>) ?: emptyList<Any?>()) lines.put(x.toString())
                parts.put(JSONObject().put("titel", m["titel"].toString()).put("zeilen", lines))
            }
            o.put("teile", parts)
            o.put("schnell", overview["schnell"] == true)
            e.putString("overview", o.toString())
        }
        if (format == null) {
            e.remove("schrift")
            e.remove("farbe")
        } else {
            e.putString("schrift", format["schrift"] ?: "normal")
            e.putString("farbe", format["farbe"] ?: "petrol")
        }
        e.apply()
        schedule(c, arr)
        DayWidgetProvider.refreshAll(c)
        OverviewWidgetProvider.refreshAll(c)
    }

    /** Darstellung beider Widgets: Schriftgröße und Hintergrund, wie in der App gewählt. */
    fun style(c: Context): WidgetStyle =
        WidgetStyle.of(prefs(c).getString("schrift", null), prefs(c).getString("farbe", null))

    fun overview(c: Context): JSONObject? {
        val s = prefs(c).getString("overview", null) ?: return null
        return JSONObject(s)
    }

    /** Nach einem Neustart: die gemerkten Erinnerungen wieder einstellen. */
    fun restore(c: Context) {
        schedule(c, JSONArray(prefs(c).getString("reminders", "[]")))
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val snoozed = JSONArray(prefs(c).getString("snoozed", "[]"))
        val now = System.currentTimeMillis()
        for (n in 0 until snoozed.length()) {
            val o = snoozed.getJSONObject(n)
            val at = o.getLong("at")
            if (at <= now) continue
            val key = o.getString("key")
            am.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP, at, pending(c, key, o.getString("title"), o.getString("text"), "$key#s")
            )
        }
        DayWidgetProvider.refreshAll(c)
        OverviewWidgetProvider.refreshAll(c)
    }

    fun widgetLines(c: Context, iso: String): List<String>? {
        val s = prefs(c).getString("widget", null) ?: return null
        val arr = JSONObject(s).optJSONArray(iso) ?: return emptyList()
        return (0 until arr.length()).map { arr.getString(it) }
    }

    fun test(c: Context) {
        val am = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            System.currentTimeMillis() + 10_000,
            pending(c, "test", "R3nkMän", "So sehen Erinnerungen aus.")
        )
    }
}
