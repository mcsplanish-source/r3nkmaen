package de.eigeneapp.eigene_app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Zeigt eine Erinnerung an; nach einem Neustart stellt es die Alarme wieder ein.
 * Knöpfe „10 Min.“ und „1 Std.“ schlummern die Erinnerung.
 * Mit dem Sperrbildschirm-Schutz zeigt das gesperrte Handy nur „R3nkMän – Erinnerung“ ohne Inhalt.
 */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            PhoneStore.restore(context)
            return
        }
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val key = intent.getStringExtra("key") ?: "r3nk"
        val title = intent.getStringExtra("title") ?: "R3nkMän"
        val text = intent.getStringExtra("text") ?: ""
        if (intent.action == PhoneStore.ACTION_SNOOZE) {
            nm.cancel(key.hashCode())
            PhoneStore.snooze(context, key, title, text, intent.getIntExtra("min", 10))
            return
        }
        if (intent.action != PhoneStore.ACTION_REMIND) return
        val privat = PhoneStore.privat(context)
        val channel = if (privat) CHANNEL_PRIVAT else CHANNEL
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL, "Erinnerungen", NotificationManager.IMPORTANCE_DEFAULT)
            )
            if (privat) {
                // Eigener Kanal: Android verbirgt den Inhalt dann auf dem gesperrten Bildschirm
                // auch, wenn in den Handy-Einstellungen „alle Inhalte anzeigen“ gewählt ist.
                nm.createNotificationChannel(
                    NotificationChannel(CHANNEL_PRIVAT, "Erinnerungen (geschützt)", NotificationManager.IMPORTANCE_DEFAULT).apply {
                        lockscreenVisibility = Notification.VISIBILITY_PRIVATE
                    }
                )
            }
        }
        val open = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
        }
        val tap = PendingIntent.getActivity(
            context, 0, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        fun builder() = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, channel) else Notification.Builder(context)
        val b = builder()
        b.setSmallIcon(R.drawable.ic_stat_erinnerung)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setContentIntent(tap)
            .setAutoCancel(true)
        if (key != "test") {
            b.addAction(Notification.Action.Builder(null, "10 Min. später", PhoneStore.snoozeIntent(context, key, title, text, 10)).build())
            b.addAction(Notification.Action.Builder(null, "1 Std. später", PhoneStore.snoozeIntent(context, key, title, text, 60)).build())
        }
        if (privat) {
            b.setVisibility(Notification.VISIBILITY_PRIVATE)
            b.setPublicVersion(
                builder()
                    .setSmallIcon(R.drawable.ic_stat_erinnerung)
                    .setContentTitle("R3nkMän")
                    .setContentText("Erinnerung – zum Ansehen entsperren")
                    .setContentIntent(tap)
                    .build()
            )
        }
        nm.notify(key.hashCode(), b.build())
    }

    companion object {
        const val CHANNEL = "erinnerungen"
        const val CHANNEL_PRIVAT = "erinnerungen_geschuetzt"
    }
}
