package com.socialriser.investor

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    /** Icon name (as the Dart side and the config use it) → alias class. */
    private val aliases = linkedMapOf(
        "default" to ".DefaultIcon",
        "diwali" to ".DiwaliIcon",
        "newyear" to ".NewYearIcon",
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
