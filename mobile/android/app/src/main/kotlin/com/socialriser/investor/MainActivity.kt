package com.socialriser.investor

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class MainActivity : FlutterActivity() {

    /** Icon name (as the Dart side and the config use it) → alias class. */
    private val aliases = linkedMapOf(
        "default" to ".DefaultIcon",
        "diwali" to ".DiwaliIcon",
        "newyear" to ".NewYearIcon",
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createAlertChannel()
    }

    /**
     * The channel IPO alerts arrive on (scraper/push.py sends channel_id
     * "ipo_alerts"). High importance so "closes today" shows as a heads-up;
     * the reader can lower it in system settings. Creating it again is a
     * no-op, so doing this on every launch is safe.
     */
    private fun createAlertChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "ipo_alerts",
            "IPO alerts",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply { description = "IPO openings, closing days, allotment and listings" }
        getSystemService(NotificationManager::class.java)?.createNotificationChannel(channel)
    }

    /** This app's notification settings page, for a reader who blocked them. */
    private fun openNotificationSettings() {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", packageName, null))
        }
        startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        for ((id, layout) in VideoAd.LAYOUTS) {
            GoogleMobileAdsPlugin.registerNativeAdFactory(
                flutterEngine,
                id,
                VideoAd(this, layout),
            )
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.socialriser.investor/system",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openNotificationSettings" -> {
                    try {
                        openNotificationSettings()
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("unavailable", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.socialriser.investor/launcher_icon",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(true)
                "current" -> result.success(currentIcon())
                "setIcon" -> {
                    val name = call.argument<String>("name")
                    if (name == null || name !in aliases) {
                        result.error("unknown_icon", "No bundled icon named $name", null)
                    } else {
                        result.success(setIcon(name))
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        for (id in VideoAd.LAYOUTS.keys) {
            GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, id)
        }
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun component(alias: String) = ComponentName(this, packageName + alias)

    private fun isEnabled(alias: String): Boolean =
        when (packageManager.getComponentEnabledSetting(component(alias))) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED -> false
            // Never changed at runtime: the manifest decides, and only the
            // default alias is enabled there.
            else -> alias == aliases.getValue("default")
        }

    private fun currentIcon(): String? =
        aliases.entries.firstOrNull { isEnabled(it.value) }?.key

    /**
     * Enables the wanted alias before disabling the others, so there is
     * never a moment with no launcher entry at all. DONT_KILL_APP keeps the
     * running process alive through the switch.
     */
    private fun setIcon(name: String): Boolean = try {
        val pm = packageManager
        pm.setComponentEnabledSetting(
            component(aliases.getValue(name)),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for ((other, alias) in aliases) {
            if (other == name) continue
            pm.setComponentEnabledSetting(
                component(alias),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
        true
    } catch (error: Exception) {
        false
    }
}
