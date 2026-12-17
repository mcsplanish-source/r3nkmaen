package de.eigeneapp.eigene_app

import android.Manifest
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var pending: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        intent?.getStringExtra("ziel")?.let { PhoneStore.target = it }
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra("ziel")?.let { PhoneStore.target = it }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.eigeneapp.eigene_app/phone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "allowed" -> result.success(allowed())
                    "request" -> request(result)
                    "sync" -> {
                        val reminders = call.argument<List<Map<String, Any?>>>("reminders") ?: emptyList()
                        val widget = call.argument<Map<String, List<String>>>("widget")
                        val overview = call.argument<Map<String, Any?>>("overview")
                        val format = call.argument<Map<String, String>>("format")
                        val privat = call.argument<Boolean>("privat") ?: false
                        val an = call.argument<Boolean>("an") ?: true
                        PhoneStore.sync(applicationContext, reminders, widget, overview, format, privat, an)
                        result.success(null)
                    }
                    "takeTarget" -> {
                        val z = PhoneStore.target
                        PhoneStore.target = null
                        result.success(z)
                    }
                    "test" -> {
                        PhoneStore.test(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun allowed(): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return false
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return nm.areNotificationsEnabled()
    }

    private fun request(result: MethodChannel.Result) {
        if (allowed()) {
            result.success(true)
            return
        }
        if (Build.VERSION.SDK_INT >= 33 && pending == null) {
            pending = result
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 4711)
        } else {
            result.success(false)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4711) {
            pending?.success(allowed())
            pending = null
        }
    }
}
