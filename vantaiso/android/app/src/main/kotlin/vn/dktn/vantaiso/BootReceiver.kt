package vn.dktn.vantaiso

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * BroadcastReceiver để lắng nghe sự kiện khởi động lại thiết bị
 * Khi thiết bị khởi động lại, tất cả scheduled notifications bị clear
 * Receiver này sẽ trigger Flutter để restore notifications
 */
class BootReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "BootReceiver"
        const val ACTION_BOOT_COMPLETED = "android.intent.action.BOOT_COMPLETED"
        const val ACTION_QUICKBOOT_POWERON = "android.intent.action.QUICKBOOT_POWERON"
        const val ACTION_MY_PACKAGE_REPLACED = "android.intent.action.MY_PACKAGE_REPLACED"
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_BOOT_COMPLETED -> {
                Log.d(TAG, "📱 Device boot completed - Scheduling notification restoration")
                scheduleNotificationRestoration(context)
            }
            ACTION_QUICKBOOT_POWERON -> {
                Log.d(TAG, "⚡ Quick boot power on - Scheduling notification restoration")
                scheduleNotificationRestoration(context)
            }
            ACTION_MY_PACKAGE_REPLACED -> {
                Log.d(TAG, "🔄 Package replaced/updated - Scheduling notification restoration")
                scheduleNotificationRestoration(context)
            }
        }
    }

    private fun scheduleNotificationRestoration(context: Context) {
        try {
            // Set a flag in SharedPreferences để Flutter biết cần restore
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            prefs.edit().apply {
                putBoolean("flutter.needs_notification_restore", true)
                putLong("flutter.last_boot_time", System.currentTimeMillis())
                apply()
            }
            
            Log.d(TAG, "✅ Notification restoration flag set successfully")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error setting restoration flag: ${e.message}")
        }
    }
}
